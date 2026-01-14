# Contributing to ContextForge MCP Gateway Demo

Thank you for your interest in contributing to this project! This document provides guidelines and instructions for contributing.

## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [Getting Started](#getting-started)
- [How to Contribute](#how-to-contribute)
- [Development Setup](#development-setup)
- [Coding Standards](#coding-standards)
- [Testing](#testing)
- [Submitting Changes](#submitting-changes)

## Code of Conduct

This project follows a simple code of conduct:
- Be respectful and inclusive
- Welcome newcomers and help them learn
- Focus on constructive feedback
- Respect differing viewpoints and experiences

## Getting Started

1. **Fork the repository** on GitHub
2. **Clone your fork** locally:
   ```bash
   git clone https://github.com/YOUR_USERNAME/contextforge-demo.git
   cd contextforge-demo
   ```
3. **Set up the development environment**:
   ```bash
   ./setup.sh
   ```

## How to Contribute

### Reporting Bugs

If you find a bug, please create an issue with:
- A clear, descriptive title
- Steps to reproduce the issue
- Expected behavior vs actual behavior
- Your environment (OS, Python version, etc.)
- Any relevant logs or screenshots

### Suggesting Enhancements

Enhancement suggestions are welcome! Please create an issue with:
- A clear description of the enhancement
- Why this enhancement would be useful
- Any implementation ideas you have

### Pull Requests

1. Create a new branch for your feature:
   ```bash
   git checkout -b feature/your-feature-name
   ```

2. Make your changes following the [coding standards](#coding-standards)

3. Test your changes thoroughly

4. Commit your changes with clear, descriptive messages:
   ```bash
   git commit -m "Add feature: description of what you added"
   ```

5. Push to your fork:
   ```bash
   git push origin feature/your-feature-name
   ```

6. Create a Pull Request on GitHub

## Development Setup

### Prerequisites

- Python 3.11, 3.12, or 3.13
- pip and virtualenv
- Git
- Docker (optional, for container testing)
- Kubernetes (optional, for K8s testing)

### Local Development

```bash
# Setup virtual environments
./setup.sh

# Run the application
./run.sh

# Stop the application
./stop.sh
```

### Docker Development

```bash
# Build and run with Docker Compose
docker-compose up --build

# View logs
docker-compose logs -f

# Stop containers
docker-compose down
```

### Kubernetes Development

```bash
# Apply Kubernetes manifests
kubectl apply -f k8s/

# Check status
kubectl get pods -n contextforge

# View logs
kubectl logs -f deployment/gateway -n contextforge

# Clean up
kubectl delete -f k8s/
```

## Coding Standards

### Python Style

- Follow [PEP 8](https://pep8.org/) style guide
- Use type hints for function parameters and return values
- Maximum line length: 100 characters
- Use meaningful variable and function names

### Code Structure

```python
# Good example
def calculate_time_difference(
    start_time: str,
    end_time: str,
    timezone: str = "UTC"
) -> dict:
    """
    Calculate the difference between two times.
    
    Args:
        start_time: ISO format time string
        end_time: ISO format time string
        timezone: Timezone for calculation (default: UTC)
    
    Returns:
        Dictionary with time difference details
    """
    # Implementation here
    pass
```

### Documentation

- Add docstrings to all functions and classes
- Update README.md if adding new features
- Add examples to EXAMPLES.md for new functionality
- Update architecture documentation if changing system design

### Commit Messages

Follow the conventional commits format:

```
type(scope): subject

body (optional)

footer (optional)
```

Types:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation changes
- `style`: Code style changes (formatting, etc.)
- `refactor`: Code refactoring
- `test`: Adding or updating tests
- `chore`: Maintenance tasks

Examples:
```
feat(server): add new timezone conversion tool

Add support for converting times between multiple timezones
simultaneously. This includes a new tool 'batch_convert_timezone'
that accepts an array of target timezones.

Closes #123
```

## Testing

### Manual Testing

1. Run the application:
   ```bash
   ./run.sh
   ```

2. Test the client in interactive mode:
   ```bash
   cd client
   source venv/bin/activate
   python client.py --interactive
   ```

3. Test API endpoints:
   ```bash
   # Get bearer token
   export MCPGATEWAY_BEARER_TOKEN=$(python3 -m mcpgateway.utils.create_jwt_token \
     --username admin@example.com --exp 10000 --secret my-test-key)
   
   # Test gateway
   curl -H "Authorization: Bearer $MCPGATEWAY_BEARER_TOKEN" \
     http://localhost:4444/version
   ```

### Docker Testing

```bash
# Build and test
docker-compose up --build

# Run client demo
docker-compose run client python client.py
```

### Kubernetes Testing

```bash
# Deploy to local cluster (minikube, kind, etc.)
kubectl apply -f k8s/

# Wait for pods to be ready
kubectl wait --for=condition=ready pod -l app=gateway -n contextforge --timeout=300s

# Test the deployment
kubectl port-forward -n contextforge svc/gateway 4444:4444
```

## Submitting Changes

### Before Submitting

- [ ] Code follows the style guidelines
- [ ] Documentation is updated
- [ ] All tests pass
- [ ] Commit messages are clear and descriptive
- [ ] Branch is up to date with main

### Pull Request Process

1. Ensure your PR description clearly describes the problem and solution
2. Include the relevant issue number if applicable
3. Update the README.md with details of changes if needed
4. The PR will be merged once you have approval from maintainers

### Review Process

- PRs require at least one approval
- Address all review comments
- Keep the PR focused on a single feature or fix
- Be responsive to feedback

## Areas for Contribution

### High Priority

- Additional MCP server examples
- More comprehensive error handling
- Performance optimizations
- Additional deployment examples (AWS, GCP, Azure)

### Medium Priority

- Additional client language examples (JavaScript, Go, etc.)
- Enhanced monitoring and logging
- Security improvements
- CI/CD pipeline examples

### Documentation

- Video tutorials
- More detailed architecture diagrams
- Troubleshooting guides
- Best practices documentation

## Questions?

If you have questions about contributing, please:
1. Check existing issues and discussions
2. Create a new issue with the "question" label
3. Reach out to the maintainers

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

Thank you for contributing! 🎉