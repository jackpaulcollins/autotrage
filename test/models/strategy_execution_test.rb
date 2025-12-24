# frozen_string_literal: true

require "test_helper"
require "securerandom"

class StrategyExecutionTest < ActiveSupport::TestCase
  def setup
    @execution = StrategyExecution.new(
      trading_strategy: trading_strategies(:one),
      market: markets(:one),
      trigger_reason: "Price reached threshold of 0.05 profit",
      expected_profit: 50.0,
      actual_profit: 45.0,
      status: "executed",
      executed_at: Time.current
    )
  end

  test "should be valid with valid attributes" do
    assert @execution.valid?
  end

  test "should require trading_strategy_id" do
    @execution.trading_strategy = nil
    assert_not @execution.valid?
    assert_includes @execution.errors[:trading_strategy_id], "can't be blank"
  end

  test "should require market_id" do
    @execution.market = nil
    assert_not @execution.valid?
    assert_includes @execution.errors[:market_id], "can't be blank"
  end

  test "should validate status inclusion" do
    @execution.status = "invalid_status"
    assert_not @execution.valid?
    assert_includes @execution.errors[:status], "is not included in the list"
  end

  test "should accept valid status values" do
    valid_statuses = %w[pending executed failed]
    valid_statuses.each do |status|
      @execution.status = status
      assert @execution.valid?, "#{status} should be valid"
    end
  end

  test "should belong to trading_strategy" do
    @execution.save!
    assert_equal trading_strategies(:one), @execution.trading_strategy
  end

  test "should belong to market" do
    @execution.save!
    assert_equal markets(:one), @execution.market
  end

  test "pending scope should return pending executions" do
    @execution.save!
    pending_execution = StrategyExecution.create!(
      trading_strategy: trading_strategies(:one),
      market: markets(:one),
      trigger_reason: "Pending execution",
      status: "pending"
    )
    pending_executions = StrategyExecution.pending
    assert_includes pending_executions, pending_execution
    assert_not_includes pending_executions, @execution
  end

  test "executed scope should return executed executions" do
    @execution.save!
    pending_execution = StrategyExecution.create!(
      trading_strategy: trading_strategies(:one),
      market: markets(:one),
      trigger_reason: "Pending execution",
      status: "pending"
    )
    executed_executions = StrategyExecution.executed
    assert_includes executed_executions, @execution
    assert_not_includes executed_executions, pending_execution
  end

  test "failed scope should return failed executions" do
    @execution.save!
    failed_execution = StrategyExecution.create!(
      trading_strategy: trading_strategies(:one),
      market: markets(:one),
      trigger_reason: "Execution failed",
      status: "failed"
    )
    failed_executions = StrategyExecution.failed
    assert_includes failed_executions, failed_execution
    assert_not_includes failed_executions, @execution
  end

  test "should have many trades" do
    @execution.save!
    trade1 = Trade.create!(
      platform: platforms(:kalshi),
      market: markets(:one),
      side: "yes",
      action: "buy",
      quantity: 10,
      price: 50.0,
      platform_order_id: "TEST-EXEC-TRADE1-#{SecureRandom.hex(4)}",
      status: "filled",
      strategy_execution: @execution
    )
    trade2 = Trade.create!(
      platform: platforms(:kalshi),
      market: markets(:one),
      side: "no",
      action: "buy",
      quantity: 10,
      price: 45.0,
      platform_order_id: "TEST-EXEC-TRADE2-#{SecureRandom.hex(4)}",
      status: "filled",
      strategy_execution: @execution
    )
    assert_includes @execution.trades, trade1
    assert_includes @execution.trades, trade2
    assert_equal 2, @execution.trades.count
  end

  test "should nullify trades on destroy" do
    @execution.save!
    trade = Trade.create!(
      platform: platforms(:kalshi),
      market: markets(:one),
      side: "yes",
      action: "buy",
      quantity: 10,
      price: 50.0,
      platform_order_id: "TEST-EXEC-TRADE3-#{SecureRandom.hex(4)}",
      status: "filled",
      strategy_execution: @execution
    )
    trade_id = trade.id
    @execution.destroy
    assert Trade.exists?(trade_id)
    assert_nil Trade.find(trade_id).strategy_execution_id
  end
end
