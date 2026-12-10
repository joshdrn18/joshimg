CREATE TABLE IF NOT EXISTS images (
  id TEXT PRIMARY KEY,
  object_key TEXT NOT NULL UNIQUE,
  filename TEXT NOT NULL,
  content_type TEXT NOT NULL,
  size_bytes INTEGER NOT NULL,
  created_at TEXT NOT NULL,
  folder TEXT NOT NULL DEFAULT '',
  tags TEXT NOT NULL DEFAULT '[]',
  favorite INTEGER NOT NULL DEFAULT 0 CHECK(favorite IN (0,1)),
  deleted_at TEXT,
  sha256 TEXT,
  share_hash TEXT,
  share_expires TEXT,
  share_version INTEGER NOT NULL DEFAULT 0,
  share_embed INTEGER NOT NULL DEFAULT 1
);
CREATE INDEX IF NOT EXISTS idx_images_created_at ON images(created_at DESC);
CREATE TABLE IF NOT EXISTS folders (name TEXT PRIMARY KEY, created_at TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS activity (id INTEGER PRIMARY KEY AUTOINCREMENT, action TEXT NOT NULL, image_id TEXT, detail TEXT NOT NULL DEFAULT '', created_at TEXT NOT NULL);
CREATE INDEX IF NOT EXISTS idx_images_active ON images(deleted_at, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_images_hash ON images(sha256);
INSERT OR IGNORE INTO folders(name,created_at) SELECT DISTINCT folder,datetime('now') FROM images WHERE folder<>'';
CREATE TABLE IF NOT EXISTS image_views (image_id TEXT NOT NULL, day TEXT NOT NULL, viewer_hits INTEGER NOT NULL DEFAULT 0, direct_hits INTEGER NOT NULL DEFAULT 0, PRIMARY KEY(image_id,day));
CREATE TABLE IF NOT EXISTS rate_limits (scope TEXT NOT NULL, bucket TEXT NOT NULL, window INTEGER NOT NULL, hits INTEGER NOT NULL DEFAULT 0, PRIMARY KEY(scope,bucket,window));
CREATE INDEX IF NOT EXISTS idx_rate_window ON rate_limits(window);

CREATE TABLE IF NOT EXISTS albums (id TEXT PRIMARY KEY, title TEXT NOT NULL, created_at TEXT NOT NULL, revoked_at TEXT);
CREATE TABLE IF NOT EXISTS album_items (album_id TEXT NOT NULL, image_id TEXT NOT NULL, position INTEGER NOT NULL DEFAULT 0, PRIMARY KEY(album_id,image_id));
CREATE INDEX IF NOT EXISTS idx_album_items ON album_items(album_id,position);

CREATE TABLE IF NOT EXISTS image_links (slug TEXT PRIMARY KEY, image_id TEXT NOT NULL, kind TEXT NOT NULL CHECK(kind IN ('viewer','direct')), created_at TEXT NOT NULL, expires_at TEXT, revoked_at TEXT, hits INTEGER NOT NULL DEFAULT 0);
CREATE INDEX IF NOT EXISTS idx_image_links_image ON image_links(image_id);
