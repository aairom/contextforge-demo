#!/bin/bash

# ContextForge Demo Setup Script
# This script sets up the complete demo environment

set -e  # Exit on error

echo "=========================================="
echo "  ContextForge MCP Gateway Demo Setup"
echo "=========================================="
echo ""

# Check Python version
echo "Checking Python version..."
PYTHON_VERSION=$(python3 --version 2>&1 | awk '{print $2}')
PYTHON_MAJOR=$(echo $PYTHON_VERSION | cut -d. -f1)
PYTHON_MINOR=$(echo $PYTHON_VERSION | cut -d. -f2)

echo "Detected Python $PYTHON_VERSION"

if [ "$PYTHON_MAJOR" -eq 3 ] && [ "$PYTHON_MINOR" -ge 14 ]; then
    echo ""
    echo "╔════════════════════════════════════════════════════════════════╗"
    echo "║  ⚠️  PYTHON 3.14+ DETECTED - GATEWAY NOT COMPATIBLE           ║"
    echo "╚════════════════════════════════════════════════════════════════╝"
    echo ""
    echo "The mcp-contextforge-gateway package requires Python 3.11-3.13"
    echo "Your version: Python $PYTHON_VERSION"
    echo ""
    echo "🚀 AUTOMATIC SOLUTION: Install Python 3.13 via Homebrew"
    echo ""
    read -p "Would you like to automatically install Python 3.13 via brew? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo ""
        echo "Installing Python 3.13 via Homebrew..."
        
        # Check if brew is installed
        if ! command -v brew &> /dev/null; then
            echo "❌ Homebrew not found. Installing Homebrew first..."
            /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        fi
        
        # Install Python 3.13
        echo "Installing python@3.13..."
        brew install python@3.13
        
        # Find the Python 3.13 executable
        PYTHON313_PATH=$(brew --prefix python@3.13)/bin/python3.13
        
        if [ -f "$PYTHON313_PATH" ]; then
            echo "✓ Python 3.13 installed successfully at: $PYTHON313_PATH"
            echo ""
            echo "Using Python 3.13 for this project..."
            
            # Override python3 command for this script
            alias python3="$PYTHON313_PATH"
            PYTHON_VERSION=$($PYTHON313_PATH --version 2>&1 | awk '{print $2}')
            echo "✓ Now using Python $PYTHON_VERSION"
            
            # Clean up old virtual environments
            echo ""
            echo "Cleaning up old virtual environments..."
            rm -rf venv mcp-server/venv client/venv
            echo "✓ Old virtual environments removed"
            
            # Set the Python executable to use
            PYTHON_EXEC="$PYTHON313_PATH"
        else
            echo "❌ Failed to install Python 3.13"
            echo "Please install manually and run setup again"
            exit 1
        fi
    else
        echo ""
        echo "Setup cancelled. To install Python 3.13 manually:"
        echo "  brew install python@3.13"
        echo "  export PATH=\"\$(brew --prefix python@3.13)/bin:\$PATH\""
        echo "  ./setup.sh"
        echo ""
        echo "Or see README_PYTHON_3.14.md for other options (pyenv, Docker, Conda)"
        exit 1
    fi
elif [ "$PYTHON_MAJOR" -ne 3 ] || [ "$PYTHON_MINOR" -lt 11 ]; then
    echo "Error: Python 3.11 or higher (but less than 3.14) is required"
    echo "Current version: $PYTHON_VERSION"
    exit 1
fi

# Set Python executable if not already set
if [ -z "$PYTHON_EXEC" ]; then
    PYTHON_EXEC="python3"
fi

# Create main virtual environment
echo ""
echo "Creating main virtual environment with $PYTHON_EXEC..."
if [ ! -d "venv" ]; then
    $PYTHON_EXEC -m venv venv
    echo "✓ Virtual environment created"
else
    echo "✓ Virtual environment already exists"
fi

# Activate virtual environment
echo ""
echo "Activating virtual environment..."
source venv/bin/activate

# Upgrade pip
echo ""
echo "Upgrading pip..."
pip install --upgrade pip

# Install main dependencies
echo ""
if [ "$SKIP_GATEWAY" = true ]; then
    echo "Installing MCP SDK and dependencies (without gateway)..."
    pip install mcp pytz requests
    echo ""
    echo "⚠️  Gateway not installed due to Python version compatibility"
    echo "To install the gateway:"
    echo "  1. Install Python 3.13: pyenv install 3.13 && pyenv local 3.13"
    echo "  2. Run: pip install mcp-contextforge-gateway"
else
    echo "Installing ContextForge Gateway and dependencies..."
    pip install mcp-contextforge-gateway mcp pytz requests
fi

# Create MCP server virtual environment
echo ""
echo "Setting up MCP server environment..."
cd mcp-server
if [ ! -d "venv" ]; then
    $PYTHON_EXEC -m venv venv
    echo "✓ MCP server virtual environment created"
else
    echo "✓ MCP server virtual environment already exists"
fi

source venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt
deactivate
cd ..

# Create client virtual environment
echo ""
echo "Setting up client environment..."
cd client
if [ ! -d "venv" ]; then
    $PYTHON_EXEC -m venv venv
    echo "✓ Client virtual environment created"
else
    echo "✓ Client virtual environment already exists"
fi

source venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt
deactivate
cd ..

# Create .env file if it doesn't exist
echo ""
echo "Setting up environment configuration..."
if [ ! -f ".env" ]; then
    cp .env.example .env
    echo "✓ Created .env file from template"
    echo "  Please review and customize .env as needed"
else
    echo "✓ .env file already exists"
fi

# Make scripts executable
echo ""
echo "Making scripts executable..."
chmod +x setup.sh
chmod +x run.sh
chmod +x stop.sh
chmod +x mcp-server/server.py
chmod +x client/client.py

echo ""
if [ "$SKIP_GATEWAY" = true ]; then
    echo "=========================================="
    echo "  Setup Complete (LIMITED)"
    echo "=========================================="
    echo ""
    echo "⚠️  Gateway NOT installed due to Python 3.14"
    echo ""
    echo "📖 Read PYTHON_3.14_NOTICE.txt for next steps"
    echo ""
    echo "To run the FULL demo:"
    echo "  1. Install Python 3.13 (see README_PYTHON_3.14.md)"
    echo "  2. Run ./setup.sh again"
    echo "  3. Run ./run.sh"
    echo ""
else
    echo "=========================================="
    echo "  Setup Complete!"
    echo "=========================================="
    echo ""
    echo "Next steps:"
    echo "  1. Review and customize .env file if needed"
    echo "  2. Run the demo: ./run.sh"
    echo ""
    echo "Or run components individually:"
    echo "  - Gateway: source venv/bin/activate && mcpgateway --host 0.0.0.0 --port 4444"
    echo "  - Server:  cd mcp-server && source venv/bin/activate && python server.py"
    echo "  - Client:  cd client && source venv/bin/activate && python client.py"
    echo ""
fi

# Made with Bob
