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
  share_embed INTEGER NOT NULL DEFAULT 1,
  owner_only INTEGER NOT NULL DEFAULT 0 CHECK(owner_only IN (0,1))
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

CREATE TABLE IF NOT EXISTS public_users (id TEXT PRIMARY KEY, username TEXT NOT NULL UNIQUE, password_hash TEXT NOT NULL, created_at TEXT NOT NULL, suspended INTEGER NOT NULL DEFAULT 0, api_hash TEXT);
CREATE TABLE IF NOT EXISTS public_sessions (token_hash TEXT PRIMARY KEY, user_id TEXT NOT NULL, expires_at INTEGER NOT NULL);
CREATE INDEX IF NOT EXISTS idx_public_sessions_user ON public_sessions(user_id);
CREATE TABLE IF NOT EXISTS public_images (id TEXT PRIMARY KEY, owner_id TEXT NOT NULL, object_key TEXT NOT NULL UNIQUE, filename TEXT NOT NULL, content_type TEXT NOT NULL, size_bytes INTEGER NOT NULL, sha256 TEXT NOT NULL, created_at TEXT NOT NULL, state TEXT NOT NULL DEFAULT 'pending', thumb_bytes INTEGER NOT NULL DEFAULT 0);
CREATE INDEX IF NOT EXISTS idx_public_images_owner ON public_images(owner_id,state,created_at DESC);
CREATE TABLE IF NOT EXISTS public_reports (id TEXT PRIMARY KEY, image_id TEXT NOT NULL, reason TEXT NOT NULL, created_at TEXT NOT NULL, resolved_at TEXT);
CREATE TABLE IF NOT EXISTS public_settings (id INTEGER PRIMARY KEY CHECK(id=1), registration_open INTEGER NOT NULL DEFAULT 0, uploads_open INTEGER NOT NULL DEFAULT 0);
INSERT OR IGNORE INTO public_settings(id,registration_open,uploads_open) VALUES(1,0,0);
