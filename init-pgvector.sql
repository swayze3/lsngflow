-- Enable pgvector extension
CREATE EXTENSION IF NOT EXISTS vector;

-- Grant usage to langflow user
GRANT ALL ON SCHEMA public TO langflow;

-- Create MLflow database
CREATE DATABASE mlflow;
GRANT ALL PRIVILEGES ON DATABASE mlflow TO langflow;

-- Connect to mlflow database and enable extensions
\c mlflow;
CREATE EXTENSION IF NOT EXISTS vector;
GRANT ALL ON SCHEMA public TO langflow;

-- Switch back to langflow database
\c langflow;

-- Example: Create a sample embeddings table (optional)
-- CREATE TABLE IF NOT EXISTS embeddings (
--   id SERIAL PRIMARY KEY,
--   content TEXT,
--   embedding vector(1536),
--   metadata JSONB,
--   created_at TIMESTAMP DEFAULT NOW()
-- );

-- CREATE INDEX IF NOT EXISTS embeddings_embedding_idx ON embeddings 
-- USING ivfflat (embedding vector_cosine_ops) WITH (lists = 100); 