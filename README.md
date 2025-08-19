# Langflow + ChromaDB Docker Setup

This Docker Compose configuration sets up Langflow with ChromaDB on a custom network.

## Services

### Core Services
- **Langflow**: AI flow builder interface (port 7860)
- **PostgreSQL + pgvector**: Database backend with vector similarity search (port 5432)
- **ChromaDB**: Vector database for embeddings (port 8000)

### Infrastructure Services
- **Redis**: Caching and session storage (port 6379)
- **MinIO**: S3-compatible object storage (port 9000/9001)
- **Nginx**: Reverse proxy and load balancer (port 80/443)

### Development & Analytics
- **Jupyter Lab**: Data science notebooks (port 8888)
- **MLflow**: ML experiment tracking (port 5555)
- **Adminer**: Database administration UI (port 8080)

### Monitoring & Logging
- **Prometheus**: Metrics collection (port 9090)
- **Grafana**: Monitoring dashboards (port 3000)
- **Elasticsearch**: Search and analytics engine (port 9200)
- **Kibana**: Data visualization and exploration (port 5601)

## Quick Start

```bash
# Start the services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop the services
docker-compose down
```

## Access

### Core Services
- **Langflow UI**: http://localhost:7860 (auto-login enabled, superuser: admin/admin)
- **PostgreSQL**: localhost:5432 (db: langflow, user: langflow, pass: langflow123)
- **ChromaDB API**: http://localhost:8000

### Infrastructure
- **Redis**: localhost:6379
- **MinIO Console**: http://localhost:9001 (user: langflow, pass: langflow123)
- **MinIO API**: http://localhost:9000
- **Nginx**: http://localhost:80

### Development & Analytics
- **Jupyter Lab**: http://localhost:8888 (token: langflow123)
- **MLflow**: http://localhost:5555
- **Adminer (DB Admin)**: http://localhost:8080

### Monitoring & Logging (Profile: monitoring)
- **Prometheus**: http://localhost:9090
- **Grafana**: http://localhost:3000 (user: admin, pass: langflow123)
- **Elasticsearch**: http://localhost:9200
- **Kibana**: http://localhost:5601 (no authentication)

### Via Nginx Proxy
- **Langflow**: http://localhost/ (main app)
- **Grafana**: http://localhost/grafana/
- **Jupyter**: http://localhost/jupyter/
- **Kibana**: http://localhost/kibana/

## Database Configuration

### PostgreSQL + pgvector Settings
- **Database Name**: `langflow`
- **Username**: `langflow`
- **Password**: `langflow123`
- **Host**: `postgres` (internal network) / `localhost` (external access)
- **Port**: `5432`
- **Connection String**: `postgresql://langflow:langflow123@postgres:5432/langflow`
- **Extensions**: pgvector enabled for vector similarity search
- **Vector Operations**: Supports cosine similarity, L2 distance, inner product

### Storage Configuration

- Langflow data persists in `langflow_data` volume
- PostgreSQL data persists in `postgres_data` volume
- ChromaDB data persists in `chromadb_data` volume
- Redis data persists in `redis_data` volume
- MinIO data persists in `minio_data` volume
- All services communicate via `langflow-network`
- Local `./flows` directory is mounted for flow storage

## Additional Tools & Use Cases

### Infrastructure Tools

#### Redis
- **Purpose**: Caching, session storage, task queues
- **Use in Langflow**: Store session data, cache API responses, queue background tasks

#### MinIO (S3-Compatible Storage)
- **Purpose**: Object storage for files, models, artifacts
- **Use in Langflow**: Store uploaded files, model artifacts, flow exports
- **Console**: Web UI for managing buckets and objects

#### Nginx
- **Purpose**: Reverse proxy, load balancer, SSL termination
- **Use**: Single entry point for all services, SSL/TLS handling
- **Config**: Routes traffic to appropriate backend services

### Development Tools

#### Jupyter Lab
- **Purpose**: Interactive data science and development environment
- **Use**: Prototyping, data analysis, notebook-based development
- **Features**: Python, R, Julia kernels, extensions ecosystem

