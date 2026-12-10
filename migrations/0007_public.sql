CREATE TABLE IF NOT EXISTS public_users (id TEXT PRIMARY KEY, username TEXT NOT NULL UNIQUE, password_hash TEXT NOT NULL, created_at TEXT NOT NULL, suspended INTEGER NOT NULL DEFAULT 0, api_hash TEXT);
CREATE TABLE IF NOT EXISTS public_sessions (token_hash TEXT PRIMARY KEY, user_id TEXT NOT NULL, expires_at INTEGER NOT NULL);
CREATE INDEX IF NOT EXISTS idx_public_sessions_user ON public_sessions(user_id);
CREATE TABLE IF NOT EXISTS public_images (id TEXT PRIMARY KEY, owner_id TEXT NOT NULL, object_key TEXT NOT NULL UNIQUE, filename TEXT NOT NULL, content_type TEXT NOT NULL, size_bytes INTEGER NOT NULL, sha256 TEXT NOT NULL, created_at TEXT NOT NULL, state TEXT NOT NULL DEFAULT 'pending');
CREATE INDEX IF NOT EXISTS idx_public_images_owner ON public_images(owner_id,state,created_at DESC);
CREATE TABLE IF NOT EXISTS public_reports (id TEXT PRIMARY KEY, image_id TEXT NOT NULL, reason TEXT NOT NULL, created_at TEXT NOT NULL, resolved_at TEXT);
CREATE TABLE IF NOT EXISTS public_settings (id INTEGER PRIMARY KEY CHECK(id=1), registration_open INTEGER NOT NULL DEFAULT 0, uploads_open INTEGER NOT NULL DEFAULT 0);
INSERT OR IGNORE INTO public_settings(id,registration_open,uploads_open) VALUES(1,0,0);
