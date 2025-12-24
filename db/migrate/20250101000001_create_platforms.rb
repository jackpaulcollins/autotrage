# frozen_string_literal: true

class CreatePlatforms < ActiveRecord::Migration[7.1]
  def change
    create_table :platforms do |t|
      t.string :name, null: false, index: { unique: true }
      t.string :display_name
      t.string :api_base_url
      t.boolean :is_active, default: true
      t.string :client_class_name
      t.jsonb :config, default: {}

      t.timestamps
    end
  end
end