#### MLflow
- **Purpose**: ML experiment tracking and model management
- **Use**: Track experiments, log metrics, manage model versions
- **Storage**: Uses PostgreSQL + MinIO for metadata and artifacts

#### Adminer
- **Purpose**: Database administration web interface
- **Use**: Inspect PostgreSQL tables, run queries, manage data
- **Login**: Server: `postgres`, Username: `langflow`, Password: `langflow123`

### Monitoring & Analytics

#### Prometheus
- **Purpose**: Metrics collection and time-series database
- **Use**: Monitor service health, performance metrics, alerting
- **Targets**: All services configured for scraping

#### Grafana
- **Purpose**: Monitoring dashboards and visualization
- **Use**: Create dashboards, alerts, data exploration
- **Data Sources**: Prometheus, PostgreSQL, Elasticsearch

#### Elasticsearch
- **Purpose**: Search and analytics engine
- **Use**: Log aggregation, full-text search, analytics
- **Integration**: Can store Langflow logs, search flows

#### Kibana
- **Purpose**: Data visualization and exploration for Elasticsearch
- **Use**: Log analysis, search visualization, dashboards
- **Features**: Discover, visualize, dashboard creation

## Service Management

### Starting Services
```bash
# Start core services only (recommended)
docker-compose up -d

# Start with monitoring stack (high CPU usage)
docker-compose --profile monitoring up -d

# Start specific services only
docker-compose up -d langflow postgres chromadb redis

# Start with logs
docker-compose up
```

### Scaling & Resource Management
```bash
# Check resource usage
docker stats

# Scale specific services
docker-compose up -d --scale langflow=2

# Stop monitoring services to save CPU/memory
docker-compose stop elasticsearch kibana grafana prometheus

# Start only core services (saves ~200% CPU)
docker-compose up -d langflow postgres chromadb redis minio adminer

# For Apple Silicon/ARM Macs, if Elasticsearch fails:
docker-compose up -d --scale elasticsearch=0 --scale kibana=0
```

### Maintenance
```bash
# View logs
docker-compose logs -f [service_name]

# Restart a service
docker-compose restart [service_name]

# Update images
docker-compose pull && docker-compose up -d

# Clean up
docker-compose down --volumes --rmi all
```

## Connecting Langflow to Services

### ChromaDB
When configuring vector stores in Langflow, use:
- **Host**: `chromadb`
- **Port**: `8000`

### PostgreSQL
For database connections in Langflow:
- **Host**: `postgres`
- **Port**: `5432`
- **Database**: `langflow`

### MinIO (S3)
For file storage in Langflow:
- **Endpoint**: `http://minio:9000`
- **Access Key**: `langflow`
- **Secret Key**: `langflow123`

### Redis
For caching in Langflow:
- **Host**: `redis`
- **Port**: `6379`

## Troubleshooting

### Elasticsearch Issues on Apple Silicon
If Elasticsearch fails with Java runtime errors on M1/M2 Macs:

**Option 1: Disable Elasticsearch/Kibana**
```bash
docker-compose up -d --scale elasticsearch=0 --scale kibana=0
```

**Option 2: Use Alternative Logging**
Replace Elasticsearch with a lighter alternative in your compose file:
```yaml
  opensearch:
    image: opensearchproject/opensearch:2
    platform: linux/arm64
    environment:
      - discovery.type=single-node
      - plugins.security.disabled=true
```

### Memory Issues
If services crash due to memory:
```bash
# Increase Docker memory limit to 8GB+ in Docker Desktop
# Or reduce service memory limits in docker-compose.yml
```

### Authentication Issues
Langflow is configured with auto-login enabled:
```bash
# Default superuser credentials:
# Username: admin
# Password: admin

# To re-enable authentication, change in docker-compose.yml:
# LANGFLOW_AUTO_LOGIN=false
```

### Port Conflicts
If ports are already in use:
```bash
# Check what's using a port
lsof -i :7860

# Common macOS conflicts:
# Port 5000 - AirPlay Receiver (MLflow moved to 5555)
# Port 80 - System services

# Disable macOS AirPlay Receiver if needed:
# System Preferences > Sharing > AirPlay Receiver (uncheck)

# Or modify ports in docker-compose.yml
```