# 🐳 Docker & DevOps Cheat Sheet
## Server Sorcery 101 - Complete Reference Guide

---

## 📋 **Quick Reference - Essential Commands**

### **🚀 Starting & Stopping Infrastructure**
```bash
# Start all services
docker-compose up -d

# Stop all services
docker-compose down

# Restart all services
docker-compose restart

# Restart specific service
docker-compose restart app-server
docker-compose restart load-balancer
```

### **📊 Monitoring & Status**
```bash
# Check container status
docker-compose ps

# View all logs
docker-compose logs

# View logs from specific service
docker-compose logs app-server
docker-compose logs load-balancer

# Follow logs in real-time
docker-compose logs -f

# Check resource usage
docker stats

# Check container health
docker-compose ps --format "table {{.Name}}\t{{.Status}}\t{{.Ports}}"
```

---

## 🔧 **Docker Commands Explained**

### **Container Management**
```bash
# List running containers
docker ps

# List all containers (including stopped)
docker ps -a

# Stop a container
docker stop container-name

# Start a container
docker start container-name

# Remove a container
docker rm container-name

# Remove all stopped containers
docker container prune
```

### **Image Management**
```bash
# List images
docker images

# Remove an image
docker rmi image-name

# Remove unused images
docker image prune

# Build an image
docker build -t my-image .

# Pull an image
docker pull nginx:latest
```

### **Volume Management**
```bash
# List volumes
docker volume ls

# Remove unused volumes
docker volume prune

# Inspect a volume
docker volume inspect volume-name
```

### **Network Management**
```bash
# List networks
docker network ls

# Inspect a network
docker network inspect network-name

# Remove unused networks
docker network prune
```

---

## 🏗️ **Docker Compose Commands**

### **Basic Operations**
```bash
# Start services in background
docker-compose up -d

# Start services in foreground (see logs)
docker-compose up

# Stop services
docker-compose down

# Stop and remove volumes
docker-compose down -v

# Restart services
docker-compose restart

# Restart specific service
docker-compose restart service-name
```

### **Building & Rebuilding**
```bash
# Build all services
docker-compose build

# Build specific service
docker-compose build app-server

# Build without cache
docker-compose build --no-cache

# Pull latest images
docker-compose pull
```

### **Scaling Services**
```bash
# Scale web servers to 3 instances
docker-compose up -d --scale web-server-1=3

# Scale multiple services
docker-compose up -d --scale web-server-1=2 --scale web-server-2=2
```

### **Logs & Debugging**
```bash
# View logs from all services
docker-compose logs

# View logs from specific service
docker-compose logs app-server

# Follow logs in real-time
docker-compose logs -f

# View last 50 lines
docker-compose logs --tail=50

# View logs with timestamps
docker-compose logs -t
```

---

## 🌐 **Your Server Sorcery 101 Infrastructure**

### **Service Endpoints**
| Service | URL | Purpose |
|---------|-----|---------|
| **Load Balancer** | http://localhost:8080 | Main entry point |
| **App Server** | http://localhost:3000 | API server |
| **Web Server 1** | http://localhost:8081 | Static content |
| **Web Server 2** | http://localhost:8082 | Static content |
| **Monitoring** | http://localhost:19999 | Netdata dashboard |
| **HAProxy Stats** | http://localhost:8404/stats | Load balancer stats |

### **Container Names & Services**
```bash
# Your containers:
- load-balancer    (HAProxy)
- app-server       (Node.js API)
- web-server-1     (Nginx)
- web-server-2     (Nginx)
- monitoring       (Netdata)
- vpn-server       (WireGuard)
- security-scanner (Trivy)
```

### **Testing Your Infrastructure**
```bash
# Test load balancer
curl http://localhost:8080

# Test API endpoints
curl http://localhost:8080/api/status
curl http://localhost:8080/api/info
curl http://localhost:8080/health

# Test individual services
curl http://localhost:3000/api/status
curl http://localhost:8081/health
curl http://localhost:8082/health

# Test monitoring
curl http://localhost:19999
```

---

## 🔍 **Troubleshooting Commands**

### **When Things Go Wrong**
```bash
# Check container logs
docker-compose logs service-name

# Check container status
docker-compose ps

# Check resource usage
docker stats

# Check network connectivity
docker-compose exec app-server ping load-balancer

# Check if ports are accessible
netstat -tulpn | grep :8080
netstat -tulpn | grep :3000
```

### **Common Issues & Solutions**
```bash
# Container won't start
docker-compose logs service-name

# Port already in use
netstat -tulpn | grep :8080
# Kill process using port: taskkill /PID <PID> /F

# Out of memory
docker stats
# Restart Docker Desktop or close other applications

# Network issues
docker network ls
docker network inspect server-sorcery-101_server-sorcery-network
```

---

## 📊 **Monitoring & Performance**

