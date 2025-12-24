# frozen_string_literal: true

require "test_helper"
require "securerandom"

class PlatformTest < ActiveSupport::TestCase
  def setup
    @platform = Platform.new(
      name: "test_platform_#{SecureRandom.hex(4)}",
      display_name: "Test Platform",
      api_base_url: "https://api.test.com",
      is_active: true,
      client_class_name: "Apis::Test::Client",
      config: { api_version: "v2" }
    )
  end

  test "should be valid with valid attributes" do
    assert @platform.valid?
  end

  test "should require name" do
    @platform.name = nil
    assert_not @platform.valid?
    assert_includes @platform.errors[:name], "can't be blank"
  end

  test "should require unique name" do
    @platform.save!
    duplicate = Platform.new(name: @platform.name)
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:name], "has already been taken"
  end

  test "should have many markets" do
    @platform.save!
    market = Market.create!(
      platform: @platform,
      event: events(:one),
      platform_market_id: "TEST-PLATFORM-MARKET-#{SecureRandom.hex(4)}",
      status: "active"
    )
    assert_includes @platform.markets, market
  end

  test "should have many positions" do
    @platform.save!
    market = Market.create!(
      platform: @platform,
      event: events(:one),
      platform_market_id: "TEST-POS-MARKET-#{SecureRandom.hex(4)}",
      status: "active"
    )
    position = Position.create!(
      platform: @platform,
      market: market,
      side: "yes",
      quantity: 10
    )
    assert_includes @platform.positions, position
  end

  test "should have many trades" do
    @platform.save!
    market = Market.create!(
      platform: @platform,
      event: events(:one),
      platform_market_id: "TEST-TRADE-MARKET-#{SecureRandom.hex(4)}",
      status: "active"
    )
    trade = Trade.create!(
      platform: @platform,
      market: market,
      side: "yes",
      action: "buy",
      quantity: 5,
      price: 50.0,
      platform_order_id: "TEST-ORDER-#{SecureRandom.hex(4)}",
      status: "filled"
    )
    assert_includes @platform.trades, trade
  end

  test "active scope should return only active platforms" do
    @platform.save!
    inactive_platform = Platform.create!(
      name: "inactive",
      display_name: "Inactive",
      is_active: false
    )
    active_platforms = Platform.active
    assert_includes active_platforms, @platform
    assert_not_includes active_platforms, inactive_platform
  end

  test "should destroy associated markets on destroy" do
    @platform.save!
    market = Market.create!(
      platform: @platform,
      event: events(:one),
      platform_market_id: "TEST-DESTROY-MARKET-#{SecureRandom.hex(4)}",
      status: "active"
    )
    @platform.destroy
    assert_not Market.exists?(market.id)
  end
end
