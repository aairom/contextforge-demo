# Python Version Compatibility Guide

## Current Requirement

The `mcp-contextforge-gateway` package currently requires:
- **Python 3.11, 3.12, or 3.13**
- **NOT compatible with Python 3.14+** (as of January 2026)

## Check Your Python Version

```bash
python3 --version
```

## If You Have Python 3.14+

You have several options:

### Option 1: Use pyenv (Recommended)

Install and use Python 3.13 alongside your current version:

```bash
# Install pyenv (if not already installed)
# macOS
brew install pyenv

# Linux
curl https://pyenv.run | bash

# Install Python 3.13
pyenv install 3.13.0

# Set Python 3.13 for this project only
cd contextforge-demo
pyenv local 3.13.0

# Verify
python --version  # Should show 3.13.0

# Now run setup
./setup.sh
```

### Option 2: Use Conda/Miniconda

Create an environment with Python 3.13:

```bash
# Create environment
conda create -n contextforge python=3.13

# Activate environment
conda activate contextforge

# Navigate to project
cd contextforge-demo

# Run setup
./setup.sh
```

### Option 3: Install Python 3.13 System-Wide

**macOS:**
```bash
brew install python@3.13
```

**Linux (Ubuntu/Debian):**
```bash
sudo add-apt-repository ppa:deadsnakes/ppa
sudo apt update
sudo apt install python3.13 python3.13-venv
```

**Windows:**
Download from [python.org](https://www.python.org/downloads/)

### Option 4: Use Docker

Run the entire demo in a Docker container with Python 3.13:

```bash
# Create Dockerfile
cat > Dockerfile <<EOF
FROM python:3.13-slim

WORKDIR /app
COPY . .

RUN chmod +x setup.sh && ./setup.sh

CMD ["./run.sh"]
EOF

# Build and run
docker build -t contextforge-demo .
docker run -p 4444:4444 -p 8003:8003 contextforge-demo
```

## Checking Package Compatibility

To see which Python versions are supported:

```bash
pip index versions mcp-contextforge-gateway
```

## When Will Python 3.14 Be Supported?

The package maintainers typically update compatibility within a few months of a new Python release. Check:
- [PyPI Package Page](https://pypi.org/project/mcp-contextforge-gateway/)
- [GitHub Repository](https://github.com/IBM/mcp-context-forge)

## Running Without the Gateway (Limited)

If you can't install Python 3.13 right now, you can still:

1. **Explore the MCP Server Code**
   - The MCP server itself works with Python 3.14
   - Study the implementation in `mcp-server/server.py`

2. **Test MCP Server Directly**
   ```bash
   cd mcp-server
   python3 -m venv venv
   source venv/bin/activate
   pip install mcp pytz
   python server.py
   ```

3. **Wait for Package Update**
   - Star the GitHub repo to get notified of updates
   - Check back in a few weeks

## Troubleshooting

### "command not found: pyenv"

Install pyenv first:
```bash
# macOS
brew install pyenv

# Linux
curl https://pyenv.run | bash
```

### "python3.13: command not found"

Make sure Python 3.13 is in your PATH:
```bash
# Check available Python versions
ls /usr/bin/python* 
ls /usr/local/bin/python*

# Or use pyenv
pyenv versions
```

### Virtual Environment Issues

If you created a venv with Python 3.14, remove it:
```bash
rm -rf venv
rm -rf mcp-server/venv
rm -rf client/venv

# Then run setup with Python 3.13
./setup.sh
```

## Quick Reference

| Python Version | Status | Action |
|---------------|--------|--------|
| 3.10 or lower | ❌ Not Supported | Upgrade to 3.11+ |
| 3.11 | ✅ Supported | Run `./setup.sh` |
| 3.12 | ✅ Supported | Run `./setup.sh` |
| 3.13 | ✅ Supported | Run `./setup.sh` |
| 3.14+ | ⚠️ Not Yet Supported | Use pyenv or wait for update |

## Need Help?

- Check the [main README](README.md)
- Visit the [GitHub Issues](https://github.com/IBM/mcp-context-forge/issues)
- Review [Getting Started Guide](GETTING_STARTED.md)