### **Resource Monitoring**
```bash
# Real-time resource usage
docker stats

# Container resource limits
docker inspect container-name | grep -i memory
docker inspect container-name | grep -i cpu

# Disk usage
docker system df
docker system df -v
```

### **Health Checks**
```bash
# Check health status
docker-compose ps

# Manual health check
curl http://localhost:8080/health
curl http://localhost:3000/health
curl http://localhost:8081/health
```

### **Log Analysis**
```bash
# Search logs for errors
docker-compose logs | grep -i error
docker-compose logs | grep -i warning

# Count log entries
docker-compose logs | wc -l

# Export logs to file
docker-compose logs > infrastructure.log
```

---

## 🧪 **Testing & Validation**

### **Running Test Scripts**
```bash
# Run all tests (if you have Git Bash or WSL)
./scripts/run-tests.sh

# Run specific tests
./scripts/test-network.sh
./scripts/test-security.sh

# In PowerShell (alternative)
bash scripts/run-tests.sh
```

### **Manual Testing**
```bash
# Test load balancing
for i in {1..5}; do curl http://localhost:8080/api/status; done

# Test concurrent requests
curl http://localhost:8080/api/status &
curl http://localhost:8080/api/status &
curl http://localhost:8080/api/status &

# Test health endpoints
curl http://localhost:8080/health
curl http://localhost:3000/health
curl http://localhost:8081/health
curl http://localhost:8082/health
```

---

## 🔒 **Security & Best Practices**

### **Security Commands**
```bash
# Check container security
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  aquasec/trivy image server-sorcery-101-app-server

# Check for vulnerabilities
docker-compose run security-scanner

# View security logs
docker-compose logs security-scanner
```

### **Backup & Recovery**
```bash
# Backup volumes
docker run --rm -v server-sorcery-101_logs-data:/data -v $(pwd):/backup \
  alpine tar czf /backup/logs-backup.tar.gz -C /data .

# Restore volumes
docker run --rm -v server-sorcery-101_logs-data:/data -v $(pwd):/backup \
  alpine tar xzf /backup/logs-backup.tar.gz -C /data
```

---

## 🚀 **Advanced Operations**

### **Development Workflow**
```bash
# Start in development mode
docker-compose up -d

# Make changes to code
# Rebuild and restart
docker-compose build app-server
docker-compose restart app-server

# View changes
docker-compose logs -f app-server
```

### **Production Deployment**
```bash
# Set production environment
export NODE_ENV=production
docker-compose up -d

# Scale services
docker-compose up -d --scale web-server-1=3 --scale web-server-2=3

# Update services
docker-compose pull
docker-compose up -d
```

### **Cleanup Commands**
```bash
# Remove everything (nuclear option)
docker-compose down -v
docker system prune -a

# Remove unused resources
docker system prune
docker volume prune
docker network prune
docker image prune
```

---

## 📚 **Learning Resources**

### **Key Concepts to Understand**
1. **Containers** - Lightweight, isolated environments
2. **Images** - Templates for containers
3. **Volumes** - Persistent data storage
4. **Networks** - Container communication
5. **Services** - Long-running applications
6. **Orchestration** - Managing multiple containers

### **Important Files in Your Project**
```
server-sorcery-101/
├── docker-compose.yml          # Main orchestration file
├── docker/app-server/          # Custom application
├── configs/                    # Configuration files
├── scripts/                     # Test and automation scripts
├── web-content/                # Static web content
└── logs/                       # Application logs
```

### **Web Interfaces to Bookmark**
- **Netdata Dashboard**: http://localhost:19999
- **HAProxy Stats**: http://localhost:8404/stats
- **Main Application**: http://localhost:8080

---

## 🎯 **Daily Workflow**

### **Morning Routine**
```bash
# Check if everything is running
docker-compose ps

# Check resource usage
docker stats

# View recent logs
docker-compose logs --tail=20
```

### **During Development**
```bash
# Make changes to code
# Rebuild affected services
docker-compose build service-name
docker-compose restart service-name

# Test changes
curl http://localhost:8080/api/status
```

### **End of Day**
```bash
# Check everything is healthy
docker-compose ps

# View logs for any issues
docker-compose logs | grep -i error

# Optional: Stop services to save resources
docker-compose down
```

---

## 🆘 **Emergency Commands**

### **When Everything Breaks**
```bash
# Stop everything
docker-compose down

# Remove everything
docker-compose down -v
docker system prune -a

# Start fresh
docker-compose up -d
```

### **Quick Health Check**
```bash
# One-liner to check everything
docker-compose ps && curl -s http://localhost:8080/health && echo "✅ All good!"
```

---

## 💡 **Pro Tips**

1. **Always use `docker-compose ps`** to check status
2. **Use `docker-compose logs -f`** to debug issues
3. **Bookmark http://localhost:19999** for monitoring
4. **Keep this cheat sheet handy** for reference
5. **Practice these commands** to build muscle memory

---

**Remember**: This infrastructure is your learning playground. Experiment, break things, and learn how to fix them! 🚀
