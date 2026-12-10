CREATE TABLE IF NOT EXISTS image_links (slug TEXT PRIMARY KEY, image_id TEXT NOT NULL, kind TEXT NOT NULL CHECK(kind IN ('viewer','direct')), created_at TEXT NOT NULL, expires_at TEXT, revoked_at TEXT, hits INTEGER NOT NULL DEFAULT 0);
CREATE INDEX IF NOT EXISTS idx_image_links_image ON image_links(image_id);
