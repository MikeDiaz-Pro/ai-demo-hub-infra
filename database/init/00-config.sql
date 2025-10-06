-- ==========================================================================
-- AI Demo Hub - PostgreSQL Initial Configuration
-- Archivo: 00-config.sql
-- Objetivo: aplicar configuraciones generales de entorno SQL
-- ==========================================================================

-- 1. Encoding y locale
-- Forzamos UTF-8 en todo el clúster para soporte total de caracteres.
ALTER DATABASE postgres SET client_encoding = 'UTF8';
ALTER DATABASE postgres SET server_encoding = 'UTF8';
ALTER DATABASE postgres SET lc_collate = 'en_US.UTF-8';
ALTER DATABASE postgres SET lc_ctype   = 'en_US.UTF-8';
ALTER DATABASE postgres SET default_text_search_config = 'pg_catalog.english';

-- 2. Configuración de zona horaria
-- Recomendado: UTC en servidores y local configurable en apps.
ALTER DATABASE postgres SET timezone TO 'UTC';

-- 3. Performance base (desarrollo)
-- Ajustes leves que mejoran rendimiento sin comprometer integridad.
ALTER SYSTEM SET shared_buffers = '256MB';
ALTER SYSTEM SET work_mem = '16MB';
ALTER SYSTEM SET maintenance_work_mem = '64MB';
ALTER SYSTEM SET effective_cache_size = '512MB';
ALTER SYSTEM SET random_page_cost = 1.1;
ALTER SYSTEM SET seq_page_cost = 1.0;

-- 4. Logging y diagnóstico
ALTER SYSTEM SET logging_collector = 'on';
ALTER SYSTEM SET log_statement = 'none';  -- 'all' si quieres depurar queries
ALTER SYSTEM SET log_min_duration_statement = 500;  -- Log >500ms
ALTER SYSTEM SET log_timezone = 'UTC';
ALTER SYSTEM SET log_checkpoints = 'on';
ALTER SYSTEM SET log_connections = 'on';
ALTER SYSTEM SET log_disconnections = 'on';

-- 5. Default storage and compatibility
ALTER SYSTEM SET default_toast_compression = 'lz4';
ALTER SYSTEM SET track_io_timing = 'on';
ALTER SYSTEM SET track_functions = 'pl';
ALTER SYSTEM SET standard_conforming_strings = 'on';
ALTER SYSTEM SET bytea_output = 'hex';

-- 6. Extensiones recomendadas (se crean solo si existen)
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pgcrypto";
CREATE EXTENSION IF NOT EXISTS "citext";          -- case-insensitive text
CREATE EXTENSION IF NOT EXISTS "hstore";          -- key/value pairs
CREATE EXTENSION IF NOT EXISTS "pg_trgm";         -- text similarity
CREATE EXTENSION IF NOT EXISTS "btree_gin";       -- advanced indexing
CREATE EXTENSION IF NOT EXISTS "btree_gist";      -- advanced indexing

-- 7. Verificación rápida
\echo ' PostgreSQL environment configured (UTF8, UTC, optimized settings).'