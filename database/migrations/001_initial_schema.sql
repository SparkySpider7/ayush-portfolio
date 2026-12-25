-- Migration: 001_initial_schema.sql
-- Purpose:   Create core tables, constraints, triggers, and indexes for the
--            cybersecurity student portfolio and its /admin module.

-- Reusable trigger function to auto-update updated_at timestamps
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- =========================================================
-- 1. ADMIN USERS (Authentication for /admin)
-- =========================================================
CREATE TABLE IF NOT EXISTS admin_users (
    id              SERIAL PRIMARY KEY,
    username        VARCHAR(50)  NOT NULL UNIQUE,
    email           VARCHAR(255) NOT NULL UNIQUE,
    password_hash   TEXT         NOT NULL,
    is_active       BOOLEAN      NOT NULL DEFAULT TRUE,
    last_login_at   TIMESTAMPTZ,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

DROP TRIGGER IF EXISTS trg_admin_users_updated_at ON admin_users;
CREATE TRIGGER trg_admin_users_updated_at
BEFORE UPDATE ON admin_users
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- =========================================================
-- 2. SITE PROFILE (Single-row config: Navbar, Hero, Intros, Footer)
-- =========================================================
CREATE TABLE IF NOT EXISTS site_profile (
    id                  SMALLINT     PRIMARY KEY DEFAULT 1 CHECK (id = 1),
    brand_badge         VARCHAR(20)  NOT NULL DEFAULT 'SEC',
    display_name        VARCHAR(100) NOT NULL,
    is_available        BOOLEAN      NOT NULL DEFAULT TRUE,
    availability_text   VARCHAR(100) NOT NULL DEFAULT 'AVAILABLE FOR OPPORTUNITIES',

    -- Hero section
    avatar_url          TEXT,
    avatar_badge        VARCHAR(40)  DEFAULT 'RED + BLUE',
    hero_eyebrow        VARCHAR(80)  DEFAULT 'HELLO WORLD! I''M',
    hero_title          VARCHAR(150) NOT NULL,
    hero_title_accent   VARCHAR(150) NOT NULL,
    hero_subtitle       VARCHAR(255) NOT NULL,
    hero_bio            TEXT         NOT NULL,
    primary_cta_label   VARCHAR(50)  DEFAULT 'Explore My Work',
    primary_cta_url     VARCHAR(255) DEFAULT '#projects',
    secondary_cta_label VARCHAR(50)  DEFAULT 'Get In Touch',
    secondary_cta_url   VARCHAR(255) DEFAULT '#contact',
    hero_tags           JSONB        NOT NULL DEFAULT '[]'::jsonb,

    -- Section intros & Footer
    profile_heading     VARCHAR(120) DEFAULT 'Beyond the Firewall.',
    profile_summary     TEXT,
    contact_heading     VARCHAR(120) DEFAULT 'Start a Conversation.',
    contact_summary     TEXT,
    footer_quote        VARCHAR(255) DEFAULT '$ Stay curious. Keep learning. Stay secure.',
    footer_label        VARCHAR(120) DEFAULT 'Threat Desk Workbench',

    updated_at          TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

DROP TRIGGER IF EXISTS trg_site_profile_updated_at ON site_profile;
CREATE TRIGGER trg_site_profile_updated_at
BEFORE UPDATE ON site_profile
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- =========================================================
-- 3. FOCUS AREAS (01 // PROFILE)
-- =========================================================
CREATE TABLE IF NOT EXISTS focus_areas (
    id              SERIAL PRIMARY KEY,
    title           VARCHAR(100) NOT NULL,
    subtitle        VARCHAR(150) NOT NULL,
    icon_key        VARCHAR(50)  NOT NULL DEFAULT 'shield',
    accent_color    VARCHAR(20)  NOT NULL DEFAULT 'red'
                    CHECK (accent_color IN ('red', 'blue', 'neutral')),
    display_order   INTEGER      NOT NULL DEFAULT 0,
    is_visible      BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_focus_areas_order
    ON focus_areas (is_visible, display_order, id);

DROP TRIGGER IF EXISTS trg_focus_areas_updated_at ON focus_areas;
CREATE TRIGGER trg_focus_areas_updated_at
BEFORE UPDATE ON focus_areas
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- =========================================================
-- 4. EXPERIENCES (02 // EXPERIENCE)
-- =========================================================
CREATE TABLE IF NOT EXISTS experiences (
    id              SERIAL PRIMARY KEY,
    role_title      VARCHAR(120) NOT NULL,
    organization    VARCHAR(120) NOT NULL,
    work_mode       VARCHAR(50),
    status_label    VARCHAR(40)  NOT NULL DEFAULT 'Completed',
    role_type       VARCHAR(40)  NOT NULL DEFAULT 'Internship',
    date_range      VARCHAR(60)  NOT NULL,
    is_current      BOOLEAN      NOT NULL DEFAULT FALSE,
    description     TEXT         NOT NULL,
    accent_color    VARCHAR(20)  NOT NULL DEFAULT 'blue'
                    CHECK (accent_color IN ('red', 'blue', 'neutral')),
    display_order   INTEGER      NOT NULL DEFAULT 0,
    is_visible      BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_experiences_order
    ON experiences (is_visible, display_order, id);

DROP TRIGGER IF EXISTS trg_experiences_updated_at ON experiences;
CREATE TRIGGER trg_experiences_updated_at
BEFORE UPDATE ON experiences
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- =========================================================
-- 5. EDUCATION (03 // EDUCATION)
-- =========================================================
CREATE TABLE IF NOT EXISTS education (
    id              SERIAL PRIMARY KEY,
    degree          VARCHAR(150) NOT NULL,
    institution     VARCHAR(150) NOT NULL,
    date_range      VARCHAR(60)  NOT NULL,
    gpa_honors      VARCHAR(120),
    coursework      TEXT,
    accent_color    VARCHAR(20)  NOT NULL DEFAULT 'blue'
                    CHECK (accent_color IN ('red', 'blue', 'neutral')),
    display_order   INTEGER      NOT NULL DEFAULT 0,
    is_visible      BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_education_order
    ON education (is_visible, display_order, id);

DROP TRIGGER IF EXISTS trg_education_updated_at ON education;
CREATE TRIGGER trg_education_updated_at
BEFORE UPDATE ON education
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- =========================================================
-- 6. PROJECTS (04 // PROJECTS)
-- =========================================================
CREATE TABLE IF NOT EXISTS projects (
    id                  SERIAL PRIMARY KEY,
    title               VARCHAR(150) NOT NULL,
    slug                VARCHAR(160) NOT NULL UNIQUE,
    category_label      VARCHAR(60)  NOT NULL,
    filter_key          VARCHAR(40)  NOT NULL,
    summary             TEXT         NOT NULL,
    content_markdown    TEXT,
    cover_image_url     TEXT,
    repo_url            TEXT,
    live_url            TEXT,
    tech_stack          TEXT[]       NOT NULL DEFAULT '{}',
    accent_color        VARCHAR(20)  NOT NULL DEFAULT 'red'
                        CHECK (accent_color IN ('red', 'blue', 'neutral')),
    is_featured         BOOLEAN      NOT NULL DEFAULT TRUE,
    is_published        BOOLEAN      NOT NULL DEFAULT TRUE,
    display_order       INTEGER      NOT NULL DEFAULT 0,
    created_at          TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_projects_filter_published
    ON projects (filter_key, is_published, display_order, id);

DROP TRIGGER IF EXISTS trg_projects_updated_at ON projects;
CREATE TRIGGER trg_projects_updated_at
BEFORE UPDATE ON projects
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- =========================================================
-- 7. SKILLS (05 // SKILLS)
-- =========================================================
CREATE TABLE IF NOT EXISTS skills (
    id              SERIAL PRIMARY KEY,
    name            VARCHAR(80)  NOT NULL UNIQUE,
    category        VARCHAR(60),
    display_order   INTEGER      NOT NULL DEFAULT 0,
    is_visible      BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_skills_order
    ON skills (is_visible, display_order, id);

DROP TRIGGER IF EXISTS trg_skills_updated_at ON skills;
CREATE TRIGGER trg_skills_updated_at
BEFORE UPDATE ON skills
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- =========================================================
-- 8. CERTIFICATIONS (06 // CERTIFICATIONS)
-- =========================================================
CREATE TABLE IF NOT EXISTS certifications (
    id              SERIAL PRIMARY KEY,
    name            VARCHAR(150) NOT NULL,
    issuer          VARCHAR(120),
    status_label    VARCHAR(40)  NOT NULL DEFAULT 'Verified',
    year_label      VARCHAR(20)  NOT NULL,
    credential_id   VARCHAR(120),
    credential_url  TEXT,
    accent_color    VARCHAR(20)  NOT NULL DEFAULT 'blue'
                    CHECK (accent_color IN ('red', 'blue', 'neutral')),
    display_order   INTEGER      NOT NULL DEFAULT 0,
    is_visible      BOOLEAN      NOT NULL DEFAULT TRUE,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_certifications_order
    ON certifications (is_visible, display_order, id);

DROP TRIGGER IF EXISTS trg_certifications_updated_at ON certifications;
CREATE TRIGGER trg_certifications_updated_at
BEFORE UPDATE ON certifications
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- =========================================================
-- 9. WRITEUPS / BLOGS (07 // BLOGS)
-- =========================================================
CREATE TABLE IF NOT EXISTS writeups (
    id                  SERIAL PRIMARY KEY,
    title               VARCHAR(180) NOT NULL,
    slug                VARCHAR(190) NOT NULL UNIQUE,
    category_label      VARCHAR(60)  NOT NULL,
    excerpt             TEXT         NOT NULL,
    content_markdown    TEXT         NOT NULL,
    cover_image_url     TEXT,
    tags                TEXT[]       NOT NULL DEFAULT '{}',
    reading_time_mins   INTEGER      NOT NULL DEFAULT 5,
    accent_color        VARCHAR(20)  NOT NULL DEFAULT 'red'
                        CHECK (accent_color IN ('red', 'blue', 'neutral')),
    is_published        BOOLEAN      NOT NULL DEFAULT FALSE,
    published_at        TIMESTAMPTZ,
    created_at          TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_writeups_published
    ON writeups (is_published, published_at DESC NULLS LAST, id DESC);

CREATE INDEX IF NOT EXISTS idx_writeups_search
    ON writeups USING GIN (
        to_tsvector(
            'english',
            coalesce(title, '') || ' ' ||
            coalesce(category_label, '') || ' ' ||
            coalesce(excerpt, '') || ' ' ||
            coalesce(content_markdown, '')
        )
    );

DROP TRIGGER IF EXISTS trg_writeups_updated_at ON writeups;
CREATE TRIGGER trg_writeups_updated_at
BEFORE UPDATE ON writeups
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

-- =========================================================
-- 10. CONTACT MESSAGES (08 // CONTACT)
-- =========================================================
CREATE TABLE IF NOT EXISTS contact_messages (
    id              SERIAL PRIMARY KEY,
    sender_name     VARCHAR(120) NOT NULL,
    sender_email    VARCHAR(255) NOT NULL,
    message         TEXT         NOT NULL,
    status          VARCHAR(20)  NOT NULL DEFAULT 'unread'
                    CHECK (status IN ('unread', 'read', 'replied', 'archived')),
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_contact_messages_status_created
    ON contact_messages (status, created_at DESC);
