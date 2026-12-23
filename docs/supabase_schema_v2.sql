-- Fantasy Typing — Relational Database Schema v2 (Supabase / PostgreSQL)
-- Run this script once in Supabase Dashboard -> SQL Editor

-- 1. Ensure players.account_name is UNIQUE so child tables can FK-join cleanly
ALTER TABLE players
  ADD COLUMN IF NOT EXISTS gems INT NOT NULL DEFAULT 100,
  ADD COLUMN IF NOT EXISTS hero_level INT NOT NULL DEFAULT 1,
  ADD COLUMN IF NOT EXISTS hero_exp INT NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS unlocked_chapter INT NOT NULL DEFAULT 0;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'players_account_name_unique'
  ) THEN
    ALTER TABLE players ADD CONSTRAINT players_account_name_unique UNIQUE (account_name);
  END IF;
END $$;

-- 2. Relational Inventory & Equipped Gear Table (1 row per item — scales cleanly & supports Auction House)
CREATE TABLE IF NOT EXISTS player_items (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  account_name TEXT NOT NULL REFERENCES players(account_name) ON DELETE CASCADE,
  slot TEXT NOT NULL CHECK (slot IN ('weapon', 'helmet', 'armor', 'boots', 'ring', 'amulet')),
  hero_class TEXT NOT NULL DEFAULT 'any',
  tier SMALLINT NOT NULL DEFAULT 1 CHECK (tier BETWEEN 1 AND 5),
  enhance_level SMALLINT NOT NULL DEFAULT 0 CHECK (enhance_level BETWEEN 0 AND 15),
  req_level SMALLINT NOT NULL DEFAULT 1,
  bonus_cp INT NOT NULL DEFAULT 0,
  is_equipped BOOLEAN NOT NULL DEFAULT FALSE,
  is_listed BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_player_items_account ON player_items(account_name);
CREATE INDEX IF NOT EXISTS idx_player_items_equipped ON player_items(account_name, is_equipped);

-- 3. Relational Runes Table (1 row per owned Rune per account)
CREATE TABLE IF NOT EXISTS player_runes (
  id BIGSERIAL PRIMARY KEY,
  account_name TEXT NOT NULL REFERENCES players(account_name) ON DELETE CASCADE,
  rune_id TEXT NOT NULL CHECK (rune_id IN ('fire', 'frost', 'lightning', 'poison', 'holy')),
  is_equipped BOOLEAN NOT NULL DEFAULT FALSE,
  acquired_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (account_name, rune_id)
);

CREATE INDEX IF NOT EXISTS idx_player_runes_account ON player_runes(account_name);

-- 4. Auction House Listings Table (JOINs with player_items & players)
CREATE TABLE IF NOT EXISTS auction_listings (
  id BIGSERIAL PRIMARY KEY,
  item_id UUID NOT NULL REFERENCES player_items(id) ON DELETE CASCADE,
  seller_account TEXT NOT NULL REFERENCES players(account_name) ON DELETE CASCADE,
  price_gems INT NOT NULL CHECK (price_gems > 0),
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'sold', 'cancelled')),
  buyer_account TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  sold_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_auction_active ON auction_listings(status, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_auction_seller ON auction_listings(seller_account);
