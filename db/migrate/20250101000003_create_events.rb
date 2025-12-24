# frozen_string_literal: true

class CreateEvents < ActiveRecord::Migration[7.1]
  def change
    create_table :events do |t|
      t.string :title
      t.text :description
      t.datetime :scheduled_start_time
      t.references :home_team, null: false, foreign_key: { to_table: :teams }
      t.references :away_team, null: false, foreign_key: { to_table: :teams }
      t.string :event_type
      t.string :status, default: 'scheduled'
      t.jsonb :platform_identifiers, default: {}
      t.jsonb :raw_data, default: {}

      t.timestamps
    end

    add_index :events, :event_type
    add_index :events, :status
    add_index :events, :scheduled_start_time
  end
end
