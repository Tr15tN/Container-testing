# How to Test Your Project

For **local testing** (single machine), you just need to:
1. Start everything with `docker compose up`
2. Test the application
3. That's it!

For **production testing** (multiple VMs), follow the DEPLOYMENT.md guide.

---

## 🚀 Local Testing (Single Machine)

### Step 1: Start Everything

```bash
# Make sure you're in the project directory
cd server-sorcery-101

# Start all containers
docker compose up -d --build

# Wait ~30 seconds for services to become healthy
docker compose ps
```

**Expected Output**: All containers should show `Up (healthy)` status.

### Step 2: Test the Application

```bash
# Test the main application (through load balancer)
curl http://localhost:8080/

# Test the metrics API
curl http://localhost:8080/api/metrics | jq .

# Test load balancing (should alternate between servers)
for i in {1..10}; do
  curl -s http://localhost:8080/health
  echo ""
done
```

**Expected**: You should see alternating responses: `OK web-server-1` and `OK web-server-2`

### Step 3: Open in Browser

Open your browser and visit:
- **Main App**: http://localhost:8080
- **HAProxy Stats**: http://localhost:8404/stats
- **Netdata Monitoring**: http://localhost:19999

---

## 📋 Testing Each Requirement

### 1. Documentation
```bash
ls -la README.md DEPLOYMENT.md QUICKSTART.md PROJECT_SUMMARY.md
cat README.md | head -20
```

### 2. Containerization Tools
```bash
docker --version
docker compose version
docker info
```

### 3. Running Containers
```bash
# Show all containers
docker ps

# Show specific containers
docker ps --filter "name=app-server"
docker ps --filter "name=web-server"
docker ps --filter "name=load-balancer"
```

### 4. Backend Container
```bash
# Check if running
docker ps --filter "name=app-server"

# Check logs
docker logs app-server

# Test health endpoint
curl http://localhost:3000/health

# Test metrics endpoint
curl http://localhost:3000/api/metrics | jq .
```

### 5. Frontend Containers
```bash
# Check both web servers
docker ps --filter "name=web-server"

# Test web server 1
curl http://localhost:8081/health
curl http://localhost:8081/

# Test web server 2
curl http://localhost:8082/health
curl http://localhost:8082/
```

### 6. Load Balancer
```bash
# Check load balancer
docker ps --filter "name=load-balancer"

# View configuration
cat configs/haproxy/haproxy.cfg

# Test load balancing (make 10 requests)
for i in {1..10}; do
  echo "Request $i:"
  curl -s http://localhost:8080/health
  echo ""
done

# Check HAProxy stats
curl http://localhost:8404/stats
```

### 7. Metrics Endpoint
```bash
# Test through load balancer
curl http://localhost:8080/api/metrics | jq '{
  hostname: .hostname,
  os: .os,
  server: .server,
  memory: .memory,
  cpu: .cpu
}'

# Verify all required fields are present:
# ✅ hostname
# ✅ os.platform, os.arch, os.release
# ✅ server (identifies responding server)
# ✅ memory.totalBytes, memory.usedBytes, memory.usedPercent
# ✅ cpu.cores, cpu.model, cpu.usagePercent, cpu.loadAverage
```

### 8. Component Communication
```bash
# Test frontend → backend communication
curl http://localhost:8080/api/metrics

# Test direct backend access
curl http://localhost:3000/api/metrics

# Test through each web server
curl http://localhost:8081/api/metrics
curl http://localhost:8082/api/metrics

# All should return the same data structure
```

### 9. Firewall Rules (if on Linux VM)
```bash
# Check UFW status
sudo ufw status verbose

# Should show only necessary ports:
# - 22 (SSH)
# - 8080 (Load balancer)
# - 8404 (HAProxy stats)
# - 8081, 8082 (Web servers - optional)
# - 3000 (App server - optional)
# - 19999 (Netdata - optional)
```

### 10. Container Images
```bash
# List all images
docker images

# Inspect app-server image
docker images | grep app-server
docker inspect <image-id>
```

---

## 🎯 Quick Test Script

Save this as `quick-test.sh`:

```bash
#!/bin/bash
echo "=== Quick Test ==="
echo ""
echo "1. Containers:"
docker compose ps
echo ""
echo "2. Backend Health:"
curl -s http://localhost:3000/health
echo ""
echo "3. Frontend Health:"
curl -s http://localhost:8081/health
curl -s http://localhost:8082/health
echo ""
echo "4. Load Balancer:"
curl -s http://localhost:8080/health
echo ""
echo "5. Metrics:"
curl -s http://localhost:8080/api/metrics | jq -r '.hostname, .server, .memory.usedPercent, .cpu.usagePercent'
echo ""
echo "6. Load Balancing (5 requests):"
for i in {1..5}; do
  curl -s http://localhost:8080/health
  echo ""
done
echo ""
echo "=== Test Complete ==="
```

Make it executable and run:
```bash
chmod +x quick-test.sh
./quick-test.sh
```

---

## 🐛 Troubleshooting

### Docker Network Not Found?

If you get `network app-net not found`, Docker Compose prefixes network names with the project name:

```bash
# Use Docker Compose command (recommended - works with project name)
docker compose network inspect app-net

# Or use the full network name
docker network inspect server-sorcery-101_app-net

# Or find the network name
docker network ls | grep app-net
```

**Why?** Docker Compose creates networks as `<project-name>_<network-name>`. The project name is usually your directory name.

### Containers won't start?
```bash
# Check logs
docker compose logs

# Check specific service
docker compose logs app-server
docker compose logs web-server-1

# Rebuild from scratch
docker compose down -v
docker compose up -d --build
```

### Port already in use?
```bash
# Find what's using the port
sudo lsof -i :8080
# or on Windows
netstat -ano | findstr :8080

# Stop the conflicting service or change port in docker-compose.yml
# Note: Docker Compose v2 uses 'docker compose' (with space), not 'docker-compose'
```

### Can't access application?
```bash
# Verify containers are running
docker compose ps

# Check if ports are mapped correctly
docker compose ps | grep -E "8080|8081|8082|3000"

# Test from inside container
docker compose exec app-server curl http://localhost:3000/health
```

---

## 📝 Testing Checklist

Use `QUICK_TEST_CHECKLIST.md` for a detailed checklist of all requirements.

---

## 🎓 For Reviewers

If you're reviewing this project:

1. **Start the application**: `docker compose up -d --build`
2. **Verify containers**: `docker compose ps` (all should be healthy)
3. **Test load balancing**: Make multiple requests to `http://localhost:8080/health`
4. **Check metrics**: `curl http://localhost:8080/api/metrics | jq`
5. **Review code**: Check `docker/app-server/server.js` and `web-content/index.html`
6. **Check configuration**: Review `configs/haproxy/haproxy.cfg` and `docker-compose.yml`

For detailed testing procedures, see `QUICK_TEST_CHECKLIST.md`.

---

**That's it! Just `docker compose up` and start testing! 🚀**

