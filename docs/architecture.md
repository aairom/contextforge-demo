# ContextForge MCP Gateway - Architecture Documentation

## Overview

This document describes the architecture of the ContextForge MCP Gateway demo application and how the components interact.

## System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Client Application                       │
│                      (Python/HTTP)                           │
└────────────────────────┬────────────────────────────────────┘
                         │
                         │ HTTP REST API / SSE
                         │ Bearer Token Authentication
                         │
┌────────────────────────▼────────────────────────────────────┐
│              ContextForge MCP Gateway                        │
│                                                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │   Registry   │  │  REST API    │  │   Admin UI   │     │
│  │   Service    │  │   Server     │  │   (Web)      │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │         Virtual Server Manager                        │  │
│  │  - Server Registration                                │  │
│  │  - Protocol Translation (MCP ↔ REST/SSE)            │  │
│  │  - Tool Catalog Management                           │  │
│  └──────────────────────────────────────────────────────┘  │
└────────────────────────┬────────────────────────────────────┘
                         │
                         │ MCP Protocol (stdio/SSE)
                         │
┌────────────────────────▼────────────────────────────────────┐
│                    MCP Time Server                           │
│                                                              │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │ Tool Handler │  │ Tool Handler │  │ Tool Handler │     │
│  │ get_time     │  │ convert_tz   │  │ calc_diff    │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │         MCP Server Framework                          │  │
│  │  - Tool Registration                                  │  │
│  │  - Request/Response Handling                         │  │
│  │  - stdio Transport                                    │  │
│  └──────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

## Component Details

### 1. MCP Time Server

**Purpose**: Provides time-related tools via the MCP protocol

**Technology**: Python with MCP SDK

**Key Features**:
- Implements MCP server protocol
- Exposes 5 tools:
  - `get_current_time`: Get current time in various formats
  - `convert_timezone`: Convert time between timezones
  - `calculate_time_diff`: Calculate time differences
  - `list_timezones`: List available timezones
  - `add_time`: Add duration to a time
- Uses stdio transport for communication
- Stateless design for scalability

**Files**:
- `mcp-server/server.py`: Main server implementation
- `mcp-server/requirements.txt`: Dependencies

### 2. ContextForge MCP Gateway

**Purpose**: Central management point for MCP servers, providing REST API access

**Technology**: Python-based gateway with FastAPI

**Key Features**:
- **Server Registry**: Dynamic registration of MCP servers
- **Protocol Translation**: Converts between MCP and REST/SSE
- **Virtual Servers**: Creates virtual MCP servers with enhanced capabilities
- **Authentication**: Bearer token-based authentication
- **Admin UI**: Web interface for management
- **Federation**: Support for multi-gateway deployments
- **Caching**: Redis-backed caching for performance

**API Endpoints**:
- `GET /version`: Gateway version information
- `GET /gateways`: List registered gateways
- `GET /servers`: List registered MCP servers
- `POST /servers`: Register a new MCP server
- `GET /tools`: List all available tools
- `POST /tools/call`: Execute a tool

**Configuration**:
- Environment variables in `.env` file
- Supports UI enable/disable
- Configurable authentication
- Port and host configuration

### 3. Client Application

**Purpose**: Demonstrates how to interact with the gateway

**Technology**: Python with requests library

**Key Features**:
- REST API client for gateway
- Bearer token authentication
- Tool discovery and execution
- Interactive and demo modes
- Error handling and logging

**Modes**:
- **Demo Mode**: Runs through all features automatically
- **Interactive Mode**: Command-line interface for manual testing

**Files**:
- `client/client.py`: Main client implementation
- `client/requirements.txt`: Dependencies

## Data Flow

### Tool Execution Flow

```
1. Client Request
   ↓
   POST /tools/call
   {
     "tool": "get_current_time",
     "arguments": {"format": "iso"}
   }

2. Gateway Processing
   ↓
   - Authenticate request (Bearer token)
   - Lookup tool in registry
   - Identify target MCP server
   - Translate REST → MCP protocol

3. MCP Server Execution
   ↓
   - Receive MCP request via stdio
   - Execute tool handler
   - Return MCP response

4. Gateway Response
   ↓
   - Translate MCP → REST response
   - Add metadata
   - Return to client

5. Client Processing
   ↓
   {
     "result": {
       "time": "2024-01-15T10:30:00Z",
       "timezone": "UTC",
       "format": "iso"
     }
   }
```

### Server Registration Flow

