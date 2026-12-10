ALTER TABLE images ADD COLUMN deleted_at TEXT;
ALTER TABLE images ADD COLUMN sha256 TEXT;
CREATE TABLE IF NOT EXISTS folders (name TEXT PRIMARY KEY, created_at TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS activity (id INTEGER PRIMARY KEY AUTOINCREMENT, action TEXT NOT NULL, image_id TEXT, detail TEXT NOT NULL DEFAULT '', created_at TEXT NOT NULL);
CREATE INDEX IF NOT EXISTS idx_images_active ON images(deleted_at, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_images_hash ON images(sha256);
INSERT OR IGNORE INTO folders(name,created_at) SELECT DISTINCT folder,datetime('now') FROM images WHERE folder<>'';
