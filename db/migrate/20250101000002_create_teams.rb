# frozen_string_literal: true

class CreateTeams < ActiveRecord::Migration[7.1]
  def change
    create_table :teams do |t|
      t.string :league, null: false, index: true
      t.string :name, null: false
      t.string :short_name
      t.string :timezone
      t.string :conference
      t.string :division
      t.jsonb :platform_identifiers, default: {}

      t.timestamps
    end

    add_index :teams, %i[league name], unique: true
  end
end
