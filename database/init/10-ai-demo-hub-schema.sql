-- ==========================================================================
-- AI Demo Hub - Full Database Schema
-- Version: 1.0
-- Engine: PostgreSQL
-- Author: Miguel Díaz 
-- Description:
--   Defines the base relational schema for AI Demo Hub including:
--   Core catalogs, users, LLM sessions, messages, automation (n8n),
--   and monitoring modules.
-- ==========================================================================

BEGIN;

-- ============================================================
-- Table: core_status
-- Description: Stores generic status types for entities and workflows.
-- ============================================================

CREATE TABLE IF NOT EXISTS public.core_status (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    code VARCHAR(50) NOT NULL UNIQUE,
    label VARCHAR(100) NOT NULL,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE
);

-- ============================================================
-- Table: usr_user
-- Description: Stores platform users (developers, admins, testers).
-- ============================================================

CREATE TABLE IF NOT EXISTS public.usr_user (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    password_hash VARCHAR(255),
    role VARCHAR(50) DEFAULT 'developer',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE
);

-- ============================================================
-- Table: llm_model
-- Description: Catalog of supported LLM models (GPT, Claude, Azure, etc.)
-- ============================================================

CREATE TABLE IF NOT EXISTS public.llm_model (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    provider VARCHAR(100) NOT NULL,          -- e.g., OpenAI, Anthropic, Azure
    model_name VARCHAR(150) NOT NULL,        -- e.g., gpt-4-turbo
    context_length INT,
    max_output_tokens INT,
    temperature DECIMAL(3,2) DEFAULT 1.00,
    api_base_url TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE
);

-- ============================================================
-- Table: llm_session
-- Description: Stores chat or inference sessions initiated by a user.
-- ============================================================

CREATE TABLE IF NOT EXISTS public.llm_session (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL,
    model_id UUID NOT NULL,
    title VARCHAR(150),
    total_tokens INT DEFAULT 0,
    status_id UUID,
    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ended_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,

    CONSTRAINT fk_llm_session_user FOREIGN KEY (user_id)
        REFERENCES public.usr_user(id),

    CONSTRAINT fk_llm_session_model FOREIGN KEY (model_id)
        REFERENCES public.llm_model(id),

    CONSTRAINT fk_llm_session_status FOREIGN KEY (status_id)
        REFERENCES public.core_status(id)
);

CREATE INDEX idx_llm_session_user ON public.llm_session (user_id);
CREATE INDEX idx_llm_session_model ON public.llm_session (model_id);
CREATE INDEX idx_llm_session_status ON public.llm_session (status_id);

-- ============================================================
-- Table: llm_message
-- Description: Stores messages exchanged within a session (prompt, assistant, system).
-- ============================================================

CREATE TABLE IF NOT EXISTS public.llm_message (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    session_id UUID NOT NULL,
    role VARCHAR(50) NOT NULL,               -- user / assistant / system
    content TEXT NOT NULL,
    token_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,

    CONSTRAINT fk_llm_message_session FOREIGN KEY (session_id)
        REFERENCES public.llm_session(id)
);

CREATE INDEX idx_llm_message_session ON public.llm_message (session_id);

-- ============================================================
-- Table: llm_prompt_template
-- Description: Stores reusable prompt templates with metadata and versioning.
-- ============================================================

CREATE TABLE IF NOT EXISTS public.llm_prompt_template (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(150) NOT NULL UNIQUE,
    description TEXT,
    content TEXT NOT NULL,
    category VARCHAR(100),
    version VARCHAR(20) DEFAULT '1.0',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE
);

-- ============================================================
-- Table: wf_workflow
-- Description: Stores registered n8n workflows integrated with the demo hub.
-- ============================================================

CREATE TABLE IF NOT EXISTS public.wf_workflow (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name VARCHAR(150) NOT NULL,
    description TEXT,
    n8n_id VARCHAR(100) NOT NULL,
    category VARCHAR(100),
    status_id UUID,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,

    CONSTRAINT fk_wf_workflow_status FOREIGN KEY (status_id)
        REFERENCES public.core_status(id)
);

CREATE INDEX idx_wf_workflow_status ON public.wf_workflow (status_id);

-- ============================================================
-- Table: wf_execution
-- Description: Stores execution logs of workflows with start/end timestamps.
-- ============================================================

CREATE TABLE IF NOT EXISTS public.wf_execution (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    workflow_id UUID NOT NULL,
    user_id UUID,
    started_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    ended_at TIMESTAMP,
    status_id UUID,
    log TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,

    CONSTRAINT fk_wf_execution_workflow FOREIGN KEY (workflow_id)
        REFERENCES public.wf_workflow(id),

    CONSTRAINT fk_wf_execution_user FOREIGN KEY (user_id)
        REFERENCES public.usr_user(id),

    CONSTRAINT fk_wf_execution_status FOREIGN KEY (status_id)
        REFERENCES public.core_status(id)
);

CREATE INDEX idx_wf_execution_workflow ON public.wf_execution (workflow_id);
CREATE INDEX idx_wf_execution_user ON public.wf_execution (user_id);
CREATE INDEX idx_wf_execution_status ON public.wf_execution (status_id);

-- ============================================================
-- Table: mon_request_log
-- Description: Logs each request made to an LLM API including timing and cost info.
-- ============================================================

CREATE TABLE IF NOT EXISTS public.mon_request_log (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    session_id UUID,
    model_id UUID,
    endpoint VARCHAR(200),
    tokens_input INT,
    tokens_output INT,
    latency_ms INT,
    cost_usd DECIMAL(10,4),
    status_code INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,

    CONSTRAINT fk_mon_request_session FOREIGN KEY (session_id)
        REFERENCES public.llm_session(id),

    CONSTRAINT fk_mon_request_model FOREIGN KEY (model_id)
        REFERENCES public.llm_model(id)
);

CREATE INDEX idx_mon_request_session ON public.mon_request_log (session_id);
CREATE INDEX idx_mon_request_model ON public.mon_request_log (model_id);
CREATE INDEX idx_mon_request_status_code ON public.mon_request_log (status_code);

-- ============================================================
-- Table: mon_metric_snapshot
-- Description: Stores aggregated daily metrics for dashboards and reporting.
-- ============================================================

CREATE TABLE IF NOT EXISTS public.mon_metric_snapshot (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    date_key DATE NOT NULL,
    total_sessions INT DEFAULT 0,
    total_requests INT DEFAULT 0,
    total_tokens INT DEFAULT 0,
    total_cost_usd DECIMAL(12,4) DEFAULT 0.0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE
);

CREATE INDEX idx_mon_metric_date ON public.mon_metric_snapshot (date_key);


-- ============================================================
-- Final note
-- The schema above provides the full base for AI Demo Hub:
-- - core_status: generic catalog for entity states
-- - usr_user: base users for testing
-- - llm_*: large language model sessions, templates, and messages
-- - wf_*: automation (n8n) workflows and executions
-- - mon_*: monitoring and metrics for Prometheus/Grafana dashboards
-- ============================================================,
END;