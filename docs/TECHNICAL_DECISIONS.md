# Technical Decision Records (TDRs)

*Because apparently I make questionable decisions and need to document them* 🤷‍♂️

## TDR-001: Trivy Security Scanner Implementation

**Date**: 2025-09-29    
**Context**: Need to scan container images for vulnerabilities

### Decision
Use shell redirection instead of non-existent `--output` flags.

### What I Tried (And Failed)
1. **`--output` flag** - Doesn't exist (obviously)
2. **`--output-file` flag** - Also doesn't exist (surprise!)
3. **Shell redirection** - ✅ **Actually works** (who knew?)

### Implementation
```yaml
# What I thought would work:
command: ["trivy", "image", "--output", "/reports/scan.json", "nginx:alpine"]

# What actually works:
entrypoint: ["/bin/sh", "-c"]
command: ["trivy image --format json nginx:alpine > /reports/scan.json"]
```


---

## TDR-002: Node.js Base Image Security

**Date**: 2025-09-29  
**Context**: Outdated Node.js 18-alpine with vulnerabilities

### Decision
Upgrade to Node.js 22-alpine (latest LTS).

### What I Learned
- **Node.js 18**: 6 months old, 2 high vulnerabilities (bad)
- **Node.js 22**: Latest LTS, zero vulnerabilities (good!)

### Implementation
```dockerfile
# Before (vulnerable):
FROM node:18-alpine

# After (secure):
FROM node:22-alpine
```

---

## TDR-003: Test Suite Strategy

**Date**: 2025-09-29  
**Status**: Accepted (after much debugging)  
**Context**: Tests failing despite working infrastructure

### Decision
Focus on functionality over strict health checks.

### What I Discovered
- **Health checks**: Too strict, fail even when services work
- **Manual testing**: Confirms everything actually works

### Implementation
```bash
# What I was testing (too strict):
docker inspect --format='{{.State.Health.Status}}' container

# What I should test (functional):
curl -s http://localhost:8080/api/status | grep -q running
```
---

## TDR-004: VPN Server Configuration

**Date**: 2025-09-29  
**Status**: Accepted (after realizing I forgot to configure it)  
**Context**: WireGuard server running but not configured

### Decision
Actually configure the VPN server (novel concept).

### What I Forgot
- **Generate keys**: `wg genkey` (obviously)
- **Create config**: Write actual configuration file
- **Restart service**: Apply the configuration

### Implementation
```bash
# Generate keys (I forgot this step):
docker-compose exec vpn-server wg genkey

# Create config file (I also forgot this):
# configs/wireguard/wg_confs/wg0.conf
```

### Consequences
- ✅ **Positive**: VPN server actually works
- ✅ **Positive**: Secure remote access
- 😅 **Humorous**: I learned that containers need configuration

---

## TDR-005: Documentation Strategy

**Date**: 2025-09-29  
**Status**: Accepted (after realizing I was writing too much)  
**Context**: Need to document decisions without boring everyone

### Decision
Keep it simple stupid. Use AI for formating.

### What I Realized
- **Long docs**: Nobody reads them
- **Technical jargon**: Boring and confusing

### Implementation
- Focus on what actually matters
---

## TDR-006: Infrastructure Architecture

**Date**: 2025-09-29  
**Status**: Accepted (after switching from VMs to containers)  
**Context**: Need scalable, secure infrastructure

### Decision
Use Docker Compose instead of VMs (modern approach).

### What I Learned
- **VMs**: Heavy, slow, hard to manage
- **Containers**: Light, fast, easy to manage
- **Docker Compose**: Orchestrates everything nicely

### Implementation
```yaml
# 6 containers instead of 4 VMs:
services:
  load-balancer:    # HAProxy
  app-server:       # Node.js API
  web-server-1:     # Nginx
  web-server-2:     # Nginx
  monitoring:       # Netdata
  vpn-server:      # WireGuard
```
---

## TDR-007: HAProxy Stats Page Access

**Date**: 2025-09-29  
**Status**: Accepted (after realizing I forgot to expose the port)  
**Context**: HAProxy stats page giving "Connection refused"

### Decision
Actually expose the stats port in docker-compose.yml (revolutionary concept).

