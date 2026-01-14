# Quick Start Guide

Get up and running with the ContextForge MCP Gateway demo in 5 minutes!

## Prerequisites

- Python installed (any version - setup handles compatibility automatically)
- Homebrew (for automatic Python 3.13 installation if needed)
- Terminal/Command line access

**Note:** If you have Python 3.14+, the setup script will automatically offer to install Python 3.13 via Homebrew!

## Installation

```bash
# 1. Navigate to the demo directory
cd contextforge-demo

# 2. Run the setup script
chmod +x setup.sh
./setup.sh
```

This will:
- Create virtual environments
- Install all dependencies
- Set up configuration files

## Running the Demo

```bash
# Run everything with one command
chmod +x run.sh
./run.sh

# To stop all components when done
chmod +x stop.sh
./stop.sh
```

This will:
1. Start the MCP Time Server
2. Start the ContextForge Gateway
3. Register the server with the gateway
4. Run the client demo

## What You'll See

The demo will show:

1. **Gateway Information** - Version and status
2. **Server Registration** - Registering the time server
3. **Tool Discovery** - Listing available tools
4. **Tool Execution** - Calling various time tools:
   - Get current time
   - Convert timezones
   - List timezones
   - Add time durations

## Example Output

```
==========================================================
  ContextForge MCP Gateway Client Demo
==========================================================

Gateway URL: http://localhost:4444
Token: eyJhbGciOiJIUzI1NiIs...

============================================================
  1. Gateway Version
============================================================

{
  "version": "1.0.0",
  "name": "mcp-context-forge-gateway"
}

============================================================
  5. List Available Tools
============================================================

Found 5 tool(s)

  - get_current_time: Get the current time in various formats and timezones
  - convert_timezone: Convert a time from one timezone to another
  - calculate_time_diff: Calculate the difference between two times
  - list_timezones: List all available timezone names
  - add_time: Add a duration to a given time

============================================================
  6. Call Tool: get_current_time
============================================================

Result:
{
  "time": "Monday, January 15, 2024 at 10:30:45 AM UTC",
  "timezone": "UTC",
  "format": "readable",
  "utc_offset": "+0000"
}
```

## Interactive Mode

To explore the tools interactively:

```bash
cd client
source venv/bin/activate
export GATEWAY_URL='http://localhost:4444'
export MCPGATEWAY_BEARER_TOKEN='<your-token>'
export CLIENT_MODE=interactive
python3 client.py
```

## Accessing the Admin UI

Open your browser to:
```
http://localhost:4444
```

You can:
- View registered servers
- Browse available tools
- Monitor gateway status
- Manage server configurations

## Testing Individual Components

### Test the Gateway

```bash
# Generate a token
export MCPGATEWAY_BEARER_TOKEN=$(python3 -m mcpgateway.utils.create_jwt_token \
  --username admin@example.com --exp 10000 --secret my-test-key)

# Check gateway version
curl -s -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  http://localhost:4444/version | jq
```

### Test Tool Execution

```bash
# Call get_current_time tool
curl -s -X POST \
  -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"tool":"get_current_time","arguments":{"format":"iso","timezone":"UTC"}}' \
  http://localhost:4444/tools/call | jq
```

## Stopping the Demo

Press `Ctrl+C` in the terminal where you ran `./run.sh`

This will stop all components:
- MCP Server
- Gateway
- Any running processes

## Next Steps

1. **Explore the Code**
   - `mcp-server/server.py` - MCP server implementation
   - `client/client.py` - Client application
   - `docs/architecture.md` - Detailed architecture

2. **Customize the Server**
   - Add new tools to the MCP server
   - Modify existing tool behavior
   - Create your own MCP server

3. **Build Your Application**
   - Use the client as a template
   - Integrate with your own systems
   - Deploy to production

## Troubleshooting

### Port Already in Use

```bash
# Check what's using port 4444
lsof -i :4444

# Kill the process
kill -9 <PID>
```

### Token Errors

```bash
# Regenerate the token
export MCPGATEWAY_BEARER_TOKEN=$(python3 -m mcpgateway.utils.create_jwt_token \
  --username admin@example.com --exp 10000 --secret my-test-key)
```

### Server Not Registered

```bash
# Manually register the server
curl -s -X POST \
  -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"server":{"name":"time_server","description":"Time tools"}}' \
  http://localhost:4444/servers
```

## Learn More

- [Full README](README.md)
- [Architecture Documentation](docs/architecture.md)
- [ContextForge GitHub](https://github.com/IBM/mcp-context-forge)