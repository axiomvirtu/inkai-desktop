-- Migration 005: tambah kolom untuk self-registration
ALTER TABLE users ADD COLUMN phone TEXT DEFAULT '';
ALTER TABLE users ADD COLUMN dojo TEXT DEFAULT '';
ALTER TABLE users ADD COLUMN secondary_roles TEXT DEFAULT '[]';
ALTER TABLE users ADD COLUMN avatar_url TEXT DEFAULT '';
ALTER TABLE users ADD COLUMN registered_at DATETIME;
