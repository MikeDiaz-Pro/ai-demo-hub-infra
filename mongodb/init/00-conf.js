// ============================================================================
// AI Demo Hub - MongoDB Initial Configuration
// File: 00-config.js
// Purpose: Define base configuration, indexes, and environment defaults
// Author: Miguel Díaz 
// ============================================================================

// Get target database (set in docker-compose via MONGO_DB or defaults)
const dbName = process.env.MONGO_DB || "ai_demo_mongo";
const db = db.getSiblingDB(dbName);

// ---------------------------------------------------------------------------
// Environment encoding and profiling setup
// ---------------------------------------------------------------------------

// MongoDB always uses UTF-8 internally, so no need to alter encoding.
// We set profiling and diagnostics for development only (not production).
db.setProfilingLevel(1, { slowms: 200 }); // Logs slow queries >200ms
print(`✅ Profiling enabled for slow queries >200ms on database: ${dbName}`);

// ---------------------------------------------------------------------------
// Default users and roles (if not yet defined)
// ---------------------------------------------------------------------------

const adminUser = {
  user: "ai_demo_app",
  pwd: "ai_650mt-10sic?=",
  roles: [{ role: "readWrite", db: dbName }]
};

// Check if user exists, otherwise create it
const existingUser = db.getUser(adminUser.user);
if (!existingUser) {
  db.createUser(adminUser);
  print(`✅ Created application user '${adminUser.user}' in ${dbName}`);
} else {
  print(`ℹ️  Application user '${adminUser.user}' already exists`);
}

// ---------------------------------------------------------------------------
// Collections bootstrap (creation + default indexes)
// ---------------------------------------------------------------------------

// Explicitly create core collections so they exist on startup
const collections = [
  "chat_threads",
  "embeddings",
  "automation_logs",
  "vector_stores",
  "ai_events"
];

collections.forEach((name) => {
  if (!db.getCollectionNames().includes(name)) {
    db.createCollection(name);
    print(`✅ Created collection: ${name}`);
  } else {
    print(`ℹ️  Collection already exists: ${name}`);
  }
});

// ---------------------------------------------------------------------------
// Recommended Indexes
// ---------------------------------------------------------------------------

// chat_threads: store full conversation threads by session
db.chat_threads.createIndex({ session_id: 1 });
db.chat_threads.createIndex({ "messages.role": 1 });
db.chat_threads.createIndex({ "metadata.timestamp": -1 });
print("✅ Indexes created on chat_threads");

// embeddings: store vector data for semantic search
db.embeddings.createIndex({ source_id: 1 }, { unique: false });
db.embeddings.createIndex({ "metadata.category": 1 });
db.embeddings.createIndex({ vector: "cosine" }); // placeholder, replace with Atlas Vector if available
print("✅ Indexes created on embeddings");

// automation_logs: used by n8n and AI orchestration
db.automation_logs.createIndex({ workflow_id: 1 });
db.automation_logs.createIndex({ status: 1 });
db.automation_logs.createIndex({ created_at: -1 });
print("✅ Indexes created on automation_logs");

// vector_stores: optional manual embedding datasets
db.vector_stores.createIndex({ dataset_id: 1 });
db.vector_stores.createIndex({ name: 1 });
print("✅ Indexes created on vector_stores");

// ai_events: analytics of requests, token usage, latency
db.ai_events.createIndex({ event_type: 1 });
db.ai_events.createIndex({ created_at: -1 });
print("✅ Indexes created on ai_events");

// ---------------------------------------------------------------------------
// Default metadata fields to ensure consistency
// ---------------------------------------------------------------------------

const metadataTemplate = {
  created_at: new Date(),
  updated_at: new Date(),
  is_deleted: false
};

db.system.js.save({
  _id: "initMetadata",
  value: function () {
    return Object.assign({}, metadataTemplate);
  }
});
print("✅ Stored metadata helper function 'initMetadata'");

// ---------------------------------------------------------------------------
// ✅ Summary
// ---------------------------------------------------------------------------
print("🚀 MongoDB environment initialized successfully!");
print(`📚 Database: ${dbName}`);
print(`📦 Collections initialized: ${collections.length}`);