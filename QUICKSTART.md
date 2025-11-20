# Quick Start Guide ⚡

Get Infrastructure Insight running in **5 minutes**!

---

## Prerequisites Check ✓

```bash
docker --version        # Should be 20.10+
docker compose version  # Should be 2.0+
```

If not installed, run:
```bash
./scripts/install_docker.sh
```

---

## Start the Application

### Option 1: Using Start Script (Recommended)

```bash
chmod +x scripts/start.sh
./scripts/start.sh
```

### Option 2: Manual Start

```bash
docker compose up -d --build
```

Wait ~30 seconds for all services to become healthy.

---

## Access the Application

Open your browser and visit:

**🌐 Main Application**: http://localhost:8080

---

## Quick Test

```bash
# Test load balancing
for i in {1..5}; do curl -s http://localhost:8080/health; echo ""; done

# Get metrics
curl http://localhost:8080/api/metrics | jq

# Run full test suite
chmod +x scripts/test.sh
./scripts/test.sh
```

---

## All Service URLs

| Service | URL | Purpose |
|---------|-----|---------|
| **Main App** | http://localhost:8080 | Load-balanced frontend |
| **Web Server 1** | http://localhost:8081 | Direct access to web1 |
| **Web Server 2** | http://localhost:8082 | Direct access to web2 |
| **API Metrics** | http://localhost:3000/api/metrics | Backend API |
| **HAProxy Stats** | http://localhost:8404/stats | Load balancer stats |
| **Netdata** | http://localhost:19999 | System monitoring |

---

## Common Commands

```bash
# View logs
docker compose logs -f

# Check status
docker compose ps

# Restart a service
docker compose restart web-server-1

# Stop everything
docker compose down

# Stop and remove volumes
docker compose down -v
```

---

## Switch Load Balancing Algorithm

Edit `configs/haproxy/haproxy.cfg`:

**Round Robin (default):**
```haproxy
backend be_web
    balance roundrobin
    server web1 web-server-1:80 check
    server web2 web-server-2:80 check
```

**Weighted (75% to web1, 25% to web2):**
```haproxy
backend be_web
    balance roundrobin
    server web1 web-server-1:80 check weight 3
    server web2 web-server-2:80 check weight 1
```

**Least Connection:**
```haproxy
backend be_web
    balance leastconn
    server web1 web-server-1:80 check
    server web2 web-server-2:80 check
```

Apply changes:
```bash
docker compose restart load-balancer
```

---

## Troubleshooting

### Containers won't start

```bash
# Check logs
docker compose logs

# Rebuild
docker compose down -v
docker compose up -d --build
```

### Port already in use

```bash
# Find what's using the port
sudo lsof -i :8080

# Kill the process or change port in docker-compose.yml
```

### Health checks failing

```bash
# Check individual service
docker compose logs app-server

# Test endpoint manually
curl http://localhost:3000/health
```

---

## Next Steps

- 📖 Read full [README.md](README.md) for detailed documentation
- 🚀 Follow [DEPLOYMENT.md](DEPLOYMENT.md) for multi-VM setup
- 🧪 Run `./scripts/test.sh` to validate everything works
- 📊 Explore HAProxy stats at http://localhost:8404/stats
- 🔍 Monitor system with Netdata at http://localhost:19999

---

## Quick Reference Card

```bash
# Start
./scripts/start.sh

# Test
./scripts/test.sh

# Stop
docker compose down

# Logs
docker compose logs -f

# Status
docker compose ps

# Restart
docker compose restart
```

---

**You're all set! Visit http://localhost:8080 to see your infrastructure in action! 🎉**


