# Testing Summary

## Quick Start Testing

```bash
# 1. Start everything
docker compose up -d --build

# 2. Wait for services to be healthy (~30 seconds)
docker compose ps

# 3. Test the application
curl http://localhost:8080/api/metrics | jq .

# 4. Open in browser
# http://localhost:8080
```

That's it! All testing can be done from your local machine using Docker Compose.

**Note**: Use `docker compose` (with space) for Docker Compose v2, not `docker-compose` (with hyphen).

---

## Documentation Files

### Core Documentation (Keep These)
- **README.md** - Main project documentation
- **QUICKSTART.md** - 5-minute setup guide
- **DEPLOYMENT.md** - Multi-VM production deployment
- **PROJECT_SUMMARY.md** - Implementation summary

### Testing Documentation (Keep These)
- **HOW_TO_TEST.md** - Simple testing guide (START HERE!)
- **QUICK_TEST_CHECKLIST.md** - Detailed requirement checklist

### Additional Documentation (Optional)
- **docs/REVIEWER_QA.md** - Q&A for reviewers
- **docs/TECHNICAL_DECISIONS.md** - Technical choices explained
- **docs/TROUBLESHOOTING_LOG.md** - Common issues and solutions
- **docs/DOCKER_CHEAT_SHEET.md** - Docker command reference

### Removed (Redundant)
- ~~CHECKLIST.md~~ - Merged into PROJECT_SUMMARY.md
- ~~REQUIREMENTS_TESTING_GUIDE.md~~ - Replaced with simpler HOW_TO_TEST.md

---

## Testing Workflow

1. **Local Testing** (Single Machine)
   - Use `docker compose up -d --build`
   - Test at http://localhost:8080
   - See `HOW_TO_TEST.md` for details

2. **Production Testing** (Multiple VMs)
   - Follow `DEPLOYMENT.md` guide
   - Deploy to separate VMs
   - Test inter-server communication

---

## Key Testing Commands

```bash
# Check all containers
docker compose ps

# Test metrics endpoint
curl http://localhost:8080/api/metrics | jq .

# Test load balancing
for i in {1..10}; do curl -s http://localhost:8080/health; echo ""; done

# View logs
docker compose logs -f

# Stop everything
docker compose down
```

### Docker Network Naming

Docker Compose prefixes network names with the project name:

```bash
# Use Docker Compose command (recommended)
docker compose network inspect app-net

# Or use full network name
docker network inspect server-sorcery-101_app-net

# Find network name
docker network ls | grep app-net
```

---

**For detailed testing, see `HOW_TO_TEST.md` and `QUICK_TEST_CHECKLIST.md`**

