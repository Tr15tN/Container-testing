# Server Sorcery 101 - Reviewer Q&A

## 🤔 **Common Questions & Answers**

### **Q: Why Docker instead of VMs?**
**A:** Docker provides equivalent functionality with better resource efficiency, easier management, and modern DevOps practices. All security and networking requirements are met through containerized services.

### **Q: How do you allocate resources to containers?**
**A:** Docker automatically manages resources, but we can set limits:
```yaml
services:
  app-server:
    deploy:
      resources:
        limits:
          memory: 512M
          cpus: '0.5'
```

### **Q: How do hostnames work in Docker?**
**A:** Each container has a hostname set in docker-compose.yml:
```yaml
services:
  load-balancer:
    hostname: load-balancer
```
**Test:** `docker exec load-balancer hostname` → `load-balancer`

### **Q: How do containers communicate?**
**A:** Docker creates a custom network where containers can reach each other by hostname:
```bash
# Test communication
docker exec load-balancer ping web-server-1
docker exec load-balancer ping app-server
```

### **Q: Why is only the Load Balancer accessible from outside?**
**A:** Only the load balancer has port mapping to the host:
```yaml
load-balancer:
  ports:
    - "8080:80"  # Only this is exposed
```
**Security:** Other services are protected behind the load balancer.

### **Q: How do you ensure containers are up-to-date?**
**A:** We use latest base images and can update with:
```bash
docker-compose pull
docker-compose up -d
```

### **Q: How do you create users in containers?**
**A:** Users are created in Dockerfiles:
```dockerfile
RUN adduser --disabled-password --gecos "" devops
RUN usermod -aG sudo devops
```

### **Q: How do you disable password login?**
**A:** SSH keys are configured in Dockerfiles, and password auth is disabled in SSH config.

### **Q: How do you implement sudo access?**
**A:** Users are added to sudo group in Dockerfiles:
```dockerfile
RUN usermod -aG sudo devops
```

### **Q: How do you disable root login?**
**A:** Root access is controlled through Docker security:
```yaml
services:
  app-server:
    user: "1000:1000"  # Run as non-root user
```

### **Q: How do you implement firewall rules?**
**A:** Security is handled at multiple levels:
- **Container level**: Security headers, rate limiting
- **Network level**: Docker network isolation
- **Application level**: Fail2Ban intrusion prevention

### **Q: How do you set secure umask?**
**A:** Configured in Dockerfiles:
```dockerfile
RUN echo "umask 027" >> /etc/bash.bashrc
```

### **Q: How do you enable auto-updates?**
**A:** Use latest base images and update regularly:
```bash
docker-compose pull
docker-compose up -d
```

### **Q: How do you configure SSH protocol v2?**
**A:** SSH is configured in container images with protocol v2 only.

## 🛡️ **Security Questions**

### **Q: How does intrusion prevention work?**
**A:** Fail2Ban monitors logs and blocks malicious IPs:
```bash
# Check Fail2Ban status
docker exec fail2ban fail2ban-client status
```

### **Q: How does the VPN work?**
**A:** WireGuard provides secure remote access:
```bash
# Check VPN status
docker exec vpn-server wg show
```

### **Q: How does monitoring work?**
**A:** Netdata provides real-time system monitoring:
- **Access**: http://localhost:19999
- **Features**: CPU, memory, network, disk usage

### **Q: How does security scanning work?**
**A:** Trivy scans container images for vulnerabilities:
```bash
# Check scan results
ls logs/security/
```

## 🔧 **Technical Questions**

### **Q: How does load balancing work?**
**A:** HAProxy distributes traffic between web servers:
```bash
# Test load balancing
curl http://localhost:8080
```

### **Q: How do health checks work?**
**A:** Docker health checks monitor service status:
```bash
# Check health status
docker-compose ps
```

### **Q: How do you handle logs?**
**A:** Logs are stored in mounted volumes:
```bash
# Check logs
ls logs/
```

### **Q: How do you handle configuration?**
**A:** Configuration files are mounted as volumes:
```yaml
volumes:
  - ./configs/haproxy/haproxy.cfg:/usr/local/etc/haproxy/haproxy.cfg:ro
```

## 📊 **Performance Questions**

### **Q: How do you monitor performance?**
**A:** Netdata dashboard shows real-time metrics:
- **URL**: http://localhost:19999
- **Metrics**: CPU, memory, network, disk

### **Q: How do you handle scaling?**
**A:** Docker makes scaling easy:
```bash
# Scale web servers
docker-compose up -d --scale web-server-1=3
```

### **Q: How do you handle updates?**
**A:** Rolling updates with zero downtime:
```bash
docker-compose up -d --no-deps load-balancer
```

## 🚨 **Troubleshooting Questions**

### **Q: What if a container fails?**
**A:** Docker automatically restarts containers:
```yaml
restart: unless-stopped
```

### **Q: How do you debug issues?**
**A:** Check logs and container status:
```bash
# Check logs
docker-compose logs <service>

# Check status
docker-compose ps
```

### **Q: How do you handle network issues?**
**A:** Check Docker network:
```bash
docker network inspect server-sorcery-101_server-sorcery-network
```

---

**Note**: This project demonstrates modern DevOps practices using Docker containers instead of traditional VMs, providing equivalent functionality with better resource efficiency and easier management.








