# frozen_string_literal: true

class AddStrategyExecutionToTrades < ActiveRecord::Migration[7.1]
  def change
    add_reference :trades, :strategy_execution, null: true, foreign_key: true, index: true
  end
end
