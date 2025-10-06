// ============================================================================
// 🧩 AI Demo Hub - MongoDB Data Structures
// File: 10-structure.js
// Description:
//   Defines JSON schema validation for key collections used in AI Demo Hub.
//   Ensures data consistency between sessions, embeddings, automation logs, etc.
// Author: Miguel Díaz 
// ============================================================================

const dbName = process.env.MONGO_DB || "ai_demo_mongo";
const db = db.getSiblingDB(dbName);

print(`🏗️ Initializing data structures for ${dbName}...`);

// ---------------------------------------------------------------------------
// 1️⃣ Collection: chat_threads
// Description: Stores full chat conversation per session (linked to PostgreSQL llm_session.id).
// ---------------------------------------------------------------------------

db.runCommand({
  collMod: "chat_threads",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["session_id", "messages", "created_at"],
      properties: {
        session_id: { bsonType: "string", description: "UUID from PostgreSQL llm_session" },
        model: { bsonType: "string", description: "Model name used (e.g., gpt-4-turbo)" },
        messages: {
          bsonType: "array",
          items: {
            bsonType: "object",
            required: ["role", "content", "timestamp"],
            properties: {
              role: { enum: ["user", "assistant", "system"], description: "Message role" },
              content: { bsonType: "string", description: "Text content" },
              timestamp: { bsonType: "date", description: "Message creation time" },
              token_usage: { bsonType: "object", properties: { input: { bsonType: "int" }, output: { bsonType: "int" } } }
            }
          }
        },
        metadata: {
          bsonType: "object",
          properties: {
            total_tokens: { bsonType: "int" },
            cost_usd: { bsonType: "double" },
            runtime_ms: { bsonType: "int" }
          }
        },
        created_at: { bsonType: "date" },
        updated_at: { bsonType: ["date", "null"] },
        is_deleted: { bsonType: "bool" }
      }
    }
  },
  validationAction: "warn" // warn in dev, can be 'error' in production
});

print("✅ Schema applied: chat_threads");

// ---------------------------------------------------------------------------
// 2️⃣ Collection: embeddings
// Description: Stores text chunks + embeddings for semantic search / RAG.
// ---------------------------------------------------------------------------

db.runCommand({
  collMod: "embeddings",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["source_id", "text_chunk", "vector", "created_at"],
      properties: {
        source_id: { bsonType: "string", description: "ID or reference of the document source" },
        text_chunk: { bsonType: "string", description: "Raw text chunk" },
        vector: { bsonType: "array", items: { bsonType: "double" }, description: "Vector embedding array" },
        metadata: {
          bsonType: "object",
          properties: {
            file_name: { bsonType: "string" },
            category: { bsonType: "string" },
            lang: { bsonType: "string" },
            source_type: { bsonType: "string" }
          }
        },
        created_at: { bsonType: "date" },
        updated_at: { bsonType: ["date", "null"] },
        is_deleted: { bsonType: "bool" }
      }
    }
  },
  validationAction: "warn"
});

print("✅ Schema applied: embeddings");

// ---------------------------------------------------------------------------
// 3️⃣ Collection: automation_logs
// Description: Stores JSON results of n8n executions linked to workflows.
// ---------------------------------------------------------------------------

db.runCommand({
  collMod: "automation_logs",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["workflow_id", "status", "created_at"],
      properties: {
        workflow_id: { bsonType: "string", description: "UUID from wf_workflow (Postgres)" },
        status: { enum: ["running", "completed", "failed"], description: "Execution status" },
        log: { bsonType: "object", description: "Raw n8n execution data" },
        duration_ms: { bsonType: "int" },
        created_at: { bsonType: "date" },
        updated_at: { bsonType: ["date", "null"] },
        is_deleted: { bsonType: "bool" }
      }
    }
  },
  validationAction: "warn"
});

print("✅ Schema applied: automation_logs");

// ---------------------------------------------------------------------------
// 4️⃣ Collection: ai_events
// Description: Logs key AI actions (requests, responses, metrics, etc.)
// ---------------------------------------------------------------------------

db.runCommand({
  collMod: "ai_events",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["event_type", "created_at"],
      properties: {
        event_type: { bsonType: "string", description: "Event type (e.g., llm_request, workflow_run)" },
        payload: { bsonType: "object", description: "Event body" },
        related_session: { bsonType: "string" },
        model: { bsonType: "string" },
        latency_ms: { bsonType: "int" },
        cost_usd: { bsonType: "double" },
        created_at: { bsonType: "date" },
        updated_at: { bsonType: ["date", "null"] },
        is_deleted: { bsonType: "bool" }
      }
    }
  },
  validationAction: "warn"
});

print("✅ Schema applied: ai_events");

// ---------------------------------------------------------------------------
// 5️⃣ Collection: vector_stores
// Description: Manages custom datasets for RAG pipelines.
// ---------------------------------------------------------------------------

db.runCommand({
  collMod: "vector_stores",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["dataset_id", "name", "created_at"],
      properties: {
        dataset_id: { bsonType: "string", description: "Unique dataset identifier" },
        name: { bsonType: "string", description: "Dataset display name" },
        description: { bsonType: "string" },
        embedding_count: { bsonType: "int" },
        source_count: { bsonType: "int" },
        created_at: { bsonType: "date" },
        updated_at: { bsonType: ["date", "null"] },
        is_deleted: { bsonType: "bool" }
      }
    }
  },
  validationAction: "warn"
});

print("✅ Schema applied: vector_stores");

// ---------------------------------------------------------------------------
// ✅ Summary
// ---------------------------------------------------------------------------

print("🚀 MongoDB collection structures created and validated.");
print("📚 Collections configured: chat_threads, embeddings, automation_logs, ai_events, vector_stores");