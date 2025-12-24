# frozen_string_literal: true

require "test_helper"
require "securerandom"

class TeamTest < ActiveSupport::TestCase
  def setup
    @team = Team.new(
      league: "nfl",
      name: "Test Team #{SecureRandom.hex(4)}",
      short_name: "TT",
      timezone: "America/Chicago",
      conference: "NFC",
      division: "North",
      platform_identifiers: { kalshi: "test-team-id" }
    )
  end

  test "should be valid with valid attributes" do
    assert @team.valid?
  end

  test "should require league" do
    @team.league = nil
    assert_not @team.valid?
    assert_includes @team.errors[:league], "can't be blank"
  end

  test "should require name" do
    @team.name = nil
    assert_not @team.valid?
    assert_includes @team.errors[:name], "can't be blank"
  end

  test "should require unique name within league" do
    @team.save!
    duplicate_same_league = Team.new(league: @team.league, name: @team.name)
    assert_not duplicate_same_league.valid?
    assert_includes duplicate_same_league.errors[:name], "has already been taken"

    # Different league should be allowed
    different_league = Team.new(league: "nba", name: @team.name)
    assert different_league.valid?
  end

  test "should have many home events" do
    @team.save!
    event = Event.create!(
      title: "Test Game",
      home_team: @team,
      away_team: teams(:away_team),
      event_type: "nfl_game",
      status: "scheduled"
    )
    assert_includes @team.home_events, event
  end

  test "should have many away events" do
    @team.save!
    event = Event.create!(
      title: "Test Game",
      home_team: teams(:home_team),
      away_team: @team,
      event_type: "nfl_game",
      status: "scheduled"
    )
    assert_includes @team.away_events, event
  end

  test "events should return both home and away events" do
    @team.save!
    home_event = Event.create!(
      title: "Home Game",
      home_team: @team,
      away_team: teams(:away_team),
      event_type: "nfl_game",
      status: "scheduled"
    )
    away_event = Event.create!(
      title: "Away Game",
      home_team: teams(:home_team),
      away_team: @team,
      event_type: "nfl_game",
      status: "scheduled"
    )
    team_events = @team.events
    assert_includes team_events, home_event
    assert_includes team_events, away_event
  end

  test "by_league scope should filter by league" do
    @team.save!
    nba_team = Team.create!(
      league: "nba",
      name: "Lakers",
      short_name: "LAL"
    )
    nfl_teams = Team.by_league("nfl")
    assert_includes nfl_teams, @team
    assert_not_includes nfl_teams, nba_team
  end
end
