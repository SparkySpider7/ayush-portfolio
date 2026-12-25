-- Rollback for 001_initial_schema.sql
-- Destructive: drops all portfolio tables and the timestamp trigger function.

DROP TABLE IF EXISTS contact_messages CASCADE;
DROP TABLE IF EXISTS writeups CASCADE;
DROP TABLE IF EXISTS certifications CASCADE;
DROP TABLE IF EXISTS skills CASCADE;
DROP TABLE IF EXISTS projects CASCADE;
DROP TABLE IF EXISTS education CASCADE;
DROP TABLE IF EXISTS experiences CASCADE;
DROP TABLE IF EXISTS focus_areas CASCADE;
DROP TABLE IF EXISTS site_profile CASCADE;
DROP TABLE IF EXISTS admin_users CASCADE;

DROP FUNCTION IF EXISTS set_updated_at();
