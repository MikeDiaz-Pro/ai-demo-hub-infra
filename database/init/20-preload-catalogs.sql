-- ==========================================================================
-- AI Demo Hub - Preload Catalogs
-- Version: 1.0
-- Description:
--   Inserts initial data for core catalogs (statuses, roles, LLM models, etc.)
--   following Confidex SQL standards (UUID PKs, timestamps, logical deletion).
-- ==========================================================================

BEGIN;

-- ============================================================
-- CORE STATUS
-- ============================================================

INSERT INTO public.core_status (id, code, label, description)
VALUES
  (gen_random_uuid(), 'ACTIVE', 'Active', 'Entity is active and available.'),
  (gen_random_uuid(), 'INACTIVE', 'Inactive', 'Entity is inactive but retained.'),
  (gen_random_uuid(), 'PENDING', 'Pending', 'Entity is pending processing or approval.'),
  (gen_random_uuid(), 'ERROR', 'Error', 'Entity encountered an execution error.'),
  (gen_random_uuid(), 'COMPLETED', 'Completed', 'Entity completed successfully.'),
  (gen_random_uuid(), 'FAILED', 'Failed', 'Entity failed during execution.'),
  (gen_random_uuid(), 'RUNNING', 'Running', 'Entity currently in execution.');

-- ============================================================
-- USERS
-- (passwords can be left empty for dev mode)
-- ============================================================

INSERT INTO public.usr_user (id, full_name, email, password_hash, role)
VALUES
  (gen_random_uuid(), 'System Admin', 'admin@aidemohub.local', NULL, 'admin'),
  (gen_random_uuid(), 'Demo Developer', 'dev@aidemohub.local', NULL, 'developer');

-- ============================================================
-- LLM MODELS
-- Predefined set of common models for demos and benchmarks.
-- ============================================================

INSERT INTO public.llm_model (id, provider, model_name, context_length, max_output_tokens, temperature, api_base_url)
VALUES
  (gen_random_uuid(), 'OpenAI', 'gpt-4o-mini', 128000, 4096, 1.0, 'https://api.openai.com/v1'),
  (gen_random_uuid(), 'OpenAI', 'gpt-4-turbo', 128000, 4096, 1.0, 'https://api.openai.com/v1'),
  (gen_random_uuid(), 'Anthropic', 'claude-3-5-sonnet', 200000, 4096, 1.0, 'https://api.anthropic.com'),
  (gen_random_uuid(), 'Azure', 'gpt-4o-azure', 128000, 4096, 1.0, 'https://azure.openai.azure.com/v1'),
  (gen_random_uuid(), 'Mistral', 'mistral-medium', 32000, 2048, 1.0, 'https://api.mistral.ai/v1');

-- ============================================================
-- LLM PROMPT TEMPLATES
-- Templates to quickly test the LLM endpoints.
-- ============================================================

INSERT INTO public.llm_prompt_template (id, name, description, content, category, version)
VALUES
  (
    gen_random_uuid(),
    'basic_chat',
    'Simple chat prompt for general questions',
    'You are a helpful assistant. Respond concisely and clearly to the user input.',
    'general',
    '1.0'
  ),
  (
    gen_random_uuid(),
    'langchain_explainer',
    'Prompt to explain what LangChain is',
    'Explain in simple terms what LangChain is and give one practical example of use.',
    'education',
    '1.0'
  ),
  (
    gen_random_uuid(),
    'code_helper',
    'Prompt to help with code explanations and improvements',
    'You are an expert software engineer. Review and explain the following code clearly.',
    'developer_tools',
    '1.0'
  );

-- ============================================================
-- WORKFLOW CATALOG (n8n references)
-- ============================================================

INSERT INTO public.wf_workflow (id, name, description, n8n_id, category, status_id)
SELECT
  gen_random_uuid(),
  'LangChain QA Demo',
  'Automation to test LangChain RAG responses using AI Demo Hub API.',
  'wf_001_langchain_qa',
  'demo',
  cs.id
FROM public.core_status cs WHERE cs.code = 'ACTIVE'
LIMIT 1;

INSERT INTO public.wf_workflow (id, name, description, n8n_id, category, status_id)
SELECT
  gen_random_uuid(),
  'n8n → OpenAI Integration',
  'Workflow that connects n8n nodes to OpenAI API with basic authentication.',
  'wf_002_openai_connection',
  'integration',
  cs.id
FROM public.core_status cs WHERE cs.code = 'ACTIVE'
LIMIT 1;

-- ============================================================
-- METRIC SNAPSHOT (bootstrap)
-- ============================================================

INSERT INTO public.mon_metric_snapshot (id, date_key, total_sessions, total_requests, total_tokens, total_cost_usd)
VALUES
  (gen_random_uuid(), CURRENT_DATE, 0, 0, 0, 0.0);

-- ============================================================
-- Commit
-- ============================================================

END;

-- ==================================================================
-- Notes:
-- - This script initializes the environment with minimal data for local dev.
-- - You can safely re-run it without conflicts (thanks to unique keys).
-- - For production seeds, replicate this as a liquibase or flyway migration.
-- ==================================================================