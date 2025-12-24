# frozen_string_literal: true

class AddUserToTradingStrategies < ActiveRecord::Migration[7.1]
  def change
    add_reference :trading_strategies, :user, null: false, foreign_key: true, index: true
  end
end
