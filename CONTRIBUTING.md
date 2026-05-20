# Contributing

## Project Overview

This is a cloud-native 5G observability platform project built for portfolio purposes and real-world telco scenarios.

## Getting Started

1. Review `README.md` for project overview
2. Check `docs/PLAN.md` for implementation roadmap
3. Review `docs/architecture.md` for system design

## Development Workflow

### Branch Strategy

- `main` — production-ready code
- `feature/*` — feature branches for new work
- `docs/*` — documentation updates

### Commit Message Format

```
<type>(<scope>): <subject>

<body>

Fixes #<issue-number>
```

**Types:**
- `feat` — new feature or component
- `fix` — bug fix
- `docs` — documentation changes
- `infra` — infrastructure/IaC changes
- `test` — test additions or fixes
- `chore` — maintenance tasks

**Scopes:**
- `5gc` — 5G core related
- `prometheus` — Prometheus changes
- `grafana` — Grafana changes
- `alertmanager` — Alertmanager changes
- `k8s` — Kubernetes manifests
- `cloud` — cloud infrastructure
- `scripts` — automation scripts

**Examples:**
```
feat(prometheus): configure scraping of 5G core metrics
docs(deployment): add troubleshooting section
infra(k8s): add network policies for namespace isolation
```

## Pull Request Process

1. Create feature branch: `git checkout -b feature/my-feature`
2. Make changes
3. Test locally
4. Commit with clear messages
5. Push and create pull request
6. Request review
7. Merge to main

## Testing

### Local Verification

```bash
# Verify cluster is running
kubectl cluster-info
kubectl get nodes

# Verify namespaces
kubectl get namespaces

# Verify pods
kubectl get pods -A

# Verify services
kubectl get svc -A
```

### Deployment Testing

```bash
# Test Prometheus
kubectl port-forward -n observability svc/prometheus-svc 9090:9090
# Open: http://localhost:9090

# Test Grafana
kubectl port-forward -n observability svc/grafana-svc 3000:3000
# Open: http://localhost:3000 (admin/admin)

# Test Alertmanager
kubectl port-forward -n observability svc/alertmanager-svc 9093:9093
# Open: http://localhost:9093
```

## Code Style

### Kubernetes YAML

- Use 2-space indentation
- Include labels for all resources
- Add comments for non-obvious settings
- Use descriptive names

Example:
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: my-pod
  namespace: observability
  labels:
    app: my-app
    component: core
spec:
  # Container definition...
```

### Shell Scripts

- Use `#!/bin/bash` shebang
- Set `set -e` for error handling
- Include comments for complex logic
- Use meaningful variable names

### Documentation

- Use Markdown formatting
- Include code examples where relevant
- Link to related documentation
- Keep language clear and professional

## Architecture Decisions

Major changes to architecture or technology choices should be:
1. Discussed in an issue first
2. Documented in ADR (Architecture Decision Record) if significant
3. Updated in `docs/architecture.md`

## Phase Progression

The project is organized into phases:
- **Phase 1:** Local MVP deployment
- **Phase 2:** Cloud deployment + multi-cluster
- **Phase 3:** Production enhancements (logs, traces, CI/CD)

Work should follow the sequence in `docs/PLAN.md`.

## Documentation Requirements

For each major feature or change:
1. Update relevant doc files in `docs/`
2. Include in `README.md` if user-facing
3. Add to `PLAN.md` progress tracking
4. Include in commit message if relevant

## Issues & Bugs

- Report issues with clear reproduction steps
- Include environment info (OS, K8s version, etc.)
- Reference related issues
- Propose solutions if possible

## Security

- Never commit secrets or credentials
- Use Kubernetes Secrets for sensitive data
- Document security considerations in PRs
- Follow principle of least privilege

## Performance

- Monitor metrics collection impact
- Document any performance considerations
- Test with realistic data volumes
- Include performance notes in documentation

## Questions?

Refer to:
- `docs/PLAN.md` — overall project plan
- `docs/architecture.md` — system design
- `docs/observability-setup.md` — observability specifics
- `docs/deployment.md` — deployment procedures

---

Happy contributing!
