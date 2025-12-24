# frozen_string_literal: true

require "test_helper"
require "securerandom"

class MarketTest < ActiveSupport::TestCase
  def setup
    @market = Market.new(
      platform: platforms(:kalshi),
      event: events(:one),
      platform_market_id: "TEST-MARKET-#{SecureRandom.hex(4)}",
      market_type: "binary",
      title: "Packers Win?",
      status: "active",
      yes_ask: 60.5,
      yes_bid: 59.0,
      no_ask: 41.0,
      no_bid: 39.5,
      last_price: 60.0,
      liquidity: 10_000.0
    )
  end

  test "should be valid with valid attributes" do
    assert @market.valid?
  end

  test "should require platform_id" do
    @market.platform = nil
    assert_not @market.valid?
    assert_includes @market.errors[:platform_id], "can't be blank"
  end

  test "should require event_id" do
    @market.event = nil
    assert_not @market.valid?
    assert_includes @market.errors[:event_id], "can't be blank"
  end

  test "should require platform_market_id" do
    @market.platform_market_id = nil
    assert_not @market.valid?
    assert_includes @market.errors[:platform_market_id], "can't be blank"
  end

  test "should require unique platform_market_id per platform" do
    @market.save!
    duplicate = Market.new(
      platform: @market.platform,
      event: events(:one),
      platform_market_id: @market.platform_market_id,
      status: "active"
    )
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:platform_market_id], "has already been taken"
  end

  test "should allow same platform_market_id for different platforms" do
    @market.save!
    different_platform = Market.new(
      platform: platforms(:polymarket),
      event: events(:one),
      platform_market_id: @market.platform_market_id,
      status: "active"
    )
    assert different_platform.valid?
  end

  test "should validate status inclusion" do
    @market.status = "invalid_status"
    assert_not @market.valid?
    assert_includes @market.errors[:status], "is not included in the list"
  end

  test "should accept valid status values" do
    valid_statuses = %w[active closed resolved cancelled]
    valid_statuses.each do |status|
      market = Market.new(
        platform: platforms(:kalshi),
        event: events(:one),
        platform_market_id: "TEST-STATUS-#{status}-#{SecureRandom.hex(4)}",
        status: status
      )
      assert market.valid?, "#{status} should be valid"
    end
  end

  test "should belong to platform" do
    @market.save!
    assert_equal platforms(:kalshi), @market.platform
  end

  test "should belong to event" do
    @market.save!
    assert_equal events(:one), @market.event
  end

  test "should have many positions" do
    @market.save!
    position = Position.create!(
      platform: platforms(:kalshi),
      market: @market,
      side: "yes",
      quantity: 10
    )
    assert_includes @market.positions, position
  end

  test "should have many trades" do
    @market.save!
    trade = Trade.create!(
      platform: platforms(:kalshi),
      market: @market,
      side: "yes",
      action: "buy",
      quantity: 5,
      price: 50.0,
      status: "filled"
    )
    assert_includes @market.trades, trade
  end

  test "active scope should return active markets" do
    @market.save!
    closed_market = Market.create!(
      platform: platforms(:kalshi),
      event: events(:one),
      platform_market_id: "TEST-CLOSED-#{SecureRandom.hex(4)}",
      status: "closed"
    )
    active_markets = Market.active
    assert_includes active_markets, @market
    assert_not_includes active_markets, closed_market
  end

  test "for_platform scope should filter by platform" do
    @market.save!
    other_market = Market.create!(
      platform: platforms(:polymarket),
      event: events(:one),
      platform_market_id: "TEST-POLY-#{SecureRandom.hex(4)}",
      status: "active"
    )
    kalshi_markets = Market.for_platform(platforms(:kalshi))
    assert_includes kalshi_markets, @market
    assert_not_includes kalshi_markets, other_market
  end

  test "by_event_type scope should filter by event type" do
    @market.save!
    nba_event = Event.create!(
      title: "NBA Game",
      home_team: teams(:home_team),
      away_team: teams(:away_team),
      event_type: "nba_game",
      status: "scheduled"
    )
    nba_market = Market.create!(
      platform: platforms(:kalshi),
      event: nba_event,
      platform_market_id: "TEST-NBA-#{SecureRandom.hex(4)}",
      status: "active"
    )
    nfl_markets = Market.by_event_type("nfl_game")
    assert_includes nfl_markets, @market
    assert_not_includes nfl_markets, nba_market
  end
end
