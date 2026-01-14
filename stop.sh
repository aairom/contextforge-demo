#!/bin/bash

# ContextForge Demo Stop Script
# This script stops all running components

echo "=========================================="
echo "  Stopping ContextForge MCP Gateway Demo"
echo "=========================================="
echo ""

# Function to stop process by name
stop_process() {
    local process_name=$1
    local pids=$(pgrep -f "$process_name")
    
    if [ -n "$pids" ]; then
        echo "Stopping $process_name..."
        echo "$pids" | xargs kill -TERM 2>/dev/null
        sleep 2
        
        # Force kill if still running
        local remaining=$(pgrep -f "$process_name")
        if [ -n "$remaining" ]; then
            echo "  Force stopping $process_name..."
            echo "$remaining" | xargs kill -9 2>/dev/null
        fi
        echo "  ✓ $process_name stopped"
    else
        echo "  ℹ $process_name not running"
    fi
}

# Stop MCP Gateway
stop_process "mcpgateway"

# Stop MCP Server (translate process)
stop_process "mcpgateway.translate"

# Stop any Python processes related to our demo
stop_process "contextforge-demo.*python"

# Stop any remaining processes on our ports
echo ""
echo "Checking ports..."

# Check port 4444 (Gateway)
PORT_4444_PID=$(lsof -ti:4444 2>/dev/null)
if [ -n "$PORT_4444_PID" ]; then
    echo "Stopping process on port 4444..."
    kill -TERM $PORT_4444_PID 2>/dev/null
    sleep 1
    # Force kill if needed
    if lsof -ti:4444 >/dev/null 2>&1; then
        kill -9 $PORT_4444_PID 2>/dev/null
    fi
    echo "  ✓ Port 4444 freed"
else
    echo "  ℹ Port 4444 already free"
fi

# Check port 8003 (MCP Server)
PORT_8003_PID=$(lsof -ti:8003 2>/dev/null)
if [ -n "$PORT_8003_PID" ]; then
    echo "Stopping process on port 8003..."
    kill -TERM $PORT_8003_PID 2>/dev/null
    sleep 1
    # Force kill if needed
    if lsof -ti:8003 >/dev/null 2>&1; then
        kill -9 $PORT_8003_PID 2>/dev/null
    fi
    echo "  ✓ Port 8003 freed"
else
    echo "  ℹ Port 8003 already free"
fi

# Clean up any stale PID files if they exist
if [ -f ".gateway.pid" ]; then
    rm -f .gateway.pid
fi

if [ -f ".server.pid" ]; then
    rm -f .server.pid
fi

echo ""
echo "=========================================="
echo "  All components stopped"
echo "=========================================="
echo ""
echo "To start again, run: ./run.sh"
echo ""

# Made with Bob
