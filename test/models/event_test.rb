# frozen_string_literal: true

require "test_helper"
require "securerandom"

class EventTest < ActiveSupport::TestCase
  def setup
    @event = Event.new(
      title: "Packers vs Bears",
      description: "NFL game",
      scheduled_start_time: 1.day.from_now,
      home_team: teams(:home_team),
      away_team: teams(:away_team),
      event_type: "nfl_game",
      status: "scheduled",
      platform_identifiers: { kalshi: "KXNFLGAME-123" }
    )
  end

  test "should be valid with valid attributes" do
    assert @event.valid?
  end

  test "should require home_team_id" do
    @event.home_team = nil
    assert_not @event.valid?
    assert_includes @event.errors[:home_team_id], "can't be blank"
  end

  test "should require away_team_id" do
    @event.away_team = nil
    assert_not @event.valid?
    assert_includes @event.errors[:away_team_id], "can't be blank"
  end

  test "should validate status inclusion" do
    @event.status = "invalid_status"
    assert_not @event.valid?
    assert_includes @event.errors[:status], "is not included in the list"
  end

  test "should accept valid status values" do
    valid_statuses = %w[scheduled live completed cancelled]
    valid_statuses.each do |status|
      @event.status = status
      assert @event.valid?, "#{status} should be valid"
    end
  end

  test "should belong to home_team" do
    @event.save!
    assert_equal teams(:home_team), @event.home_team
  end

  test "should belong to away_team" do
    @event.save!
    assert_equal teams(:away_team), @event.away_team
  end

  test "should have many markets" do
    @event.save!
    market = Market.create!(
      platform: platforms(:kalshi),
      event: @event,
      platform_market_id: "TEST-EVENT-MARKET-#{SecureRandom.hex(4)}",
      status: "active"
    )
    assert_includes @event.markets, market
  end

  test "scheduled scope should return scheduled events" do
    @event.save!
    live_event = Event.create!(
      title: "Live Game",
      home_team: teams(:home_team),
      away_team: teams(:away_team),
      event_type: "nfl_game",
      status: "live"
    )
    scheduled_events = Event.scheduled
    assert_includes scheduled_events, @event
    assert_not_includes scheduled_events, live_event
  end

  test "live scope should return live events" do
    @event.save!
    live_event = Event.create!(
      title: "Live Game",
      home_team: teams(:home_team),
      away_team: teams(:away_team),
      event_type: "nfl_game",
      status: "live"
    )
    live_events = Event.live
    assert_includes live_events, live_event
    assert_not_includes live_events, @event
  end

  test "by_event_type scope should filter by event type" do
    @event.save!
    nba_event = Event.create!(
      title: "NBA Game",
      home_team: teams(:home_team),
      away_team: teams(:away_team),
      event_type: "nba_game",
      status: "scheduled"
    )
    nfl_events = Event.by_event_type("nfl_game")
    assert_includes nfl_events, @event
    assert_not_includes nfl_events, nba_event
  end
end
