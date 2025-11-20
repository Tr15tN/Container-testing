# Quick Test Checklist

Use this checklist to quickly validate each requirement. 

**Start here**: See `HOW_TO_TEST.md` for the simple Docker Compose testing workflow.

For detailed testing procedures, see the sections below.

---

## ✅ MANDATORY REQUIREMENTS

### 1. Documentation
- [ ] `README.md` exists with clear objectives and procedures
- [ ] `DEPLOYMENT.md` exists with multi-VM deployment guide
- [ ] Documentation is complete and clear

**Quick Test**: `ls -la README.md DEPLOYMENT.md PROJECT_SUMMARY.md`

---

### 2. Server Configurations
- [ ] Can explain purpose of application server
- [ ] Can explain purpose of web servers
- [ ] Can explain purpose of load balancer

**Quick Test**: `docker ps` and describe each container's role

---

### 3. Containerization Tools
- [ ] Docker installed: `docker --version`
- [ ] Docker Compose installed: `docker compose version`
- [ ] Docker daemon running: `docker info`

**Quick Test**: `docker --version && docker compose version`

---

### 4. Firewall Rules
- [ ] UFW configured: `sudo ufw status verbose` (Linux VMs only)
- [ ] Only necessary ports open (22, 8080, 8404, etc.)
- [ ] No unused ports exposed

**Quick Test (Linux VM)**: `sudo ufw status verbose | grep -E "^22|^8080|^8404"`

**Quick Test (Windows/WSL)**: 
```powershell
# Check Windows Firewall (if needed)
Get-NetFirewallRule | Where-Object {$_.DisplayName -like "*8080*"}
# Or skip - not needed for local Docker testing
```

**Note**: Firewall testing only applies to production Linux VMs, not local Docker/WSL testing

---

### 5. Server Communication
- [ ] All servers can ping each other
- [ ] Port connectivity works (telnet)
- [ ] HTTP requests succeed

**Quick Test (Linux/WSL)**: 
```bash
ping -c 2 <other-server-ip>
curl -I http://<web-server-ip>/health
```

**Quick Test (Windows PowerShell)**: 
```powershell
Test-Connection -Count 2 <other-server-ip>
curl -Method Head http://localhost:8080/health
# Or test container communication:
docker exec app-server ping -c 2 web-server-1
```

---

### 6. Code Quality
- [ ] Backend code is modular and clear
- [ ] Frontend code is organized
- [ ] Error handling present
- [ ] Best practices followed

**Quick Test (Linux/WSL)**: `cat docker/app-server/server.js | head -30`

**Quick Test (Windows PowerShell)**: `Get-Content docker/app-server/server.js -Head 30`

---

### 7. Infrastructure Metrics
- [ ] `/api/metrics` returns hostname
- [ ] Returns OS type (platform, arch, release)
- [ ] Returns responding web server
- [ ] Returns memory usage (total, used, %)
- [ ] Returns CPU info (cores, model, usage, load)

**Quick Test (Linux/WSL)**: 
```bash
curl http://localhost:8080/api/metrics | jq '{hostname, os, server, memory, cpu}'
```

**Quick Test (Windows PowerShell)**: 
```powershell
$json = curl http://localhost:8080/api/metrics | ConvertFrom-Json
$json | Select-Object hostname, os, server, memory, cpu | ConvertTo-Json -Depth 10
# Or just view all:
curl http://localhost:8080/api/metrics | ConvertFrom-Json | ConvertTo-Json -Depth 10
```

---

### 8. Containerization Configuration
- [ ] Dockerfile exists and is valid
- [ ] `docker-compose.yml` orchestrates services
- [ ] Can explain containerization approach

**Quick Test**: 
```bash
docker images
docker inspect app-server
```

---

### 9. Backend/Frontend Separation
- [ ] Backend is separate container
- [ ] Frontend is separate containers
- [ ] Frontend proxies API to backend

**Quick Test (Linux/WSL)**: 
```bash
docker ps --filter "name=app-server"
docker ps --filter "name=web-server"
cat configs/nginx/nginx1.conf | grep proxy_pass
```

**Quick Test (Windows PowerShell)**: 
```powershell
docker ps --filter "name=app-server"
docker ps --filter "name=web-server"
Get-Content configs/nginx/nginx1.conf | Select-String "proxy_pass"
```

---

### 10. Backend Container Deployment
- [ ] Backend container running: `docker ps --filter "name=app-server"`
- [ ] Health check passing
- [ ] Logs show no errors: `docker logs app-server`

**Quick Test (Linux/WSL/Windows)**: 
```bash
docker ps --filter "name=app-server"
curl http://localhost:3000/health
```

---

### 11. Frontend Containers Deployment
- [ ] web-server-1 running
- [ ] web-server-2 running
- [ ] Both serve frontend correctly

**Quick Test (Linux/WSL/Windows)**: 
```bash
docker ps --filter "name=web-server"
curl http://localhost:8081/health
curl http://localhost:8082/health
```

---

### 12. Load Balancer Configuration
- [ ] HAProxy configured with both web servers
- [ ] Load balancing algorithm specified
- [ ] Traffic distributes between servers

