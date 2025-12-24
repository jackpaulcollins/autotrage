# frozen_string_literal: true

class CreateTrades < ActiveRecord::Migration[7.1]
  def change
    create_table :trades do |t|
      t.references :platform, null: false, foreign_key: true
      t.references :market, null: false, foreign_key: true
      t.string :side, null: false # "yes" or "no"
      t.string :action, null: false # "buy" or "sell"
      t.decimal :quantity
      t.decimal :price, precision: 10, scale: 4
      t.decimal :total_cost
      t.string :platform_order_id, index: true
      t.string :platform_trade_id
      t.string :status, default: 'pending'
      t.datetime :filled_at
      t.datetime :cancelled_at
      t.decimal :fees
      t.jsonb :platform_data, default: {}

      t.timestamps
    end

    add_index :trades, %i[platform_id platform_order_id], unique: true
    add_index :trades, :filled_at
  end
end
