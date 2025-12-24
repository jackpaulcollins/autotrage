# frozen_string_literal: true

require "test_helper"
require "securerandom"

class TradeTest < ActiveSupport::TestCase
  def setup
    @trade = Trade.new(
      platform: platforms(:kalshi),
      market: markets(:one),
      side: "yes",
      action: "buy",
      quantity: 10,
      price: 55.0,
      total_cost: 550.0,
      platform_order_id: "TEST-ORDER-#{SecureRandom.hex(4)}",
      status: "filled",
      filled_at: Time.current,
      fees: 5.5
    )
  end

  test "should be valid with valid attributes" do
    assert @trade.valid?
  end

  test "should require platform_id" do
    @trade.platform = nil
    assert_not @trade.valid?
    assert_includes @trade.errors[:platform_id], "can't be blank"
  end

  test "should require market_id" do
    @trade.market = nil
    assert_not @trade.valid?
    assert_includes @trade.errors[:market_id], "can't be blank"
  end

  test "should require side" do
    @trade.side = nil
    assert_not @trade.valid?
    assert_includes @trade.errors[:side], "can't be blank"
  end

  test "should validate side inclusion" do
    @trade.side = "maybe"
    assert_not @trade.valid?
    assert_includes @trade.errors[:side], "is not included in the list"
  end

  test "should require action" do
    @trade.action = nil
    assert_not @trade.valid?
    assert_includes @trade.errors[:action], "can't be blank"
  end

  test "should validate action inclusion" do
    @trade.action = "hold"
    assert_not @trade.valid?
    assert_includes @trade.errors[:action], "is not included in the list"
  end

  test "should accept valid action values" do
    valid_actions = %w[buy sell]
    valid_actions.each do |action|
      @trade.action = action
      assert @trade.valid?, "#{action} should be valid"
    end
  end

  test "should validate status inclusion" do
    @trade.status = "invalid_status"
    assert_not @trade.valid?
    assert_includes @trade.errors[:status], "is not included in the list"
  end

  test "should accept valid status values" do
    valid_statuses = %w[pending filled partially_filled cancelled rejected]
    valid_statuses.each do |status|
      @trade.status = status
      assert @trade.valid?, "#{status} should be valid"
    end
  end

  test "should require unique platform_order_id per platform" do
    @trade.save!
    duplicate = Trade.new(
      platform: @trade.platform,
      market: markets(:one),
      side: "yes",
      action: "buy",
      quantity: 5,
      price: 50.0,
      platform_order_id: @trade.platform_order_id,
      status: "pending"
    )
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:platform_order_id], "has already been taken"
  end

  test "should allow same platform_order_id for different platforms" do
    @trade.save!
    different_platform = Trade.new(
      platform: platforms(:polymarket),
      market: markets(:one),
      side: "yes",
      action: "buy",
      quantity: 5,
      price: 50.0,
      platform_order_id: @trade.platform_order_id,
      status: "pending"
    )
    assert different_platform.valid?
  end

  test "should belong to platform" do
    @trade.save!
    assert_equal platforms(:kalshi), @trade.platform
  end

  test "should belong to market" do
    @trade.save!
    assert_equal markets(:one), @trade.market
  end

  test "filled scope should return filled trades" do
    @trade.save!
    pending_trade = Trade.create!(
      platform: platforms(:kalshi),
      market: markets(:one),
      side: "yes",
      action: "buy",
      quantity: 5,
      price: 50.0,
      platform_order_id: "TEST-PENDING-#{SecureRandom.hex(4)}",
      status: "pending"
    )
    filled_trades = Trade.filled
    assert_includes filled_trades, @trade
    assert_not_includes filled_trades, pending_trade
  end

  test "pending scope should return pending trades" do
    @trade.save!
    pending_trade = Trade.create!(
      platform: platforms(:kalshi),
      market: markets(:one),
      side: "yes",
      action: "buy",
      quantity: 5,
      price: 50.0,
      platform_order_id: "TEST-PENDING2-#{SecureRandom.hex(4)}",
      status: "pending"
    )
    pending_trades = Trade.pending
    assert_includes pending_trades, pending_trade
    assert_not_includes pending_trades, @trade
  end

  test "for_platform scope should filter by platform" do
    @trade.save!
    other_trade = Trade.create!(
      platform: platforms(:polymarket),
      market: markets(:one),
      side: "yes",
      action: "buy",
      quantity: 5,
      price: 50.0,
      platform_order_id: "TEST-POLY-#{SecureRandom.hex(4)}",
      status: "filled"
    )
    kalshi_trades = Trade.for_platform(platforms(:kalshi))
    assert_includes kalshi_trades, @trade
    assert_not_includes kalshi_trades, other_trade
  end

  test "by_side scope should filter by side" do
    @trade.save!
    no_trade = Trade.create!(
      platform: platforms(:kalshi),
      market: markets(:one),
      side: "no",
      action: "buy",
      quantity: 5,
      price: 50.0,
      platform_order_id: "TEST-NO-#{SecureRandom.hex(4)}",
      status: "filled"
    )
    yes_trades = Trade.by_side("yes")
    assert_includes yes_trades, @trade
    assert_not_includes yes_trades, no_trade
  end

  test "should belong to strategy_execution optionally" do
    @trade.save!
    assert_nil @trade.strategy_execution

    execution = StrategyExecution.create!(
      trading_strategy: trading_strategies(:one),
      market: markets(:one),
      trigger_reason: "Test execution",
      status: "executed"
    )
    @trade.update!(strategy_execution: execution)
    assert_equal execution, @trade.strategy_execution
  end

  test "should be valid without strategy_execution" do
    assert @trade.valid?
    @trade.strategy_execution = nil
    assert @trade.valid?
  end

  test "from_strategy_execution scope should filter by strategy execution" do
    @trade.save!
    execution = StrategyExecution.create!(
      trading_strategy: trading_strategies(:one),
      market: markets(:one),
      trigger_reason: "Test execution",
      status: "executed"
    )
    execution_trade = Trade.create!(
      platform: platforms(:kalshi),
      market: markets(:one),
      side: "yes",
      action: "buy",
      quantity: 5,
      price: 50.0,
      platform_order_id: "TEST-EXEC-#{SecureRandom.hex(4)}",
      status: "filled",
      strategy_execution: execution
    )
    execution_trades = Trade.from_strategy_execution(execution)
    assert_includes execution_trades, execution_trade
    assert_not_includes execution_trades, @trade
  end
end