**Quick Test (Linux/WSL)**: 
```bash
cat configs/haproxy/haproxy.cfg | grep -A 3 "backend"
for i in {1..10}; do curl -s http://localhost:8080/health; echo ""; done
```

**Quick Test (Windows PowerShell)**: 
```powershell
Get-Content configs/haproxy/haproxy.cfg | Select-String -Pattern "backend" -Context 0,3
1..10 | ForEach-Object { curl -s http://localhost:8080/health; Write-Host "" }
```

---

### 13. Component Communication
- [ ] Frontend can fetch from backend via load balancer
- [ ] All containers on same network
- [ ] No connection errors

**Quick Test (Linux/WSL)**: 
```bash
curl http://localhost:8080/api/metrics | jq .hostname
docker compose network inspect app-net
# Or: docker network inspect server-sorcery-101_app-net
```

**Quick Test (Windows PowerShell)**: 
```powershell
$json = curl http://localhost:8080/api/metrics | ConvertFrom-Json
$json.hostname
docker compose network inspect app-net
# Or: docker network inspect server-sorcery-101_app-net
```

---

### 14. Application Access
- [ ] Application loads through load balancer
- [ ] Metrics display correctly
- [ ] All information is accurate

**Quick Test (Linux/WSL)**: 
```bash
curl http://localhost:8080/ | grep -i "Infrastructure"
curl http://localhost:8080/api/metrics | jq .
```

**Quick Test (Windows PowerShell)**: 
```powershell
curl http://localhost:8080/ | Select-String -Pattern "Infrastructure"
curl http://localhost:8080/api/metrics | ConvertFrom-Json | ConvertTo-Json -Depth 10
# Or just open in browser: http://localhost:8080
```

---

## 🎯 EXTRA REQUIREMENTS

### 15. Backup VM Setup
- [ ] Backup VM exists and accessible
- [ ] Backup scripts present
- [ ] SSH connectivity configured

**Quick Test**: 
```bash
ssh backup-user@backup-vm "ls -la /opt/backups/"
```

---

### 16. Automated Weekly Backups
- [ ] Cron job configured: `crontab -l`
- [ ] Backups include /home, /etc, application data
- [ ] Backup files exist with dates

**Quick Test**: 
```bash
crontab -l | grep backup
ls -lh /backups/*/full-*/
```

---

### 17. Data Restoration
- [ ] Restore script exists and works
- [ ] Can demonstrate restore process

**Quick Test**: 
```bash
ls -la scripts/backup/restore.sh
cat scripts/backup/restore.sh
```

---

### 18. Improved UI/UX
- [ ] Responsive design (test on mobile/tablet/desktop)
- [ ] Modern, attractive interface
- [ ] Smooth animations
- [ ] Good user experience

**Quick Test**: Open http://localhost:8080 in browser and test responsiveness

---

### 19. Load Balancing Algorithms
- [ ] Multiple algorithms implemented in config
- [ ] Can explain differences and use cases
- [ ] Can demonstrate algorithm switching

**Quick Test (Linux/WSL)**: 
```bash
cat configs/haproxy/haproxy.cfg | grep -A 5 "balance"
```

**Quick Test (Windows PowerShell)**: 
```powershell
Get-Content configs/haproxy/haproxy.cfg | Select-String -Pattern "balance" -Context 0,5
```

---

### 20. Additional Features
- [ ] Netdata monitoring: `docker ps --filter "name=netdata"`
- [ ] Security enhancements (non-root user, etc.)
- [ ] Additional documentation
- [ ] Automation scripts

**Quick Test**: 
```bash
docker ps --filter "name=netdata"
docker inspect app-server | grep -i user
ls -la docs/ scripts/
```

---

## 🚀 Quick All-in-One Test

Run this to test everything at once:

```bash
#!/bin/bash
echo "=== Quick Validation Test ==="
echo ""
echo "1. Tools:" && docker --version && docker compose version
echo ""
echo "2. Containers:" && docker ps --format "table {{.Names}}\t{{.Status}}"
echo ""
echo "3. Firewall:" && sudo ufw status | head -5
echo ""
echo "4. Backend:" && curl -s http://localhost:3000/health
echo ""
echo "5. Frontend:" && curl -s http://localhost:8081/health && curl -s http://localhost:8082/health
echo ""
echo "6. Load Balancer:" && curl -s http://localhost:8080/health
echo ""
echo "7. Metrics:" && curl -s http://localhost:8080/api/metrics | jq -r '.hostname, .server, .memory.usedPercent, .cpu.usagePercent'
# Windows PowerShell alternative:
# $json = curl http://localhost:8080/api/metrics | ConvertFrom-Json; Write-Host "$($json.hostname) $($json.server) $($json.memory.usedPercent) $($json.cpu.usagePercent)"
echo ""
echo "8. Load Balancing:" && for i in {1..5}; do curl -s http://localhost:8080/health; echo ""; done
# Windows PowerShell alternative:
# 1..5 | ForEach-Object { curl -s http://localhost:8080/health; Write-Host "" }
echo ""
echo "=== Test Complete ==="
```

---

**Save time by using this checklist, then refer to REQUIREMENTS_TESTING_GUIDE.md for detailed procedures!**


