# frozen_string_literal: true

require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "should be valid with valid attributes" do
    user = User.new(
      email: "test@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
    assert user.valid?
  end

  test "should require email" do
    user = User.new(password: "password123", password_confirmation: "password123")
    assert_not user.valid?
    assert_includes user.errors[:email], "can't be blank"
  end

  test "should require unique email" do
    User.create!(
      email: "unique@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
    duplicate = User.new(
      email: "unique@example.com",
      password: "password123",
      password_confirmation: "password123"
    )
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:email], "has already been taken"
  end

  test "should require password" do
    user = User.new(email: "test@example.com")
    assert_not user.valid?
  end

  test "should have many trading_strategies" do
    user = users(:one)
    strategy = TradingStrategy.create!(
      user: user,
      name: "Test Strategy",
      strategy_type: "test",
      is_active: true
    )
    assert_includes user.trading_strategies, strategy
  end

  test "should destroy associated trading_strategies on destroy" do
    user = users(:one)
    strategy = TradingStrategy.create!(
      user: user,
      name: "Test Strategy",
      strategy_type: "test",
      is_active: true
    )
    user.destroy
    assert_not TradingStrategy.exists?(strategy.id)
  end
end
