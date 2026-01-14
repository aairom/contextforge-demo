#!/bin/bash

# ============================================================================
# GitHub Repository Initialization Script
# ============================================================================
# This script automates the process of creating a GitHub repository and
# pushing your code to it for the first time.
#
# Prerequisites:
# 1. GitHub CLI (gh) must be installed: https://cli.github.com/
# 2. You must be authenticated with GitHub CLI: gh auth login
#
# Usage:
#   chmod +x init-github.sh
#   ./init-github.sh
# ============================================================================

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_header() {
    echo ""
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo -e "${BLUE}  $1${NC}"
    echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
    echo ""
}

# Get the repository name from the current directory
REPO_NAME=$(basename "$PWD")

print_header "GitHub Repository Initialization"
print_info "Repository name: ${REPO_NAME}"
echo ""

# Check if GitHub CLI is installed
print_info "Checking prerequisites..."
if ! command -v gh &> /dev/null; then
    print_error "GitHub CLI (gh) is not installed"
    echo ""
    echo "Please install it from: https://cli.github.com/"
    echo ""
    echo "On macOS:"
    echo "  brew install gh"
    echo ""
    echo "On Linux:"
    echo "  See: https://github.com/cli/cli/blob/trunk/docs/install_linux.md"
    echo ""
    exit 1
fi
print_success "GitHub CLI is installed"

# Check if authenticated with GitHub
if ! gh auth status &> /dev/null; then
    print_error "Not authenticated with GitHub CLI"
    echo ""
    print_info "Running: gh auth login"
    gh auth login
    echo ""
fi
print_success "Authenticated with GitHub"

# Check if git is initialized
if [ ! -d .git ]; then
    print_info "Initializing git repository..."
    git init
    print_success "Git repository initialized"
else
    print_warning "Git repository already initialized"
fi

# Check if .gitignore exists
if [ ! -f .gitignore ]; then
    print_warning ".gitignore not found, creating one..."
    cat > .gitignore << 'EOF'
# Python
__pycache__/
*.py[cod]
*$py.class
*.so
.Python
build/
develop-eggs/
dist/
downloads/
eggs/
.eggs/
lib/
lib64/
parts/
sdist/
var/
wheels/
*.egg-info/
.installed.cfg
*.egg

# Virtual Environment
venv/
env/
ENV/
.venv

# IDE
.vscode/
.idea/
*.swp
*.swo
*~

# Environment variables
.env
.env.local

# Logs
*.log
logs/

# OS
.DS_Store
Thumbs.db

# Docker
.dockerignore

# Kubernetes
*.kubeconfig
EOF
    print_success ".gitignore created"
fi

# Ask for repository visibility
echo ""
print_info "Repository visibility:"
echo "  1) Public (anyone can see)"
echo "  2) Private (only you and collaborators can see)"
echo ""
read -p "Choose visibility (1 or 2) [default: 1]: " visibility_choice
visibility_choice=${visibility_choice:-1}

if [ "$visibility_choice" = "2" ]; then
    VISIBILITY="--private"
    VISIBILITY_TEXT="private"
else
    VISIBILITY="--public"
    VISIBILITY_TEXT="public"
fi

# Ask for repository description
echo ""
read -p "Enter repository description [default: ContextForge MCP Gateway Demo]: " DESCRIPTION
DESCRIPTION=${DESCRIPTION:-"ContextForge MCP Gateway Demo - Complete end-to-end application demonstrating IBM ContextForge MCP Gateway with Docker and Kubernetes support"}

# Confirm before proceeding
echo ""
print_header "Summary"
echo "Repository name: ${REPO_NAME}"
echo "Visibility: ${VISIBILITY_TEXT}"
echo "Description: ${DESCRIPTION}"
echo ""
read -p "Proceed with GitHub repository creation? (y/n) [default: y]: " confirm
confirm=${confirm:-y}

if [ "$confirm" != "y" ] && [ "$confirm" != "Y" ]; then
    print_warning "Operation cancelled"
    exit 0
fi

# Add all files to git
echo ""
print_info "Adding files to git..."
git add .
print_success "Files added"

# Create initial commit
print_info "Creating initial commit..."
git commit -m "Initial commit: ContextForge MCP Gateway demo application

- Complete MCP Time Server with 5 tools
- ContextForge Gateway integration
- Python client with demo and interactive modes
- Docker and Docker Compose support
- Kubernetes deployment manifests
- Comprehensive documentation (12 files)
- Automated setup and run scripts"
print_success "Initial commit created"

# Create GitHub repository
print_info "Creating GitHub repository..."
gh repo create "$REPO_NAME" $VISIBILITY --description "$DESCRIPTION" --source=. --remote=origin

print_success "GitHub repository created"

# Push to GitHub
print_info "Pushing to GitHub..."
git branch -M main
git push -u origin main
print_success "Code pushed to GitHub"

# Get the repository URL
REPO_URL=$(gh repo view --json url -q .url)

print_header "Success!"
echo ""
print_success "Repository created and code pushed successfully!"
echo ""
echo "Repository URL: ${REPO_URL}"
echo ""
print_info "Next steps:"
echo "  1. Visit your repository: ${REPO_URL}"
echo "  2. Add topics/tags to help others discover your project"
echo "  3. Enable GitHub Actions if you want CI/CD"
echo "  4. Add collaborators if working in a team"
echo ""
print_info "Useful commands:"
echo "  gh repo view --web    # Open repository in browser"
echo "  gh repo edit          # Edit repository settings"
echo "  git remote -v         # View remote URLs"
echo ""

# Made with Bob
