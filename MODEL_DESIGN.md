# Model Design for Multi-Platform Prediction Market Trading

## Core Models

### 1. Platform
Stores information about different prediction market platforms (Kalshi, Polymarket, etc.)

- `name` (string, unique) - e.g., "kalshi", "polymarket"
- `display_name` (string)
- `api_base_url` (string)
- `is_active` (boolean)
- `client_class_name` (string) - e.g., "Apis::Kalshi::Client"
- `config` (jsonb) - platform-specific configuration
- `created_at`, `updated_at`

### 2. Team
Team information (platform-agnostic, league-agnostic)

- `league` (string, indexed) - e.g., "nfl", "nba", "mlb", "nhl"
- `name` (string)
- `short_name` (string)
- `timezone` (string) - e.g., "America/New_York"
- `conference` (string, nullable) - "AFC", "NFC", "Eastern", "Western" (league-specific)
- `division` (string, nullable) - League-specific division name
- `platform_identifiers` (jsonb) - Maps platform names to their IDs
  ```json
  {
    "kalshi": "08c52d1f-7ce1-445f-be72-97de0554ecc8",
    "polymarket": "123456"
  }
  ```
- `created_at`, `updated_at`

Indexes:
- `[league, name]` (unique) - Ensure team names are unique within a league

### 3. Event
Represents a game/event that may exist on multiple platforms

- `title` (string)
- `description` (text)
- `scheduled_start_time` (datetime)
- `home_team_id` (foreign key to Team)
- `away_team_id` (foreign key to Team)
- `event_type` (string) - e.g., "nfl_game", "nba_game", "mlb_game"
- `status` (string) - "scheduled", "live", "completed"
- `platform_identifiers` (jsonb) - Maps platform names to their event tickers/IDs
  ```json
  {
    "kalshi": "KXNFLGAME-25DEC27BALGB",
    "polymarket": "market-id-123"
  }
  ```
- `raw_data` (jsonb) - Store platform-specific raw data
- `created_at`, `updated_at`

### 4. Market
A market from any platform (binary, scalar, etc.)

- `platform_id` (foreign key to Platform)
- `event_id` (foreign key to Event)
- `platform_market_id` (string, indexed) - Platform's unique identifier (ticker/ID)
- `market_type` (string) - "binary", "scalar", etc.
- `title` (string)
- `subtitle` (string)
- `status` (string) - "active", "closed", "resolved"
- `yes_ask`, `yes_bid`, `no_ask`, `no_bid` (decimal, precision: 10, scale: 4)
- `last_price` (decimal, precision: 10, scale: 4)
- `liquidity` (decimal) - in platform's native currency
- `close_time` (datetime)
- `expiration_time` (datetime)
- `resolved_outcome` (string) - "yes", "no", "cancelled" (null if not resolved)
- `platform_data` (jsonb) - Platform-specific fields stored as JSON
- `last_synced_at` (datetime)
- `created_at`, `updated_at`

Indexes:
- `[platform_id, platform_market_id]` (unique)
- `[event_id]`
- `[status, platform_id]`

### 5. Position
Current holdings across platforms

- `platform_id` (foreign key to Platform)
- `market_id` (foreign key to Market)
- `side` (string) - "yes" or "no"
- `quantity` (decimal)
- `average_entry_price` (decimal, precision: 10, scale: 4)
- `current_price` (decimal, precision: 10, scale: 4)
- `unrealized_pnl` (decimal)
- `realized_pnl` (decimal)
- `platform_position_id` (string) - Reference to platform's position ID
- `last_synced_at` (datetime)
- `created_at`, `updated_at`

Indexes:
- `[platform_id, market_id, side]` (unique)

### 6. Trade
Executed trades across platforms

- `platform_id` (foreign key to Platform)
- `market_id` (foreign key to Market)
- `side` (string) - "yes" or "no"
- `action` (string) - "buy" or "sell"
- `quantity` (decimal)
- `price` (decimal, precision: 10, scale: 4)
- `total_cost` (decimal) - quantity * price
- `platform_order_id` (string) - Platform's order ID for reference
- `platform_trade_id` (string) - Platform's trade ID if different from order
- `status` (string) - "pending", "filled", "partially_filled", "cancelled", "rejected"
- `filled_at` (datetime)
- `cancelled_at` (datetime)
- `fees` (decimal)
- `platform_data` (jsonb) - Store platform-specific trade data
- `created_at`, `updated_at`

Indexes:
- `[platform_id, platform_order_id]` (unique)
- `[market_id]`
- `[filled_at]`

### 7. TradingStrategy
Strategy configuration (platform-agnostic)

- `name` (string)
- `description` (text)
- `strategy_type` (string) - e.g., "east_west_coast_spread"
- `platform_ids` (array) - Which platforms this strategy trades on
- `is_active` (boolean)
- `config` (jsonb) - Strategy-specific configuration
  ```json
  {
    "min_profit_threshold": 0.05,
    "max_position_size": 1000,
    "leagues": ["nfl"],
    "allowed_event_types": ["nfl_game"],
    "filters": {
      "timezone_match": "east_vs_west_coast"
    }
  }
  ```
- `created_at`, `updated_at`

### 8. StrategyExecution
Track strategy executions

- `trading_strategy_id` (foreign key to TradingStrategy)
- `market_id` (foreign key to Market)
- `trigger_reason` (text) - Why this trade was executed
- `expected_profit` (decimal)
- `actual_profit` (decimal)
- `status` (string) - "pending", "executed", "failed"
- `executed_at` (datetime)
- `created_at`, `updated_at`

## Key Design Decisions

1. **Platform Polymorphism**: Markets, Positions, and Trades all reference a Platform, allowing multi-platform support
2. **Platform Identifiers**: Store platform-specific IDs in JSONB columns for flexibility
3. **Platform Data**: Store raw platform-specific data in JSONB for future reference and debugging
4. **Currency Normalization**: All prices stored as decimals; conversion handled at application layer if needed
5. **Event Abstraction**: Events are platform-agnostic, allowing cross-platform arbitrage opportunities

## Benefits

- ✅ Easy to add new platforms (just add Platform record and implement client)
- ✅ Can identify same event across platforms
- ✅ Track positions and trades across all platforms in one place
- ✅ Strategies can operate across multiple platforms
- ✅ Maintain platform-specific data without cluttering schema
- ✅ Easy to query "all active markets" or "all positions" regardless of platform

