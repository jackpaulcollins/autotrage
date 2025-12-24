# frozen_string_literal: true

class CreateMarkets < ActiveRecord::Migration[7.1]
  def change
    create_table :markets do |t|
      t.references :platform, null: false, foreign_key: true
      t.references :event, null: false, foreign_key: true
      t.string :platform_market_id, null: false, index: true
      t.string :market_type
      t.string :title
      t.string :subtitle
      t.string :status, default: 'active'
      t.decimal :yes_ask, precision: 10, scale: 4
      t.decimal :yes_bid, precision: 10, scale: 4
      t.decimal :no_ask, precision: 10, scale: 4
      t.decimal :no_bid, precision: 10, scale: 4
      t.decimal :last_price, precision: 10, scale: 4
      t.decimal :liquidity
      t.datetime :close_time
      t.datetime :expiration_time
      t.string :resolved_outcome
      t.jsonb :platform_data, default: {}
      t.datetime :last_synced_at

      t.timestamps
    end

    add_index :markets, %i[platform_id platform_market_id], unique: true
    add_index :markets, %i[status platform_id]
  end
end