```
1. Client registers server
   ↓
   POST /servers
   {
     "server": {
       "name": "time_server",
       "description": "Time tools",
       "transport_type": "stdio",
       "command": "python3",
       "args": ["server.py"]
     }
   }

2. Gateway creates virtual server
   ↓
   - Validate configuration
   - Start MCP server process
   - Establish stdio communication
   - Query available tools
   - Register in catalog

3. Server becomes available
   ↓
   - Tools appear in /tools endpoint
   - Ready to handle requests
   - Health monitoring active
```

## Security

### Authentication

- **Bearer Token**: JWT-based authentication
- **Token Generation**: Using `mcpgateway.util.token`
- **Token Validation**: On every API request
- **Expiration**: Configurable token lifetime

### Authorization

- **Admin API**: Restricted to authenticated users
- **Tool Execution**: Requires valid token
- **Server Registration**: Admin-only operation

### Best Practices

1. Use strong JWT secrets in production
2. Rotate tokens regularly
3. Use HTTPS in production
4. Implement rate limiting
5. Monitor for suspicious activity

## Scalability

### Horizontal Scaling

- **Gateway**: Multiple instances behind load balancer
- **Redis**: Shared cache for session state
- **MCP Servers**: Can run on separate hosts
- **Federation**: Multiple gateways can federate

### Performance Optimization

- **Caching**: Tool catalog and server metadata
- **Connection Pooling**: Reuse MCP connections
- **Async Processing**: Non-blocking I/O
- **Load Balancing**: Distribute requests

## Deployment Options

> 📖 **For detailed deployment instructions, see [DEPLOYMENT.md](DEPLOYMENT.md)**

### 1. Local Development (Current Setup)

**Best for**: Development, testing, and learning

```
Single machine:
- Gateway on port 4444
- MCP Server on port 8003
- All components in virtual environments
- Quick setup with setup.sh script
```

**Pros**:
- Fast iteration cycle
- Easy debugging
- No container overhead
- Simple configuration

**Cons**:
- Not production-ready
- Manual dependency management
- Single point of failure

### 2. Docker Deployment

**Best for**: Consistent environments, CI/CD, simple production setups

```
Docker Compose architecture:
┌─────────────────────────────────────┐
│         Docker Host                  │
│                                      │
│  ┌──────────────┐  ┌─────────────┐ │
│  │   Gateway    │  │ MCP Server  │ │
│  │  Container   │  │  Container  │ │
│  │  Port: 4444  │  │ Port: 8003  │ │
│  └──────────────┘  └─────────────┘ │
│                                      │
│  ┌──────────────────────────────┐  │
│  │    Client Container          │  │
│  │    (Demo Mode)               │  │
│  └──────────────────────────────┘  │
└─────────────────────────────────────┘
```

**Features**:
- Isolated containers for each component
- Health checks and auto-restart
- Volume mounts for persistence
- Network isolation
- Easy scaling with docker-compose scale

**Files**:
- `Dockerfile.gateway`: Gateway container image
- `Dockerfile.server`: MCP server container image
- `Dockerfile.client`: Client demo container image
- `docker-compose.yml`: Multi-container orchestration

**Quick Start**:
```bash
docker-compose up -d
docker-compose logs -f
```

### 3. Kubernetes Deployment

**Best for**: Production, high availability, auto-scaling

```
Kubernetes architecture:
┌─────────────────────────────────────────────────────┐
│              Kubernetes Cluster                      │
│                                                      │
│  ┌────────────────────────────────────────────┐    │
│  │         Ingress Controller                  │    │
│  │         (External Access)                   │    │
│  └──────────────────┬──────────────────────────┘    │
│                     │                               │
│  ┌──────────────────▼──────────────────────────┐    │
│  │      Gateway Service (LoadBalancer)         │    │
│  │      Port: 4444                             │    │
│  └──────────────────┬──────────────────────────┘    │
│                     │                               │
│  ┌──────────────────▼──────────────────────────┐    │
│  │   Gateway Deployment (3 replicas)           │    │
│  │   ┌─────┐  ┌─────┐  ┌─────┐                │    │
│  │   │ Pod │  │ Pod │  │ Pod │                │    │
│  │   └─────┘  └─────┘  └─────┘                │    │
│  └─────────────────────────────────────────────┘    │
│                                                      │
│  ┌─────────────────────────────────────────────┐    │
│  │   MCP Server Service (ClusterIP)            │    │
│  │   Port: 8003                                │    │
│  └──────────────────┬──────────────────────────┘    │
│                     │                               │
│  ┌──────────────────▼──────────────────────────┐    │
│  │   MCP Server Deployment (2 replicas)        │    │
│  │   ┌─────┐  ┌─────┐                          │    │
│  │   │ Pod │  │ Pod │                          │    │
│  │   └─────┘  └─────┘                          │    │
│  └─────────────────────────────────────────────┘    │
│                                                      │
│  ┌─────────────────────────────────────────────┐    │
│  │   ConfigMaps & Secrets                      │    │
│  │   - Configuration                           │    │
│  │   - JWT Keys                                │    │
│  │   - Passwords                               │    │
│  └─────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────┘
```

