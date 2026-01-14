# Getting Started with ContextForge MCP Gateway

Welcome! This guide will help you get started with the ContextForge MCP Gateway demo in just a few minutes.

## What You'll Build

By following this guide, you'll have a complete MCP ecosystem running:

```
Your Computer
│
├─ MCP Time Server (Port 8003)
│  └─ Provides 5 time-related tools
│
├─ ContextForge Gateway (Port 4444)
│  └─ Manages servers and exposes REST API
│
└─ Client Application
   └─ Calls tools through the gateway
```

## Prerequisites Check

Before starting, ensure you have:

- [ ] Python installed (any version - setup will handle compatibility)
- [ ] Homebrew (macOS/Linux) - for automatic Python 3.13 installation if needed
- [ ] pip (Python package manager)
- [ ] Terminal/Command line access
- [ ] Internet connection (for downloading packages)

**Check your Python version:**
```bash
python3 --version
```

**Don't worry about the version!**
- ✅ If you have Python 3.11-3.13: Setup will work directly
- ⚡ If you have Python 3.14+: Setup will automatically offer to install Python 3.13 via Homebrew

The setup script handles everything automatically - just run `./setup.sh` and follow the prompts!

## Step-by-Step Setup

### Step 1: Navigate to the Project

```bash
cd contextforge-demo
```

### Step 2: Run Setup

```bash
chmod +x setup.sh
./setup.sh
```

**What this does:**
- Creates Python virtual environments
- Installs ContextForge Gateway
- Installs MCP server dependencies
- Installs client dependencies
- Creates configuration file

**Expected output:**
```
==========================================
  ContextForge MCP Gateway Demo Setup
==========================================

Checking Python version...
Python 3.9.x

Creating main virtual environment...
✓ Virtual environment created

Installing ContextForge Gateway and dependencies...
✓ Dependencies installed

...

==========================================
  Setup Complete!
==========================================
```

### Step 3: Run the Demo

```bash
chmod +x run.sh
./run.sh
```

**What this does:**
1. Starts the MCP Time Server
2. Starts the ContextForge Gateway
3. Registers the server with the gateway
4. Runs the client demo

**Expected output:**
```
==========================================
  ContextForge MCP Gateway Demo
==========================================

Starting components...

1. Starting MCP Time Server on port 8003...
   ✓ MCP Server started (PID: 12345)

2. Starting ContextForge Gateway on port 4444...
   ✓ Gateway started (PID: 12346)
   Admin UI: http://localhost:4444

3. Generating authentication token...
   ✓ Token generated

4. Registering MCP server with gateway...
   ✓ Server registered

5. Running client demo...

============================================================
  1. Gateway Version
============================================================

{
  "version": "1.0.0",
  "name": "mcp-context-forge-gateway"
}

...
```

## Understanding the Output

The demo will show you:

### 1. Gateway Information
- Version and status
- Available endpoints

### 2. Server Registration
- Confirmation that the time server is registered
- Server details and capabilities

### 3. Tool Discovery
- List of 5 available tools:
  - `get_current_time`
  - `convert_timezone`
  - `calculate_time_diff`
  - `list_timezones`
  - `add_time`

### 4. Tool Execution Examples
- Getting current time in different formats
- Converting between timezones
- Calculating time differences
- Listing available timezones
- Adding time durations

## Exploring the Admin UI

While the demo is running, open your browser to:

```
http://localhost:4444
```

You'll see:
- Registered gateways
- Available servers
- Tool catalog
- Server management interface

## Interactive Mode

After the demo completes, try interactive mode:

```bash
cd client
source venv/bin/activate
export GATEWAY_URL='http://localhost:4444'
export MCPGATEWAY_BEARER_TOKEN='<token-from-demo>'
export CLIENT_MODE=interactive
python3 client.py
```

**Interactive commands:**
```
1. list-tools    - List all available tools
2. call-tool     - Call a specific tool
3. list-servers  - List registered servers
4. version       - Show gateway version
5. quit          - Exit
```

## Testing Individual Components

### Test the Gateway

```bash
# In a new terminal
export MCPGATEWAY_BEARER_TOKEN=$(python3 -m mcpgateway.utils.create_jwt_token \
  --username admin@example.com --exp 10000 --secret my-test-key)

curl -s -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  http://localhost:4444/version | jq
```

### Test a Tool

```bash
curl -s -X POST \
  -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "tool": "get_current_time",
    "arguments": {
      "format": "readable",
      "timezone": "America/New_York"
    }
  }' \
  http://localhost:4444/tools/call | jq
```

## Common Issues and Solutions

### Issue: Port Already in Use

**Error:** `Address already in use`

**Solution:**
```bash
# Find what's using the port
lsof -i :4444

# Kill the process
kill -9 <PID>
```

### Issue: Python Version Too Old

**Error:** `Python 3.9 or higher required`

**Solution:**
- Install Python 3.9+ from python.org
- Or use pyenv to manage Python versions

### Issue: Permission Denied

**Error:** `Permission denied: './setup.sh'`

**Solution:**
```bash
chmod +x setup.sh
chmod +x run.sh
```

### Issue: Module Not Found

**Error:** `ModuleNotFoundError: No module named 'mcp'`

**Solution:**
```bash
# Activate virtual environment
source venv/bin/activate

# Reinstall dependencies
pip install -r requirements.txt
```

## Next Steps

Now that you have the demo running:

### 1. Explore the Code
- **MCP Server**: `mcp-server/server.py`
- **Client**: `client/client.py`
- **Configuration**: `.env`

### 2. Read the Documentation
- [README.md](README.md) - Full documentation
- [EXAMPLES.md](EXAMPLES.md) - Usage examples
- [docs/architecture.md](docs/architecture.md) - Architecture details

### 3. Experiment
- Modify the MCP server to add new tools
- Create your own MCP server
- Build a custom client application

### 4. Deploy
- Try Docker deployment
- Set up for production
- Scale horizontally

## Quick Reference

### Start Everything
```bash
./run.sh
```

### Stop Everything
Press `Ctrl+C` in the terminal running `./run.sh`

### Start Components Individually

**Gateway:**
```bash
source venv/bin/activate
export BASIC_AUTH_PASSWORD=pass
export JWT_SECRET_KEY=my-test-key
mcpgateway --host 0.0.0.0 --port 4444
```

**MCP Server:**
```bash
cd mcp-server
source venv/bin/activate
python3 -m mcpgateway.translate \
  --stdio "python3 server.py" \
  --expose-sse \
  --port 8003
```

**Client:**
```bash
cd client
source venv/bin/activate
export GATEWAY_URL='http://localhost:4444'
export MCPGATEWAY_BEARER_TOKEN='<your-token>'
python3 client.py
```

## Getting Help

- **Documentation**: Check the `docs/` directory
- **Examples**: See `EXAMPLES.md`
- **Issues**: Visit the GitHub repository
- **Community**: Join the MCP community

## Success Checklist

- [ ] Setup completed without errors
- [ ] Demo ran successfully
- [ ] Saw tool execution results
- [ ] Accessed admin UI at http://localhost:4444
- [ ] Tried interactive mode
- [ ] Tested individual components

**Congratulations!** You now have a working ContextForge MCP Gateway setup! 🎉

## What's Next?

Choose your path:

**For Learners:**
→ Read [architecture.md](docs/architecture.md) to understand how it works

**For Developers:**
→ Check [EXAMPLES.md](EXAMPLES.md) for integration examples

**For Builders:**
→ Start creating your own MCP server

**For Deployers:**
→ Review deployment options in [README.md](README.md)

---

**Need help?** Open an issue on GitHub or check the documentation!