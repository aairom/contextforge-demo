# Running with Python 3.14 - Important Notice

## Current Situation

You have Python 3.14 installed, but the `mcp-contextforge-gateway` package currently only supports Python 3.11-3.13.

## ⚡ EASIEST SOLUTION: Automatic Installation (Recommended)

**Just run the setup script - it will handle everything automatically!**

```bash
cd contextforge-demo
./setup.sh
```

When prompted, choose **"y"** to automatically install Python 3.13 via Homebrew. The script will:
1. Install Python 3.13 via brew (if not already installed)
2. Create virtual environments with Python 3.13
3. Install all dependencies
4. Configure everything correctly

**That's it!** No manual configuration needed.

---

## Manual Installation Options

If you prefer to install Python 3.13 manually, here are your options:

### Option 1: Install Python 3.13 with Homebrew (Manual - 5 minutes)

```bash
# Install Python 3.13
brew install python@3.13

# Add to PATH (add this to your ~/.zshrc or ~/.bashrc)
export PATH="$(brew --prefix python@3.13)/bin:$PATH"

# Verify
python3.13 --version

# Clean up old virtual environments
cd contextforge-demo
rm -rf venv mcp-server/venv client/venv

# Run setup (will use Python 3.13)
./setup.sh
```

### Option 2: Install Python 3.13 with pyenv (5 minutes)

This is the easiest way to run the demo without affecting your system Python:

```bash
# 1. Install pyenv (if not already installed)
# macOS:
brew install pyenv

# Linux:
curl https://pyenv.run | bash

# 2. Install Python 3.13
pyenv install 3.13.0

# 3. Set Python 3.13 for this project only
cd contextforge-demo
pyenv local 3.13.0

# 4. Verify
python --version  # Should show 3.13.0

# 5. Clean up old virtual environments
rm -rf venv mcp-server/venv client/venv

# 6. Run setup
./setup.sh

# 7. Run the demo
./run.sh
```

### Option 2: Use Docker (No Python installation needed)

Run the entire demo in a Docker container:

```bash
cd contextforge-demo

# Create Dockerfile
cat > Dockerfile <<'EOF'
FROM python:3.13-slim

WORKDIR /app
COPY . .

RUN apt-get update && apt-get install -y curl jq && \
    chmod +x setup.sh run.sh && \
    ./setup.sh

EXPOSE 4444 8003

CMD ["bash", "-c", "./run.sh && tail -f /dev/null"]
EOF

# Build the image
docker build -t contextforge-demo .

# Run the container
docker run -p 4444:4444 -p 8003:8003 contextforge-demo

# Access the admin UI at http://localhost:4444
```

### Option 3: Use Conda/Miniconda

```bash
# Install Miniconda if you don't have it
# Download from: https://docs.conda.io/en/latest/miniconda.html

# Create environment with Python 3.13
conda create -n contextforge python=3.13 -y

# Activate environment
conda activate contextforge

# Navigate to project
cd contextforge-demo

# Clean up old virtual environments
rm -rf venv mcp-server/venv client/venv

# Run setup
./setup.sh

# Run demo
./run.sh
```

### Option 4: Wait for Package Update

The package maintainers typically update for new Python versions within a few months. You can:

1. Star the repository to get notified: https://github.com/IBM/mcp-context-forge
2. Check PyPI for updates: https://pypi.org/project/mcp-contextforge-gateway/
3. Come back in a few weeks

## What You Can Do Now (Without Gateway)

Even without the gateway, you can still explore the MCP server implementation:

### Run the MCP Server Standalone

```bash
cd mcp-server
python3 -m venv venv
source venv/bin/activate
pip install mcp pytz
python server.py
```

The server will run and you can study the code to understand how MCP servers work.

### Study the Code

All the code is available for learning:
- [`mcp-server/server.py`](mcp-server/server.py) - Complete MCP server implementation
- [`client/client.py`](client/client.py) - Client implementation
- [`docs/architecture.md`](docs/architecture.md) - Architecture documentation

## Why This Limitation?

The `mcp-contextforge-gateway` package has dependencies that haven't been updated for Python 3.14 yet. This is common with new Python releases - packages need time to update and test compatibility.

## Recommended: Use pyenv

The pyenv approach is best because:
- ✅ Doesn't affect your system Python
- ✅ Takes only 5 minutes
- ✅ Lets you switch between Python versions easily
- ✅ Works on macOS, Linux, and WSL

## Need Help?

See the detailed guide: [PYTHON_VERSION.md](PYTHON_VERSION.md)

## Quick Reference

| Method | Time | Difficulty | Recommendation |
|--------|------|------------|----------------|
| pyenv | 5 min | Easy | ⭐ Best option |
| Docker | 10 min | Medium | Good if you know Docker |
| Conda | 10 min | Easy | Good if you use Conda |
| Wait | Weeks | N/A | Only if not urgent |

---

**Bottom Line**: Install Python 3.13 with pyenv, then run `./setup.sh` and `./run.sh`. It's the fastest path to success! 🚀