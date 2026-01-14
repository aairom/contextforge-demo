#!/bin/bash

# ContextForge Demo Run Script
# This script runs all components of the demo

set -e  # Exit on error

echo "=========================================="
echo "  ContextForge MCP Gateway Demo"
echo "=========================================="
echo ""

# Load environment variables
if [ -f ".env" ]; then
    echo "Loading environment variables from .env..."
    export $(cat .env | grep -v '^#' | xargs)
else
    echo "Warning: .env file not found. Using defaults..."
    export MCPGATEWAY_UI_ENABLED=true
    export MCPGATEWAY_ADMIN_API_ENABLED=true
    export PLATFORM_ADMIN_EMAIL=admin@example.com
    export PLATFORM_ADMIN_PASSWORD=changeme
    export PLATFORM_ADMIN_FULL_NAME="Platform Administrator"
    export BASIC_AUTH_PASSWORD=pass
    export JWT_SECRET_KEY=my-test-key
    export GATEWAY_HOST=0.0.0.0
    export GATEWAY_PORT=4444
fi

# Function to cleanup on exit
cleanup() {
    echo ""
    echo "Shutting down..."
    kill $(jobs -p) 2>/dev/null || true
    exit
}

trap cleanup SIGINT SIGTERM

# Check if virtual environment exists
if [ ! -d "venv" ]; then
    echo "Error: Virtual environment not found. Please run ./setup.sh first"
    exit 1
fi

echo ""
echo "Starting components..."
echo ""

# Start MCP Server in background
echo "1. Starting MCP Time Server on port 8003..."
cd mcp-server
source venv/bin/activate
python3 -m mcpgateway.translate \
    --stdio "python3 server.py" \
    --expose-sse \
    --expose-streamable-http \
    --port 8003 > ../mcp-server.log 2>&1 &
MCP_SERVER_PID=$!
deactivate
cd ..
echo "   ✓ MCP Server started (PID: $MCP_SERVER_PID)"
echo "   Log: mcp-server.log"

# Wait for server to start
sleep 3

# Start Gateway in background
echo ""
echo "2. Starting ContextForge Gateway on port ${GATEWAY_PORT:-4444}..."
source venv/bin/activate
mcpgateway --host ${GATEWAY_HOST:-0.0.0.0} --port ${GATEWAY_PORT:-4444} > gateway.log 2>&1 &
GATEWAY_PID=$!
echo "   ✓ Gateway started (PID: $GATEWAY_PID)"
echo "   Log: gateway.log"
echo "   Admin UI: http://localhost:${GATEWAY_PORT:-4444}"

# Wait for gateway to start
sleep 5

# Generate bearer token
echo ""
echo "3. Generating authentication token..."
source venv/bin/activate
export MCPGATEWAY_BEARER_TOKEN=$(python -m mcpgateway.utils.create_jwt_token \
    --username ${PLATFORM_ADMIN_EMAIL:-admin@example.com} \
    --exp 10000 \
    --secret ${JWT_SECRET_KEY:-my-test-key} 2>/dev/null | tail -1)
deactivate
echo "   ✓ Token generated"

# Register the MCP server with the gateway
echo ""
echo "4. Registering MCP server with gateway..."
sleep 2
curl -s -X POST \
    -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
    -H "Content-Type: application/json" \
    -d '{"server":{"name":"time_server","description":"Time and timezone tools"}}' \
    http://localhost:${GATEWAY_PORT:-4444}/servers > /dev/null 2>&1 && \
    echo "   ✓ Server registered" || \
    echo "   ⚠ Server may already be registered"

# Run the client demo
echo ""
echo "5. Running client demo..."
echo ""
cd client
source venv/bin/activate
export GATEWAY_URL="http://localhost:${GATEWAY_PORT:-4444}"
python3 client.py
deactivate
cd ..

echo ""
echo "=========================================="
echo "  Demo Complete!"
echo "=========================================="
echo ""
echo "Components are still running:"
echo "  - MCP Server (PID: $MCP_SERVER_PID)"
echo "  - Gateway (PID: $GATEWAY_PID)"
echo "  - Admin UI: http://localhost:${GATEWAY_PORT:-4444}"
echo ""
echo "To run the client again:"
echo "  cd client"
echo "  source venv/bin/activate"
echo "  export GATEWAY_URL='http://localhost:${GATEWAY_PORT:-4444}'"
echo "  export MCPGATEWAY_BEARER_TOKEN='$MCPGATEWAY_BEARER_TOKEN'"
echo "  python3 client.py"
echo ""
echo "To run in interactive mode:"
echo "  export CLIENT_MODE=interactive"
echo "  python3 client.py"
echo ""
echo "Press Ctrl+C to stop all components..."
echo ""

# Keep script running
wait

# Made with Bob
