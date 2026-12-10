CREATE TABLE IF NOT EXISTS albums (id TEXT PRIMARY KEY, title TEXT NOT NULL, created_at TEXT NOT NULL, revoked_at TEXT);
CREATE TABLE IF NOT EXISTS album_items (album_id TEXT NOT NULL, image_id TEXT NOT NULL, position INTEGER NOT NULL DEFAULT 0, PRIMARY KEY(album_id,image_id));
CREATE INDEX IF NOT EXISTS idx_album_items ON album_items(album_id,position);
