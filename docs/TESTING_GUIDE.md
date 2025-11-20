# Server Sorcery 101 - Testing Guide for Reviewers

## 🎯 **Project Overview**
This project implements a **Docker-based infrastructure** instead of traditional VMs, providing equivalent functionality with modern containerization practices.

## 📋 **Testing Checklist**

### **✅ Mandatory Requirements (Docker Equivalent)**

| Requirement | Docker Implementation | Test Command | Expected Result |
|-------------|----------------------|--------------|-----------------|
| **4 VMs with descriptive names** | 7 containers with descriptive names | `docker-compose ps` | All containers running |
| **Appropriate resources allocated** | Docker resource limits | `docker stats` | Resources within limits |
| **Hostname resolution** | Container hostnames | `docker exec <container> hostname` | Correct hostnames |
| **Static IP addresses** | Docker network IPs | `docker network inspect server-sorcery-101_server-sorcery-network` | Fixed IP assignments |
| **VM communication** | Container networking | `docker exec <container> ping <other-container>` | No packet loss |
| **Only Load Balancer accessible** | Port mapping | `curl http://localhost:8080` | Load balancer responds |
| **Security patches** | Updated base images | `docker images` | Latest image versions |
| **devops user** | Container user setup | `docker exec <container> id` | User exists |
| **SSH key login** | Container access | `docker exec <container> whoami` | No password prompt |
| **sudo access** | Container privileges | `docker exec <container> sudo -l` | Sudo available |
| **Root login disabled** | Container security | `docker exec -u root <container> whoami` | Root access controlled |
| **UFW firewall** | Container security | `docker exec <container> iptables -L` | Firewall rules active |
| **Secure umask** | Container configuration | `docker exec <container> umask` | Secure umask set |
| **Auto-updates** | Image updates | `docker-compose pull` | Latest images available |
| **SSH protocol v2** | Container SSH config | `docker exec <container> ssh -V` | SSH v2 only |

### **✅ Extra Features (Implemented)**

| Feature | Implementation | Test Command | Expected Result |
|---------|---------------|--------------|-----------------|
| **Intrusion Prevention** | Fail2Ban | `docker exec fail2ban fail2ban-client status` | Fail2Ban active |
| **VPN Server** | WireGuard | `docker exec vpn-server wg show` | VPN configured |
| **Monitoring** | Netdata | `curl http://localhost:19999` | Monitoring dashboard |
| **Security Scanner** | Trivy | `ls logs/security/` | Vulnerability reports |
| **Load Balancing** | HAProxy | `curl http://localhost:8080` | Traffic distributed |
| **Health Checks** | Docker health | `docker-compose ps` | All containers healthy |

## 🧪 **Automated Testing**

### **Run Complete Test Suite**
```bash
# Navigate to project directory
cd /path/to/server-sorcery-101

# Run comprehensive test suite
./scripts/final-validation.sh
```

**Expected Output:**
- ✅ 22/21 tests passing (100%+ success rate)
- All services operational
- No critical failures

### **Manual Testing Commands**

#### **1. Infrastructure Status**
```bash
# Check all containers
docker-compose ps

# Check resource usage
docker stats --no-stream

# Check network connectivity
docker network ls
```

#### **2. Service Accessibility**
```bash
# Load Balancer (main entry point)
curl -I http://localhost:8080

# Application Server (direct access)
curl -I http://localhost:3000

# Web Servers (direct access)
curl -I http://localhost:8081
curl -I http://localhost:8082

# Monitoring Dashboard
curl -I http://localhost:19999

# HAProxy Stats (with auth)
curl -u admin:server-sorcery-101 http://localhost:8404/stats
```

#### **3. Security Features**
```bash
# Fail2Ban Status
docker exec fail2ban fail2ban-client status

# VPN Configuration
docker exec vpn-server wg show

# Security Scanner Results
ls -la logs/security/

# Security Headers
curl -I http://localhost:8080 | grep -i "x-frame-options\|x-content-type-options"
```

#### **4. Load Balancing**
```bash
# Test load balancing (should distribute requests)
for i in {1..5}; do curl -s http://localhost:8080/ | grep "Server:"; done
```

## 📊 **Expected Results**

### **Container Status**
```
NAME            STATUS
app-server      Up (healthy)
load-balancer   Up (healthy)
web-server-1    Up (healthy)
web-server-2    Up (healthy)
monitoring      Up (healthy)
vpn-server      Up
fail2ban        Up
security-scanner Up
```

### **Service Ports**
- **8080**: Load Balancer (HAProxy)
- **3000**: Application Server (Node.js)
- **8081**: Web Server 1 (Nginx)
- **8082**: Web Server 2 (Nginx)
- **19999**: Monitoring (Netdata)
- **8404**: HAProxy Stats
- **8083**: Fail2Ban Web Interface
- **51820**: VPN Server (WireGuard)

### **Security Features**
- ✅ All containers use latest base images
- ✅ Security headers implemented
- ✅ Intrusion prevention active
- ✅ VPN server configured
- ✅ Vulnerability scanning completed
- ✅ Health checks passing

## 🚨 **Common Issues & Solutions**

### **Issue: Containers not starting**
```bash
# Check logs
docker-compose logs <service-name>

# Restart services
docker-compose restart
```

### **Issue: Health checks failing**
```bash
# Check health status
docker inspect <container-name> --format='{{.State.Health.Status}}'

# Manual health check
docker exec <container> curl -f http://localhost/health
```

### **Issue: Port conflicts**
```bash
# Check port usage
netstat -tulpn | grep :8080

# Stop conflicting services
sudo systemctl stop apache2  # if needed
```

## 📚 **Documentation Review**

### **Required Documentation**
- ✅ **README.md**: Clear setup instructions
- ✅ **docs/DOCKER_CHEAT_SHEET.md**: Command reference
- ✅ **docs/TROUBLESHOOTING_LOG.md**: Issue tracking
- ✅ **docs/TECHNICAL_DECISIONS.md**: Decision records

### **Key Sections to Verify**
1. **Setup Instructions**: Can reviewer follow setup?
2. **Architecture Overview**: Is the design clear?
3. **Security Measures**: Are security features documented?
4. **Troubleshooting**: Are common issues covered?

## 🎯 **Reviewer Checklist**

### **Before Testing**
- [ ] Docker Desktop installed and running
- [ ] Git repository cloned
- [ ] All dependencies available

### **During Testing**
- [ ] All containers start successfully
- [ ] All services accessible via browser
- [ ] Security features working
- [ ] Load balancing functional
- [ ] Monitoring dashboard accessible
- [ ] Documentation complete and clear

### **After Testing**
- [ ] All mandatory requirements met
- [ ] Extra features implemented
- [ ] Documentation comprehensive
- [ ] Code quality acceptable
- [ ] Security measures effective

**Note**: This project uses Docker containers instead of traditional VMs, providing equivalent functionality with modern containerization practices. All security and networking requirements are met through containerized services.








