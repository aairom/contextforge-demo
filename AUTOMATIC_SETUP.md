# Automatic Python 3.13 Installation Guide

## Overview

The setup script now includes **automatic Python 3.13 installation** via Homebrew! If you have Python 3.14+, the script will detect it and offer to install Python 3.13 automatically.

## How It Works

### Step 1: Run Setup

```bash
cd contextforge-demo
./setup.sh
```

### Step 2: Automatic Detection

The script will detect your Python version:

```
==========================================
  ContextForge MCP Gateway Demo Setup
==========================================

Checking Python version...
Detected Python 3.14.0

╔════════════════════════════════════════════════════════════════╗
║  ⚠️  PYTHON 3.14+ DETECTED - GATEWAY NOT COMPATIBLE           ║
╚════════════════════════════════════════════════════════════════╝

The mcp-contextforge-gateway package requires Python 3.11-3.13
Your version: Python 3.14.0

🚀 AUTOMATIC SOLUTION: Install Python 3.13 via Homebrew

Would you like to automatically install Python 3.13 via brew? (y/n)
```

### Step 3: Choose Automatic Installation

Press **`y`** and Enter. The script will:

1. **Check for Homebrew** - Install it if not present
2. **Install Python 3.13** - Via `brew install python@3.13`
3. **Configure Virtual Environments** - Create venvs with Python 3.13
4. **Install Dependencies** - Install all required packages
5. **Complete Setup** - Everything ready to run!

### Step 4: Run the Demo

```bash
./run.sh
```

That's it! The demo will run with Python 3.13.

## What Gets Installed

### Homebrew (if not present)
- Package manager for macOS/Linux
- Used to install Python 3.13

### Python 3.13
- Installed via: `brew install python@3.13`
- Location: `/opt/homebrew/opt/python@3.13/bin/python3.13` (Apple Silicon)
- Or: `/usr/local/opt/python@3.13/bin/python3.13` (Intel Mac)

### Virtual Environments
Three separate virtual environments, all using Python 3.13:
- `venv/` - Main environment with gateway
- `mcp-server/venv/` - MCP server environment
- `client/venv/` - Client environment

### Python Packages
- `mcp-contextforge-gateway` - The gateway
- `mcp` - MCP SDK
- `pytz` - Timezone support
- `requests` - HTTP client

## After Installation

### Your System Python Remains Unchanged
- Your system Python 3.14 is **not modified**
- Python 3.13 is installed **alongside** your existing Python
- Virtual environments use Python 3.13
- System commands still use Python 3.14

### Using Python 3.13 Manually

If you want to use Python 3.13 directly:

```bash
# Find the path
brew --prefix python@3.13

# Use directly
$(brew --prefix python@3.13)/bin/python3.13 --version

# Or add to PATH (in ~/.zshrc or ~/.bashrc)
export PATH="$(brew --prefix python@3.13)/bin:$PATH"
```

### Switching Between Versions

```bash
# Use system Python (3.14)
python3 --version

# Use Python 3.13
python3.13 --version

# Or with full path
$(brew --prefix python@3.13)/bin/python3.13 --version
```

## Troubleshooting

### Homebrew Installation Fails

If Homebrew installation fails:

```bash
# Install Homebrew manually
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Then run setup again
./setup.sh
```

### Python 3.13 Installation Fails

If Python 3.13 installation fails:

```bash
# Try updating Homebrew first
brew update

# Then install Python 3.13
brew install python@3.13

# Verify installation
brew --prefix python@3.13

# Run setup again
./setup.sh
```

### Virtual Environment Creation Fails

If virtual environment creation fails:

```bash
# Clean up old environments
rm -rf venv mcp-server/venv client/venv

# Run setup again
./setup.sh
```

### "Command not found: brew"

On Linux, you may need to add Homebrew to your PATH:

```bash
# Add to ~/.bashrc or ~/.zshrc
echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"' >> ~/.bashrc
source ~/.bashrc
```

## Manual Installation Alternative

If you prefer not to use the automatic installation:

### Option 1: Decline and Use pyenv

```bash
# When prompted, press 'n'
# Then follow the pyenv instructions shown
```

### Option 2: Install Python 3.13 First

```bash
# Install Python 3.13 manually
brew install python@3.13

# Then run setup
./setup.sh
```

### Option 3: Use Docker

See [README_PYTHON_3.14.md](README_PYTHON_3.14.md) for Docker instructions.

## Verification

After setup completes, verify everything is working:

```bash
# Check virtual environment Python version
source venv/bin/activate
python --version  # Should show 3.13.x

# Check gateway is installed
pip list | grep mcp-contextforge-gateway

# Deactivate
deactivate
```

## Benefits of Automatic Installation

✅ **No Manual Configuration** - Everything handled automatically
✅ **Safe** - Doesn't modify system Python
✅ **Fast** - Takes 2-3 minutes total
✅ **Reliable** - Uses official Homebrew packages
✅ **Reversible** - Easy to uninstall if needed

## Uninstalling

If you want to remove Python 3.13 later:

```bash
# Remove Python 3.13
brew uninstall python@3.13

# Remove virtual environments
cd contextforge-demo
rm -rf venv mcp-server/venv client/venv
```

## FAQ

**Q: Will this affect my system Python?**
A: No, Python 3.13 is installed alongside your existing Python.

**Q: Can I use both Python 3.14 and 3.13?**
A: Yes! Use `python3` for 3.14 and `python3.13` for 3.13.

**Q: Do I need to do this every time?**
A: No, only once. After setup, just run `./run.sh` to start the demo.

**Q: What if I don't have Homebrew?**
A: The script will offer to install it automatically.

**Q: Can I use this on Linux?**
A: Yes! Homebrew works on Linux too (Linuxbrew).

**Q: What about Windows?**
A: Windows users should use WSL2 with this script, or see [PYTHON_VERSION.md](PYTHON_VERSION.md) for alternatives.

## Next Steps

After successful setup:

1. **Run the demo**: `./run.sh`
2. **Explore the code**: Check out the MCP server implementation
3. **Read the docs**: See [README.md](README.md) for full documentation
4. **Try interactive mode**: See [EXAMPLES.md](EXAMPLES.md)

---

**Questions?** See [README_PYTHON_3.14.md](README_PYTHON_3.14.md) or [PYTHON_VERSION.md](PYTHON_VERSION.md) for more details.