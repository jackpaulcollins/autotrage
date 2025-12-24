# frozen_string_literal: true

# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.1].define(version: 20_251_224_205_641) do
  # These are extensions that must be enabled in order to support this database
  enable_extension 'plpgsql'

  create_table 'events', force: :cascade do |t|
    t.string 'title'
    t.text 'description'
    t.datetime 'scheduled_start_time'
    t.bigint 'home_team_id', null: false
    t.bigint 'away_team_id', null: false
    t.string 'event_type'
    t.string 'status', default: 'scheduled'
    t.jsonb 'platform_identifiers', default: {}
    t.jsonb 'raw_data', default: {}
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.index ['away_team_id'], name: 'index_events_on_away_team_id'
    t.index ['event_type'], name: 'index_events_on_event_type'
    t.index ['home_team_id'], name: 'index_events_on_home_team_id'
    t.index ['scheduled_start_time'], name: 'index_events_on_scheduled_start_time'
    t.index ['status'], name: 'index_events_on_status'
  end

  create_table 'markets', force: :cascade do |t|
    t.bigint 'platform_id', null: false
    t.bigint 'event_id', null: false
    t.string 'platform_market_id', null: false
    t.string 'market_type'
    t.string 'title'
    t.string 'subtitle'
    t.string 'status', default: 'active'
    t.decimal 'yes_ask', precision: 10, scale: 4
    t.decimal 'yes_bid', precision: 10, scale: 4
    t.decimal 'no_ask', precision: 10, scale: 4
    t.decimal 'no_bid', precision: 10, scale: 4
    t.decimal 'last_price', precision: 10, scale: 4
    t.decimal 'liquidity'
    t.datetime 'close_time'
    t.datetime 'expiration_time'
    t.string 'resolved_outcome'
    t.jsonb 'platform_data', default: {}
    t.datetime 'last_synced_at'
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.index ['event_id'], name: 'index_markets_on_event_id'
    t.index %w[platform_id platform_market_id], name: 'index_markets_on_platform_id_and_platform_market_id',
                                                unique: true
    t.index ['platform_id'], name: 'index_markets_on_platform_id'
    t.index ['platform_market_id'], name: 'index_markets_on_platform_market_id'
    t.index %w[status platform_id], name: 'index_markets_on_status_and_platform_id'
  end

  create_table 'platforms', force: :cascade do |t|
    t.string 'name', null: false
    t.string 'display_name'
    t.string 'api_base_url'
    t.boolean 'is_active', default: true
    t.string 'client_class_name'
    t.jsonb 'config', default: {}
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.index ['name'], name: 'index_platforms_on_name', unique: true
  end

  create_table 'positions', force: :cascade do |t|
    t.bigint 'platform_id', null: false
    t.bigint 'market_id', null: false
    t.string 'side', null: false
    t.decimal 'quantity'
    t.decimal 'average_entry_price', precision: 10, scale: 4
    t.decimal 'current_price', precision: 10, scale: 4
    t.decimal 'unrealized_pnl'
    t.decimal 'realized_pnl'
    t.string 'platform_position_id'
    t.datetime 'last_synced_at'
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.index ['market_id'], name: 'index_positions_on_market_id'
    t.index %w[platform_id market_id side], name: 'index_positions_on_platform_id_and_market_id_and_side',
                                            unique: true
    t.index ['platform_id'], name: 'index_positions_on_platform_id'
  end

  create_table 'strategy_executions', force: :cascade do |t|
    t.bigint 'trading_strategy_id', null: false
    t.bigint 'market_id', null: false
    t.text 'trigger_reason'
    t.decimal 'expected_profit'
    t.decimal 'actual_profit'
    t.string 'status', default: 'pending'
    t.datetime 'executed_at'
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.index ['executed_at'], name: 'index_strategy_executions_on_executed_at'
    t.index ['market_id'], name: 'index_strategy_executions_on_market_id'
    t.index ['status'], name: 'index_strategy_executions_on_status'
    t.index ['trading_strategy_id'], name: 'index_strategy_executions_on_trading_strategy_id'
  end

  create_table 'teams', force: :cascade do |t|
    t.string 'league', null: false
    t.string 'name', null: false
    t.string 'short_name'
    t.string 'timezone'
    t.string 'conference'
    t.string 'division'
    t.jsonb 'platform_identifiers', default: {}
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.index %w[league name], name: 'index_teams_on_league_and_name', unique: true
    t.index ['league'], name: 'index_teams_on_league'
  end

  create_table 'trades', force: :cascade do |t|
    t.bigint 'platform_id', null: false
    t.bigint 'market_id', null: false
    t.string 'side', null: false
    t.string 'action', null: false
    t.decimal 'quantity'
    t.decimal 'price', precision: 10, scale: 4
    t.decimal 'total_cost'
    t.string 'platform_order_id'
    t.string 'platform_trade_id'
    t.string 'status', default: 'pending'
    t.datetime 'filled_at'
    t.datetime 'cancelled_at'
    t.decimal 'fees'
    t.jsonb 'platform_data', default: {}
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.bigint 'strategy_execution_id'
    t.index ['filled_at'], name: 'index_trades_on_filled_at'
    t.index ['market_id'], name: 'index_trades_on_market_id'
    t.index %w[platform_id platform_order_id], name: 'index_trades_on_platform_id_and_platform_order_id',
                                               unique: true
    t.index ['platform_id'], name: 'index_trades_on_platform_id'
    t.index ['platform_order_id'], name: 'index_trades_on_platform_order_id'
    t.index ['strategy_execution_id'], name: 'index_trades_on_strategy_execution_id'
  end

  create_table 'trading_strategies', force: :cascade do |t|
    t.string 'name', null: false
    t.text 'description'
    t.string 'strategy_type'
    t.integer 'platform_ids', default: [], array: true
    t.boolean 'is_active', default: true
    t.jsonb 'config', default: {}
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.bigint 'user_id', null: false
    t.index ['is_active'], name: 'index_trading_strategies_on_is_active'
    t.index ['strategy_type'], name: 'index_trading_strategies_on_strategy_type'
    t.index ['user_id'], name: 'index_trading_strategies_on_user_id'
  end

  create_table 'users', force: :cascade do |t|
    t.string 'email', default: '', null: false
    t.string 'encrypted_password', default: '', null: false
    t.string 'reset_password_token'
    t.datetime 'reset_password_sent_at'
    t.datetime 'remember_created_at'
    t.datetime 'created_at', null: false
    t.datetime 'updated_at', null: false
    t.index ['email'], name: 'index_users_on_email', unique: true
    t.index ['reset_password_token'], name: 'index_users_on_reset_password_token', unique: true
  end

  add_foreign_key 'events', 'teams', column: 'away_team_id'
  add_foreign_key 'events', 'teams', column: 'home_team_id'
  add_foreign_key 'markets', 'events'
  add_foreign_key 'markets', 'platforms'
  add_foreign_key 'positions', 'markets'
  add_foreign_key 'positions', 'platforms'
  add_foreign_key 'strategy_executions', 'markets'
  add_foreign_key 'strategy_executions', 'trading_strategies'
  add_foreign_key 'trades', 'markets'
  add_foreign_key 'trades', 'platforms'
  add_foreign_key 'trades', 'strategy_executions'
  add_foreign_key 'trading_strategies', 'users'
end
