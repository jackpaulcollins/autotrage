# frozen_string_literal: true

class CreateTradingStrategies < ActiveRecord::Migration[7.1]
  def change
    create_table :trading_strategies do |t|
      t.string :name, null: false
      t.text :description
      t.string :strategy_type
      t.integer :platform_ids, array: true, default: []
      t.boolean :is_active, default: true
      t.jsonb :config, default: {}

      t.timestamps
    end

    add_index :trading_strategies, :strategy_type
    add_index :trading_strategies, :is_active
  end
end
