# ContextForge MCP Gateway - Deployment Guide

This guide covers deploying the ContextForge MCP Gateway demo using Docker and Kubernetes.

## Table of Contents

1. [Docker Deployment](#docker-deployment)
2. [Docker Compose Deployment](#docker-compose-deployment)
3. [Kubernetes Deployment](#kubernetes-deployment)
4. [Production Considerations](#production-considerations)
5. [Monitoring and Logging](#monitoring-and-logging)

---

## Docker Deployment

### Building Images

Build all Docker images:

```bash
# Build Gateway image
docker build -f Dockerfile.gateway -t contextforge-gateway:latest .

# Build MCP Server image
docker build -f Dockerfile.server -t contextforge-mcp-server:latest .

# Build Client image
docker build -f Dockerfile.client -t contextforge-client:latest .
```

### Running Individual Containers

#### 1. Create Network

```bash
docker network create contextforge-network
```

#### 2. Run MCP Server

```bash
docker run -d \
  --name mcp-server \
  --network contextforge-network \
  -p 8003:8003 \
  contextforge-mcp-server:latest
```

#### 3. Run Gateway

```bash
docker run -d \
  --name gateway \
  --network contextforge-network \
  -p 4444:4444 \
  -e MCPGATEWAY_UI_ENABLED=true \
  -e MCPGATEWAY_ADMIN_API_ENABLED=true \
  -e PLATFORM_ADMIN_EMAIL=admin@example.com \
  -e PLATFORM_ADMIN_PASSWORD=changeme \
  -e JWT_SECRET_KEY=my-secret-key \
  contextforge-gateway:latest
```

#### 4. Run Client (Optional)

```bash
# Generate token first
TOKEN=$(docker exec gateway python -m mcpgateway.utils.create_jwt_token \
  --username admin@example.com --exp 10000 --secret my-secret-key 2>/dev/null | tail -1)

# Run client
docker run --rm \
  --name client \
  --network contextforge-network \
  -e GATEWAY_URL=http://gateway:4444 \
  -e MCPGATEWAY_BEARER_TOKEN=$TOKEN \
  contextforge-client:latest
```

### Stopping Containers

```bash
docker stop gateway mcp-server
docker rm gateway mcp-server
docker network rm contextforge-network
```

---

## Docker Compose Deployment

### Quick Start

```bash
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop all services
docker-compose down
```

### With Client Demo

```bash
# Generate token
export MCPGATEWAY_BEARER_TOKEN=$(docker-compose exec gateway \
  python -m mcpgateway.utils.create_jwt_token \
  --username admin@example.com --exp 10000 --secret my-test-key-change-in-production \
  2>/dev/null | tail -1)

# Run client demo
docker-compose --profile demo up client

# Or run interactively
docker-compose run --rm \
  -e CLIENT_MODE=interactive \
  -e MCPGATEWAY_BEARER_TOKEN=$MCPGATEWAY_BEARER_TOKEN \
  client
```

### Accessing Services

- **Gateway Admin UI**: http://localhost:4444
- **Gateway API**: http://localhost:4444/version
- **MCP Server**: http://localhost:8003

### Viewing Logs

```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f gateway
docker-compose logs -f mcp-server

# Last 100 lines
docker-compose logs --tail=100 gateway
```

### Scaling Services

```bash
# Scale gateway to 3 instances
docker-compose up -d --scale gateway=3

# Scale MCP server to 2 instances
docker-compose up -d --scale mcp-server=2
```

### Updating Services

```bash
# Rebuild and restart
docker-compose up -d --build

# Restart specific service
docker-compose restart gateway

# Update and restart
docker-compose pull
docker-compose up -d
```

---

## Kubernetes Deployment

### Prerequisites

- Kubernetes cluster (1.19+)
- kubectl configured
- Docker images pushed to registry (or use local images with Minikube/Kind)

### Quick Deploy

```bash
# Apply all configurations
kubectl apply -f k8s/

# Or apply in order
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/secret.yaml
kubectl apply -f k8s/mcp-server-deployment.yaml
kubectl apply -f k8s/gateway-deployment.yaml
kubectl apply -f k8s/ingress.yaml
kubectl apply -f k8s/hpa.yaml
```

### Step-by-Step Deployment

#### 1. Create Namespace

```bash
kubectl apply -f k8s/namespace.yaml
```

#### 2. Create ConfigMap and Secrets

```bash
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/secret.yaml
```

**Important**: Update secrets for production:

```bash
kubectl create secret generic contextforge-secrets \
  --from-literal=PLATFORM_ADMIN_PASSWORD='your-secure-password' \
  --from-literal=BASIC_AUTH_PASSWORD='your-auth-password' \
  --from-literal=JWT_SECRET_KEY='your-jwt-secret-key-min-32-chars' \
  -n contextforge \
  --dry-run=client -o yaml | kubectl apply -f -
```

#### 3. Deploy MCP Server

```bash
kubectl apply -f k8s/mcp-server-deployment.yaml

# Wait for deployment
kubectl wait --for=condition=available --timeout=300s \
  deployment/mcp-server -n contextforge

# Check status
kubectl get pods -n contextforge -l app=mcp-server
```

#### 4. Deploy Gateway

```bash
kubectl apply -f k8s/gateway-deployment.yaml

# Wait for deployment
kubectl wait --for=condition=available --timeout=300s \
  deployment/contextforge-gateway -n contextforge

# Check status
kubectl get pods -n contextforge -l app=contextforge-gateway
```

#### 5. Configure Ingress (Optional)

```bash
# Install NGINX Ingress Controller (if not already installed)
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.1/deploy/static/provider/cloud/deploy.yaml

# Apply ingress
kubectl apply -f k8s/ingress.yaml

# Get ingress IP
kubectl get ingress -n contextforge
```

#### 6. Enable Auto-scaling (Optional)

```bash
# Ensure metrics-server is installed
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml

# Apply HPA
kubectl apply -f k8s/hpa.yaml

# Check HPA status
kubectl get hpa -n contextforge
```

### Accessing the Application

#### Via LoadBalancer

```bash
# Get external IP
kubectl get svc contextforge-gateway-service -n contextforge

# Access gateway
curl http://<EXTERNAL-IP>/version
```

#### Via Port Forward

```bash
# Forward gateway port
kubectl port-forward -n contextforge \
  svc/contextforge-gateway-service 4444:80

# Access at http://localhost:4444
```

#### Via Ingress

```bash
# Get ingress address
kubectl get ingress -n contextforge

# Access via domain (update /etc/hosts if needed)
curl http://contextforge.example.com/version
```

### Monitoring Deployment

```bash
# Watch pods
kubectl get pods -n contextforge -w

# View logs
kubectl logs -f -n contextforge deployment/contextforge-gateway
kubectl logs -f -n contextforge deployment/mcp-server

# Describe resources
kubectl describe deployment contextforge-gateway -n contextforge
kubectl describe svc contextforge-gateway-service -n contextforge

# Check events
kubectl get events -n contextforge --sort-by='.lastTimestamp'
```

### Scaling

```bash
# Manual scaling
kubectl scale deployment contextforge-gateway --replicas=5 -n contextforge
kubectl scale deployment mcp-server --replicas=3 -n contextforge

# Check HPA status
kubectl get hpa -n contextforge

# Describe HPA
kubectl describe hpa contextforge-gateway-hpa -n contextforge
```

### Updating Deployment

```bash
# Update image
kubectl set image deployment/contextforge-gateway \
  gateway=contextforge-gateway:v2.0 -n contextforge

# Rollout status
kubectl rollout status deployment/contextforge-gateway -n contextforge

# Rollback if needed
kubectl rollout undo deployment/contextforge-gateway -n contextforge

# View rollout history
kubectl rollout history deployment/contextforge-gateway -n contextforge
```

### Cleanup

```bash
# Delete all resources
kubectl delete -f k8s/

# Or delete namespace (removes everything)
kubectl delete namespace contextforge
```

---

## Production Considerations

### Security

#### 1. Secrets Management

```bash
# Use external secret managers
# - AWS Secrets Manager
# - HashiCorp Vault
# - Azure Key Vault
# - Google Secret Manager

# Example with Sealed Secrets
kubectl apply -f https://github.com/bitnami-labs/sealed-secrets/releases/download/v0.24.0/controller.yaml

# Create sealed secret
kubeseal --format=yaml < k8s/secret.yaml > k8s/sealed-secret.yaml
```

#### 2. Network Policies

```yaml
# k8s/network-policy.yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: contextforge-network-policy
  namespace: contextforge
spec:
  podSelector:
    matchLabels:
      app: contextforge-gateway
  policyTypes:
  - Ingress
  - Egress
  ingress:
  - from:
    - podSelector:
        matchLabels:
          app: nginx-ingress
    ports:
    - protocol: TCP
      port: 4444
  egress:
  - to:
    - podSelector:
        matchLabels:
          app: mcp-server
    ports:
    - protocol: TCP
      port: 8003
```

#### 3. Pod Security Standards

```yaml
# k8s/pod-security.yaml
apiVersion: v1
kind: Namespace
metadata:
  name: contextforge
  labels:
    pod-security.kubernetes.io/enforce: restricted
    pod-security.kubernetes.io/audit: restricted
    pod-security.kubernetes.io/warn: restricted
```

### High Availability

#### 1. Pod Disruption Budgets

```yaml
# k8s/pdb.yaml
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: contextforge-gateway-pdb
  namespace: contextforge
spec:
  minAvailable: 2
  selector:
    matchLabels:
      app: contextforge-gateway
---
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: mcp-server-pdb
  namespace: contextforge
spec:
  minAvailable: 1
  selector:
    matchLabels:
      app: mcp-server
```

#### 2. Multi-Zone Deployment

```yaml
# Add to deployment spec
spec:
  template:
    spec:
      affinity:
        podAntiAffinity:
          preferredDuringSchedulingIgnoredDuringExecution:
          - weight: 100
            podAffinityTerm:
              labelSelector:
                matchExpressions:
                - key: app
                  operator: In
                  values:
                  - contextforge-gateway
              topologyKey: topology.kubernetes.io/zone
```

### Resource Management

#### 1. Resource Quotas

```yaml
# k8s/resource-quota.yaml
apiVersion: v1
kind: ResourceQuota
metadata:
  name: contextforge-quota
  namespace: contextforge
spec:
  hard:
    requests.cpu: "10"
    requests.memory: 20Gi
    limits.cpu: "20"
    limits.memory: 40Gi
    pods: "50"
```

#### 2. Limit Ranges

```yaml
# k8s/limit-range.yaml
apiVersion: v1
kind: LimitRange
metadata:
  name: contextforge-limits
  namespace: contextforge
spec:
  limits:
  - max:
      cpu: "2"
      memory: 2Gi
    min:
      cpu: 100m
      memory: 128Mi
    default:
      cpu: 500m
      memory: 512Mi
    defaultRequest:
      cpu: 200m
      memory: 256Mi
    type: Container
```

### Persistence

#### 1. Persistent Volumes

```yaml
# k8s/pvc.yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: gateway-data
  namespace: contextforge
spec:
  accessModes:
    - ReadWriteOnce
  resources:
    requests:
      storage: 10Gi
  storageClassName: standard
```

#### 2. StatefulSet (for stateful components)

```yaml
# For components requiring stable network identity
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: contextforge-gateway
  namespace: contextforge
spec:
  serviceName: contextforge-gateway
  replicas: 3
  # ... rest of spec
  volumeClaimTemplates:
  - metadata:
      name: data
    spec:
      accessModes: [ "ReadWriteOnce" ]
      resources:
        requests:
          storage: 10Gi
```

---

## Monitoring and Logging

### Prometheus Monitoring

```yaml
# k8s/servicemonitor.yaml
apiVersion: monitoring.coreos.com/v1
kind: ServiceMonitor
metadata:
  name: contextforge-gateway
  namespace: contextforge
spec:
  selector:
    matchLabels:
      app: contextforge-gateway
  endpoints:
  - port: http
    interval: 30s
    path: /metrics
```

### Logging with Fluentd

```yaml
# k8s/fluentd-configmap.yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: fluentd-config
  namespace: contextforge
data:
  fluent.conf: |
    <source>
      @type tail
      path /var/log/containers/*contextforge*.log
      pos_file /var/log/fluentd-containers.log.pos
      tag kubernetes.*
      read_from_head true
      <parse>
        @type json
        time_format %Y-%m-%dT%H:%M:%S.%NZ
      </parse>
    </source>
    
    <match kubernetes.**>
      @type elasticsearch
      host elasticsearch.logging.svc.cluster.local
      port 9200
      logstash_format true
      logstash_prefix contextforge
    </match>
```

### Health Checks

```bash
# Check gateway health
kubectl exec -n contextforge deployment/contextforge-gateway -- \
  curl -f http://localhost:4444/version

# Check MCP server health
kubectl exec -n contextforge deployment/mcp-server -- \
  pgrep -f "python.*server.py"
```

---

## Troubleshooting

### Common Issues

#### Pods Not Starting

```bash
# Check pod status
kubectl get pods -n contextforge

# Describe pod
kubectl describe pod <pod-name> -n contextforge

# Check logs
kubectl logs <pod-name> -n contextforge

# Check events
kubectl get events -n contextforge --sort-by='.lastTimestamp'
```

#### Image Pull Errors

```bash
# Check image pull secrets
kubectl get secrets -n contextforge

# Create image pull secret
kubectl create secret docker-registry regcred \
  --docker-server=<your-registry-server> \
  --docker-username=<your-name> \
  --docker-password=<your-password> \
  --docker-email=<your-email> \
  -n contextforge
```

#### Service Not Accessible

```bash
# Check service
kubectl get svc -n contextforge

# Check endpoints
kubectl get endpoints -n contextforge

# Test from within cluster
kubectl run -it --rm debug --image=curlimages/curl --restart=Never -n contextforge -- \
  curl http://contextforge-gateway-service/version
```

---

## Next Steps

- [Architecture Documentation](architecture.md)
- [Architecture Diagrams](ARCHITECTURE_DIAGRAMS.md)
- [Main README](../README.md)
- [Examples](../EXAMPLES.md)