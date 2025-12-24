# frozen_string_literal: true

require "test_helper"

class PositionTest < ActiveSupport::TestCase
  def setup
    @position = Position.new(
      platform: platforms(:kalshi),
      market: markets(:one),
      side: "yes",
      quantity: 10,
      average_entry_price: 55.0,
      current_price: 60.0,
      unrealized_pnl: 50.0,
      realized_pnl: 0.0
    )
  end

  test "should be valid with valid attributes" do
    assert @position.valid?
  end

  test "should require platform_id" do
    @position.platform = nil
    assert_not @position.valid?
    assert_includes @position.errors[:platform_id], "can't be blank"
  end

  test "should require market_id" do
    @position.market = nil
    assert_not @position.valid?
    assert_includes @position.errors[:market_id], "can't be blank"
  end

  test "should require side" do
    @position.side = nil
    assert_not @position.valid?
    assert_includes @position.errors[:side], "can't be blank"
  end

  test "should validate side inclusion" do
    @position.side = "maybe"
    assert_not @position.valid?
    assert_includes @position.errors[:side], "is not included in the list"
  end

  test "should accept valid side values" do
    valid_sides = %w[yes no]
    valid_sides.each do |side|
      @position.side = side
      assert @position.valid?, "#{side} should be valid"
    end
  end

  test "should require unique position per platform, market, and side" do
    @position.save!
    duplicate = Position.new(
      platform: @position.platform,
      market: @position.market,
      side: "yes",
      quantity: 5
    )
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:platform_id], "position already exists for this platform, market, and side"
  end

  test "should allow different sides for same platform and market" do
    @position.save!
    different_side = Position.new(
      platform: @position.platform,
      market: @position.market,
      side: "no",
      quantity: 5
    )
    assert different_side.valid?
  end

  test "should belong to platform" do
    @position.save!
    assert_equal platforms(:kalshi), @position.platform
  end

  test "should belong to market" do
    @position.save!
    assert_equal markets(:one), @position.market
  end

  test "for_platform scope should filter by platform" do
    @position.save!
    other_position = Position.create!(
      platform: platforms(:polymarket),
      market: markets(:one),
      side: "yes",
      quantity: 5
    )
    kalshi_positions = Position.for_platform(platforms(:kalshi))
    assert_includes kalshi_positions, @position
    assert_not_includes kalshi_positions, other_position
  end

  test "by_side scope should filter by side" do
    @position.save!
    no_position = Position.create!(
      platform: platforms(:kalshi),
      market: markets(:one),
      side: "no",
      quantity: 5
    )
    yes_positions = Position.by_side("yes")
    assert_includes yes_positions, @position
    assert_not_includes yes_positions, no_position
  end
end
