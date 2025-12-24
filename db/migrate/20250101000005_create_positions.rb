# frozen_string_literal: true

class CreatePositions < ActiveRecord::Migration[7.1]
  def change
    create_table :positions do |t|
      t.references :platform, null: false, foreign_key: true
      t.references :market, null: false, foreign_key: true
      t.string :side, null: false # "yes" or "no"
      t.decimal :quantity
      t.decimal :average_entry_price, precision: 10, scale: 4
      t.decimal :current_price, precision: 10, scale: 4
      t.decimal :unrealized_pnl
      t.decimal :realized_pnl
      t.string :platform_position_id
      t.datetime :last_synced_at

      t.timestamps
    end

    add_index :positions, %i[platform_id market_id side], unique: true
  end
end
