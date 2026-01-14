# GitHub Repository Setup Guide

This guide will help you publish this ContextForge MCP Gateway demo to GitHub.

## Quick Start

```bash
chmod +x init-github.sh
./init-github.sh
```

That's it! The script will guide you through the process.

## Prerequisites

### 1. Install GitHub CLI

The script uses GitHub CLI (`gh`) to create and manage repositories.

#### macOS
```bash
brew install gh
```

#### Linux (Debian/Ubuntu)
```bash
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null
sudo apt update
sudo apt install gh
```

#### Linux (Fedora/CentOS/RHEL)
```bash
sudo dnf install gh
```

#### Windows
```bash
winget install --id GitHub.cli
```

Or download from: https://cli.github.com/

### 2. Authenticate with GitHub

```bash
gh auth login
```

Follow the prompts to authenticate. You can choose:
- Login with a web browser (recommended)
- Login with an authentication token

## What the Script Does

The `init-github.sh` script automates the entire process:

1. **Checks Prerequisites**
   - Verifies GitHub CLI is installed
   - Confirms you're authenticated with GitHub

2. **Initializes Git Repository**
   - Creates `.git` directory if not present
   - Creates/updates `.gitignore` file

3. **Prompts for Configuration**
   - Repository visibility (public or private)
   - Repository description

4. **Creates GitHub Repository**
   - Uses the folder name as repository name
   - Sets the specified visibility
   - Adds the description

5. **Makes Initial Commit**
   - Adds all files (respecting `.gitignore`)
   - Creates a detailed initial commit message

6. **Pushes to GitHub**
   - Sets up the remote origin
   - Pushes to the main branch
   - Displays the repository URL

## Step-by-Step Manual Process

If you prefer to do it manually:

### 1. Initialize Git

```bash
cd contextforge-demo
git init
```

### 2. Add Files

```bash
git add .
```

### 3. Create Initial Commit

```bash
git commit -m "Initial commit: ContextForge MCP Gateway demo"
```

### 4. Create GitHub Repository

```bash
gh repo create contextforge-demo --public --source=. --remote=origin
```

Or for a private repository:

```bash
gh repo create contextforge-demo --private --source=. --remote=origin
```

### 5. Push to GitHub

```bash
git branch -M main
git push -u origin main
```

## Repository Configuration

### Visibility Options

**Public Repository:**
- Anyone can see your repository
- Good for open-source projects
- Appears in search results
- Can be forked by anyone

**Private Repository:**
- Only you and collaborators can see it
- Good for proprietary or work-in-progress code
- Not searchable
- Requires explicit access grants

### Repository Description

The default description is:
```
ContextForge MCP Gateway Demo - Complete end-to-end application demonstrating IBM ContextForge MCP Gateway with Docker and Kubernetes support
```

You can customize this during the script execution or later via:
```bash
gh repo edit --description "Your custom description"
```

## Post-Setup Tasks

After pushing to GitHub, consider these additional steps:

### 1. Add Topics/Tags

Help others discover your project:

```bash
gh repo edit --add-topic mcp
gh repo edit --add-topic contextforge
gh repo edit --add-topic python
gh repo edit --add-topic docker
gh repo edit --add-topic kubernetes
gh repo edit --add-topic gateway
gh repo edit --add-topic demo
```

Or via the web interface:
1. Go to your repository
2. Click the gear icon next to "About"
3. Add topics

### 2. Enable GitHub Actions (Optional)

Create `.github/workflows/ci.yml` for automated testing:

```yaml
name: CI

on: [push, pull_request]

jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      - name: Set up Python
        uses: actions/setup-python@v4
        with:
          python-version: '3.13'
      - name: Install dependencies
        run: |
          python -m pip install --upgrade pip
          pip install -r requirements.txt
      - name: Run tests
        run: |
          # Add your test commands here
          echo "Tests would run here"
```

### 3. Add Branch Protection Rules

Protect your main branch:

```bash
gh repo edit --enable-branch-protection main
```

Or via web interface:
1. Go to Settings → Branches
2. Add rule for `main` branch
3. Enable desired protections

### 4. Add Collaborators

```bash
gh repo add-collaborator USERNAME
```

### 5. Create Initial Release

```bash
gh release create v1.0.0 --title "Initial Release" --notes "First public release of ContextForge MCP Gateway Demo"
```

## Useful GitHub CLI Commands

### Repository Management

```bash
# View repository in browser
gh repo view --web

# Edit repository settings
gh repo edit

# Clone repository
gh repo clone YOUR_USERNAME/contextforge-demo

# Archive repository
gh repo archive

# Delete repository (careful!)
gh repo delete
```

### Issues and Pull Requests

```bash
# Create an issue
gh issue create

# List issues
gh issue list

# Create a pull request
gh pr create

# List pull requests
gh pr list
```

### Releases

```bash
# Create a release
gh release create v1.0.0

# List releases
gh release list

# Download release assets
gh release download v1.0.0
```

## Troubleshooting

### "gh: command not found"

GitHub CLI is not installed. Follow the installation instructions above.

### "Not authenticated with GitHub"

Run:
```bash
gh auth login
```

### "Repository already exists"

If you've already created a repository with this name:

1. Delete the existing repository:
   ```bash
   gh repo delete YOUR_USERNAME/contextforge-demo
   ```

2. Or use a different name:
   ```bash
   gh repo create contextforge-demo-v2 --public --source=. --remote=origin
   ```

### "Permission denied"

Ensure you have write access to your GitHub account and that your authentication token has the necessary scopes.

### Git Push Fails

If the push fails, try:

```bash
# Check remote
git remote -v

# Re-add remote if needed
git remote remove origin
git remote add origin https://github.com/YOUR_USERNAME/contextforge-demo.git

# Force push (use with caution)
git push -u origin main --force
```

## Best Practices

### Before Pushing

1. **Review `.gitignore`**: Ensure sensitive files are excluded
2. **Check `.env` files**: Never commit secrets or passwords
3. **Review commit history**: Ensure no sensitive data in commits
4. **Test locally**: Verify everything works before pushing

### After Pushing

1. **Add README badges**: Build status, license, etc.
2. **Set up CI/CD**: Automate testing and deployment
3. **Write good commit messages**: Clear, descriptive, conventional
4. **Tag releases**: Use semantic versioning (v1.0.0, v1.1.0, etc.)

### Security

1. **Use secrets**: Store sensitive data in GitHub Secrets
2. **Enable 2FA**: Protect your GitHub account
3. **Review permissions**: Limit access to necessary collaborators
4. **Scan for secrets**: Use tools like git-secrets or truffleHog

## Additional Resources

- [GitHub CLI Documentation](https://cli.github.com/manual/)
- [GitHub Docs](https://docs.github.com/)
- [Git Documentation](https://git-scm.com/doc)
- [Semantic Versioning](https://semver.org/)
- [Conventional Commits](https://www.conventionalcommits.org/)

## Support

If you encounter issues:

1. Check the [GitHub CLI documentation](https://cli.github.com/manual/)
2. Search [GitHub Community](https://github.community/)
3. Create an issue in this repository
4. Contact the maintainers

---

**Ready to publish?** Run `./init-github.sh` and follow the prompts!