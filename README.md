# ContextForge MCP Gateway - End-to-End Demo Application

This is a complete end-to-end demonstration of the IBM ContextForge MCP Gateway (`mcp-contextforge-gateway`), showing how to:
1. Create a simple MCP server
2. Configure and run the ContextForge Gateway
3. Connect a client application to use MCP tools through the gateway

## Quick Links

### Getting Started
- 🚀 **[Quick Start](QUICKSTART.md)** - Get running in 5 minutes
- 📖 **[Getting Started](GETTING_STARTED.md)** - Step-by-step guide
- 💡 **[Examples](EXAMPLES.md)** - Usage examples and code samples

### Architecture & Deployment
- 📊 **[Architecture Diagrams](docs/ARCHITECTURE_DIAGRAMS.md)** - Visual Mermaid diagrams
- 🐳 **[Docker Deployment](docs/DEPLOYMENT.md#docker-deployment)** - Run with Docker
- 🐙 **[Docker Compose](docs/DEPLOYMENT.md#docker-compose-deployment)** - Multi-container setup
- ☸️ **[Kubernetes](docs/DEPLOYMENT.md#kubernetes-deployment)** - Production-ready K8s deployment

### Contributing & Publishing
- 🤝 **[Contributing Guide](CONTRIBUTING.md)** - How to contribute
- 📤 **[GitHub Setup](GITHUB_SETUP.md)** - Publish to GitHub

## Project Structure

```
contextforge-demo/
├── README.md                 # This file
├── requirements.txt          # Python dependencies
├── setup.sh                  # Setup script
├── run.sh                    # Run script
├── .env.example             # Environment variables template
├── mcp-server/              # Simple MCP time server
│   ├── server.py
│   └── requirements.txt
├── client/                  # Python client application
│   ├── client.py
│   └── requirements.txt
└── docs/                    # Additional documentation
    └── architecture.md
```

## What This Demo Does

This application demonstrates a complete MCP workflow:

1. **MCP Server**: A simple time server that provides tools to get current time, convert timezones, and calculate time differences
2. **ContextForge Gateway**: Acts as a proxy/registry that exposes the MCP server via REST API and SSE
3. **Client Application**: A Python application that connects to the gateway and uses the time tools

## Prerequisites

- **Python 3.11, 3.12, or 3.13** (required for mcp-contextforge-gateway)
  - ⚠️ **Python 3.14+ is not yet supported** - but setup script can auto-install Python 3.13!
  - Python 3.10 and below are not supported
- pip (Python package manager)
- Virtual environment support (venv)
- Homebrew (macOS/Linux) - for automatic Python 3.13 installation

**Check your Python version:**
```bash
python3 --version
```

**If you have Python 3.14+:**
The setup script will automatically offer to install Python 3.13 via Homebrew and configure everything for you. Just run `./setup.sh` and follow the prompts!

Alternatively, see [PYTHON_VERSION.md](PYTHON_VERSION.md) for manual installation options using pyenv, conda, or Docker.

## Quick Start

### 1. Setup

```bash
# Clone or navigate to this directory
cd contextforge-demo

# Run the setup script
chmod +x setup.sh
./setup.sh
```

This will:
- Create Python virtual environments
- Install all dependencies
- Create a `.env` file from the template

### 2. Configure Environment

Edit the `.env` file to customize settings:

```bash
# Gateway Configuration
MCPGATEWAY_UI_ENABLED=true
MCPGATEWAY_ADMIN_API_ENABLED=true
PLATFORM_ADMIN_EMAIL=admin@example.com
PLATFORM_ADMIN_PASSWORD=changeme
PLATFORM_ADMIN_FULL_NAME="Platform Administrator"

# Server Configuration
BASIC_AUTH_PASSWORD=pass
JWT_SECRET_KEY=my-test-key
```

### 3. Run the Application

```bash
# Run everything (gateway + server + client demo)
chmod +x run.sh
./run.sh

# To stop all components
chmod +x stop.sh
./stop.sh
```

Or run components individually:

```bash
# Terminal 1: Start the MCP Server
cd mcp-server
source venv/bin/activate
python server.py

# Terminal 2: Start the Gateway
source venv/bin/activate
export BASIC_AUTH_PASSWORD=pass
export JWT_SECRET_KEY=my-test-key
export MCPGATEWAY_UI_ENABLED=true
export MCPGATEWAY_ADMIN_API_ENABLED=true
export PLATFORM_ADMIN_EMAIL=admin@example.com
export PLATFORM_ADMIN_PASSWORD=changeme
export PLATFORM_ADMIN_FULL_NAME="Platform Administrator"
mcpgateway --host 0.0.0.0 --port 4444

# Terminal 3: Run the Client
cd client
source venv/bin/activate
python client.py
## Stopping the Demo

To stop all running components:

```bash
./stop.sh
```

This will:
- Stop the ContextForge Gateway
- Stop the MCP Server
- Free ports 4444 and 8003
- Clean up any background processes

```

## Architecture Overview

```
┌─────────────────┐
│  Client App     │
│  (Python)       │
└────────┬────────┘
         │ HTTP/SSE
         ▼
┌─────────────────┐
│  ContextForge   │
│  MCP Gateway    │
│  (Port 4444)    │
└────────┬────────┘
         │ MCP Protocol
         ▼
┌─────────────────┐
│  MCP Server     │
│  (Time Server)  │
│  (Port 8003)    │
└─────────────────┘
```

## Features Demonstrated

### MCP Server Features
- **get_current_time**: Get current time in various formats
- **convert_timezone**: Convert time between timezones
- **calculate_time_diff**: Calculate difference between two times

### Gateway Features
- **Virtual Server Registration**: Register MCP servers dynamically
- **REST API**: Access MCP tools via HTTP
- **SSE Streaming**: Real-time updates via Server-Sent Events
- **Admin UI**: Web interface for managing servers (http://localhost:4444)
- **Authentication**: Bearer token authentication

### Client Features
- **Tool Discovery**: List available tools from the server
- **Tool Execution**: Call MCP tools through the gateway
- **Error Handling**: Proper error handling and logging
- **Interactive Mode**: Command-line interface for testing

## API Endpoints

Once running, the gateway exposes:

- **Admin UI**: http://localhost:4444
- **Gateway Info**: http://localhost:4444/gateways
- **Server List**: http://localhost:4444/servers
- **Tool Catalog**: http://localhost:4444/tools
- **MCP Inspector**: Use `npx @modelcontextprotocol/inspector` to inspect

## Testing the Application

### 1. Check Gateway Status

```bash
# Get bearer token
export MCPGATEWAY_BEARER_TOKEN=$(python3 -m mcpgateway.utils.create_jwt_token \
  --username admin@example.com --exp 10000 --secret my-test-key)

# Verify gateway is running
curl -s -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  http://localhost:4444/version | jq
```

### 2. Register the MCP Server

```bash
# Register the time server
curl -s -X POST -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"server":{"name":"time_server","description":"Time and timezone tools"}}' \
  http://localhost:4444/servers | jq
```

### 3. List Available Tools

```bash
# Get tool catalog
curl -s -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  http://localhost:4444/tools | jq
```

### 4. Call a Tool

```bash
# Get current time
curl -s -X POST -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"tool":"get_current_time","arguments":{"format":"iso"}}' \
  http://localhost:4444/tools/call | jq
```

## Troubleshooting

### Gateway won't start
- Check if port 4444 is already in use: `lsof -i :4444`
- Verify environment variables are set correctly
- Check logs for error messages

### MCP Server won't start
- Check if port 8003 is already in use: `lsof -i :8003`
- Verify Python dependencies are installed
- Check server logs

### Client can't connect
- Verify gateway is running: `curl http://localhost:4444/version`
- Check bearer token is valid
- Verify server is registered with the gateway

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request. For major changes, please open an issue first to discuss what you would like to change.

## Publishing to GitHub

To publish this project to GitHub, use the provided script:

```bash
chmod +x init-github.sh
./init-github.sh
```

The script will:
1. Initialize git repository (if not already done)
2. Create a `.gitignore` file
3. Create a GitHub repository with the same name as the folder
4. Make the initial commit
5. Push the code to GitHub

**Prerequisites:**
- GitHub CLI (`gh`) must be installed: https://cli.github.com/
- You must be authenticated: `gh auth login`

## Learn More

- [ContextForge GitHub](https://github.com/IBM/mcp-context-forge)
- [MCP Protocol Specification](https://modelcontextprotocol.io)
- [Architecture Documentation](docs/architecture.md)
- [Docker Documentation](https://docs.docker.com/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)

## License

MIT License - see [LICENSE](LICENSE) file for details.

This demo application is provided as-is for educational purposes.