**Features**:
- High availability (multiple replicas)
- Auto-scaling (HPA based on CPU/memory)
- Rolling updates with zero downtime
- Health checks and self-healing
- Resource limits and requests
- Secrets management
- Service discovery
- Load balancing

**Resources**:
- `k8s/namespace.yaml`: Dedicated namespace
- `k8s/configmap.yaml`: Configuration data
- `k8s/secret.yaml`: Sensitive data (passwords, keys)
- `k8s/mcp-server-deployment.yaml`: MCP server pods
- `k8s/gateway-deployment.yaml`: Gateway pods
- `k8s/ingress.yaml`: External access configuration
- `k8s/hpa.yaml`: Horizontal Pod Autoscaler

**Quick Start**:
```bash
kubectl apply -f k8s/
kubectl get pods -n contextforge
kubectl logs -f deployment/gateway -n contextforge
```

### 4. Production Deployment

**Best for**: Enterprise production environments

```
Cloud infrastructure:
- Load balancer (AWS ALB, GCP LB, Azure LB)
- Gateway instances (auto-scaling group)
- MCP Servers (containerized, auto-scaled)
- Redis cluster (managed service: AWS ElastiCache, GCP Memorystore)
- Monitoring (Prometheus, Grafana, CloudWatch)
- Logging (ELK stack, CloudWatch Logs)
- Secrets management (AWS Secrets Manager, HashiCorp Vault)
```

**Additional Considerations**:
- TLS/SSL certificates (Let's Encrypt, ACM)
- CDN for static assets
- Database for persistent state
- Backup and disaster recovery
- Multi-region deployment
- DDoS protection
- Rate limiting and throttling

### Deployment Comparison

| Feature | Local | Docker | Kubernetes | Production |
|---------|-------|--------|------------|------------|
| Setup Time | 5 min | 10 min | 30 min | Hours |
| Complexity | Low | Medium | High | Very High |
| Scalability | None | Limited | High | Very High |
| HA | No | No | Yes | Yes |
| Cost | Free | Low | Medium | High |
| Best For | Dev | Testing | Staging/Prod | Enterprise |

### Migration Path

1. **Start Local**: Develop and test locally
2. **Move to Docker**: Containerize for consistency
3. **Deploy to K8s**: Scale for production traffic
4. **Optimize**: Add monitoring, logging, security

For detailed step-by-step instructions for each deployment option, see [DEPLOYMENT.md](DEPLOYMENT.md).

## Monitoring and Observability

### Logging

- **Gateway Logs**: `gateway.log`
- **MCP Server Logs**: `mcp-server.log`
- **Client Logs**: stdout/stderr

### Metrics

- Request count and latency
- Tool execution time
- Error rates
- Active connections

### Health Checks

- Gateway: `GET /version`
- MCP Server: Process monitoring
- Redis: Connection status

## Extension Points

### Adding New Tools

1. Implement tool handler in MCP server
2. Register tool in `list_tools()`
3. Implement `call_tool()` handler
4. Restart server
5. Tools automatically available via gateway

### Adding New MCP Servers

1. Create new MCP server implementation
2. Register with gateway via API
3. Tools become available immediately
4. No gateway restart required

### Custom Authentication

1. Implement custom auth middleware
2. Configure in gateway settings
3. Update client to use new auth method

## Troubleshooting

### Common Issues

1. **Port conflicts**: Check if ports 4444, 8003 are available
2. **Token errors**: Regenerate token with correct secret
3. **Server not found**: Verify server registration
4. **Tool execution fails**: Check MCP server logs

### Debug Mode

Enable debug logging:
```bash
export LOG_LEVEL=DEBUG
mcpgateway --host 0.0.0.0 --port 4444
```

## References

- [ContextForge GitHub](https://github.com/IBM/mcp-context-forge)
- [MCP Protocol Specification](https://modelcontextprotocol.io)
- [FastAPI Documentation](https://fastapi.tiangolo.com)
- [Redis Documentation](https://redis.io/documentation)