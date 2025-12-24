# frozen_string_literal: true

require "test_helper"

class TradingStrategyTest < ActiveSupport::TestCase
  def setup
    @strategy = TradingStrategy.new(
      user: users(:one),
      name: "East West Coast Spread",
      description: "Trade on East Coast vs West Coast NFL games",
      strategy_type: "east_west_coast_spread",
      platform_ids: [platforms(:kalshi).id],
      is_active: true,
      config: {
        min_profit_threshold: 0.05,
        max_position_size: 1000,
        leagues: ["nfl"],
        allowed_event_types: ["nfl_game"]
      }
    )
  end

  test "should be valid with valid attributes" do
    assert @strategy.valid?
  end

  test "should require name" do
    @strategy.name = nil
    assert_not @strategy.valid?
    assert_includes @strategy.errors[:name], "can't be blank"
  end

  test "should require strategy_type" do
    @strategy.strategy_type = nil
    assert_not @strategy.valid?
    assert_includes @strategy.errors[:strategy_type], "can't be blank"
  end

  test "should require user_id" do
    @strategy.user = nil
    assert_not @strategy.valid?
    assert_includes @strategy.errors[:user_id], "can't be blank"
  end

  test "should belong to user" do
    @strategy.save!
    assert_equal users(:one), @strategy.user
  end

  test "should have many strategy_executions" do
    @strategy.save!
    execution = StrategyExecution.create!(
      trading_strategy: @strategy,
      market: markets(:one),
      trigger_reason: "Price threshold met",
      status: "executed"
    )
    assert_includes @strategy.strategy_executions, execution
  end

  test "active scope should return only active strategies" do
    @strategy.save!
    inactive_strategy = TradingStrategy.create!(
      user: users(:one),
      name: "Inactive Strategy",
      strategy_type: "test_strategy",
      is_active: false
    )
    active_strategies = TradingStrategy.active
    assert_includes active_strategies, @strategy
    assert_not_includes active_strategies, inactive_strategy
  end

  test "by_type scope should filter by strategy type" do
    @strategy.save!
    different_strategy = TradingStrategy.create!(
      user: users(:one),
      name: "Different Strategy",
      strategy_type: "arbitrage",
      is_active: true
    )
    spread_strategies = TradingStrategy.by_type("east_west_coast_spread")
    assert_includes spread_strategies, @strategy
    assert_not_includes spread_strategies, different_strategy
  end

  test "for_user scope should filter by user" do
    @strategy.save!
    other_user_strategy = TradingStrategy.create!(
      user: users(:two),
      name: "Other User Strategy",
      strategy_type: "arbitrage",
      is_active: true
    )
    user_one_strategies = TradingStrategy.for_user(users(:one))
    assert_includes user_one_strategies, @strategy
    assert_not_includes user_one_strategies, other_user_strategy
  end

  test "should store config as jsonb" do
    @strategy.save!
    assert_equal 0.05, @strategy.config["min_profit_threshold"]
    assert_equal 1000, @strategy.config["max_position_size"]
    assert_equal ["nfl"], @strategy.config["leagues"]
  end

  test "should store platform_ids as array" do
    @strategy.save!
    assert_equal [platforms(:kalshi).id], @strategy.platform_ids
  end
end
