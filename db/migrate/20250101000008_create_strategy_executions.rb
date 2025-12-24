# frozen_string_literal: true

class CreateStrategyExecutions < ActiveRecord::Migration[7.1]
  def change
    create_table :strategy_executions do |t|
      t.references :trading_strategy, null: false, foreign_key: true
      t.references :market, null: false, foreign_key: true
      t.text :trigger_reason
      t.decimal :expected_profit
      t.decimal :actual_profit
      t.string :status, default: 'pending'
      t.datetime :executed_at

      t.timestamps
    end

    add_index :strategy_executions, :status
    add_index :strategy_executions, :executed_at
  end
end