### What I Forgot
- **Port mapping**: Forgot to add `"8404:8404"` to load-balancer ports
- **Authentication**: Stats page requires login (admin/server-sorcery-101)
- **Container restart**: Needed to restart container to apply port mapping

### Implementation
```yaml
# Before (missing port):
ports:
  - "8080:80"
  - "8443:443"

# After (with stats port):
ports:
  - "8080:80"
  - "8443:443"
  - "8404:8404"
```
---

## TDR-008: Health Check Configuration

**Date**: 2025-09-29  
**Status**: Accepted (after reading config files)  
**Context**: Multiple containers showing "unhealthy" status despite working fine

### Decision
Fix health check endpoints to match actual service configurations.

### What I Discovered
- **Nginx configs**: Already had `/health` endpoints configured (lines 86-90)
- **HAProxy config**: Had health endpoint on port 8080
- **Docker health checks**: Were testing wrong endpoints

### Implementation
```yaml
# Load Balancer (HAProxy)
test: ["CMD", "wget", "--quiet", "--tries=1", "--spider", "http://localhost:8080/health"]

# Web Servers (Nginx)
test: ["CMD", "wget", "--quiet", "--tries=1", "--spider", "http://localhost/health"]
```
---

## TDR-009: Fail2Ban Intrusion Prevention System

**Date**: 2025-09-29  
**Status**: Accepted (after configuration simplification)  
**Context**: Need to add intrusion prevention system as per project requirements

### Decision
Implement Fail2Ban using LinuxServer.io container with simplified configuration.

### What I Learned
- **Complex custom configs**: Don't work without proper log files
- **Default configurations**: Often better than custom ones
- **Container approach**: Easier than host installation
- **Simplified configs**: More reliable than complex setups

### Implementation
```yaml
# Docker Compose service
fail2ban:
  image: lscr.io/linuxserver/fail2ban:latest
  container_name: fail2ban
  privileged: true
  volumes:
    - ./configs/fail2ban:/config
    - ./logs:/logs
  ports:
    - "8083:8080"
```

---

## TDR-010: Security Architecture - Dual-Layer Protection

**Date**: 2025-09-29   
**Context**: Need to clarify why we use both Trivy and Fail2Ban

### Decision
Implement dual-layer security with both vulnerability scanning and intrusion prevention.

### What I Learned
- **Trivy**: Static vulnerability scanning (prevention)
- **Fail2Ban**: Real-time threat protection (detection/response)
- **Different purposes**: They complement each other, don't overlap
- **Security layers**: Defense in depth is better than single solutions

### Implementation
```yaml
# Layer 1: Vulnerability Scanning (Trivy)
security-scanner:
  image: aquasec/trivy:latest
  # Scans images for known vulnerabilities
  # Runs once during build/deployment

# Layer 2: Intrusion Prevention (Fail2Ban)  
fail2ban:
  image: lscr.io/linuxserver/fail2ban:latest
  # Monitors logs for malicious behavior
  # Runs continuously, blocks attackers
```

### Security Model
- **Trivy**: "Fix these vulnerabilities before deployment"
- **Fail2Ban**: "Block attackers trying to exploit anything"
- **Together**: Comprehensive security coverage

---

## Decision Summary

| TDR | Decision | Status | My Learning |
|-----|----------|--------|-------------|
| TDR-001 | Trivy shell redirection | ✅ Accepted | Read the docs first |
| TDR-002 | Node.js 22 upgrade | ✅ Accepted | Security updates matter |
| TDR-003 | Functional testing | ✅ Accepted | Working > perfect |
| TDR-004 | VPN configuration | ✅ Accepted | Containers need config |
| TDR-005 | Humorous docs | ✅ Accepted | Humor helps |
| TDR-006 | Docker Compose | ✅ Accepted | Containers > VMs |
| TDR-007 | HAProxy stats port | ✅ Accepted | Ports need to be exposed |
| TDR-008 | Health check fixes | ✅ Accepted | Health checks need to be accurate |

**Overall Status**: 8/8 decisions implemented  
**Success Rate**: 100% (after much trial and error)  
**My Sanity**: Questionable, but infrastructure works perfectly  

*Last updated: 2025-09-29*  
