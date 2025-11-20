# Windows Testing Guide

## JSON Parsing Without jq

On Windows, `jq` isn't available by default. Here are alternatives:

### Option 1: Use PowerShell (Built-in)

```powershell
# Get and format JSON
curl http://localhost:8080/api/metrics | ConvertFrom-Json | ConvertTo-Json -Depth 10

# Get specific fields
$json = curl http://localhost:8080/api/metrics | ConvertFrom-Json
$json.hostname
$json.server
$json.memory.usedPercent
$json.cpu.usagePercent
```

### Option 2: Use Python (if installed)

```bash
# Pretty print JSON
curl http://localhost:8080/api/metrics | python -m json.tool

# Get specific field
curl http://localhost:8080/api/metrics | python -c "import sys, json; print(json.load(sys.stdin)['hostname'])"
```

### Option 3: Use Node.js (if installed)

```bash
# Pretty print JSON
curl http://localhost:8080/api/metrics | node -e "console.log(JSON.stringify(JSON.parse(require('fs').readFileSync(0, 'utf-8')), null, 2))"
```

### Option 4: Install jq for Windows

Download from: https://github.com/jqlang/jq/releases

Or use Chocolatey:
```powershell
choco install jq
```

### Option 5: Just Use curl (No Formatting)

```bash
# Just get the raw JSON
curl http://localhost:8080/api/metrics

# Save to file and open in editor
curl http://localhost:8080/api/metrics > metrics.json
notepad metrics.json
```

---

## Quick Test Commands (Windows)

### Test Backend Directly
```bash
curl http://localhost:3000/api/metrics
```

### Test Through Web Server 1
```bash
curl http://localhost:8081/api/metrics
```

### Test Through Web Server 2
```bash
curl http://localhost:8082/api/metrics
```

### Test Through Load Balancer
```bash
curl http://localhost:8080/api/metrics
```

### Test Load Balancing (PowerShell)
```powershell
1..10 | ForEach-Object { curl http://localhost:8080/health }
```

### Test Load Balancing (CMD)
```cmd
for /L %i in (1,1,10) do @curl -s http://localhost:8080/health
```

---

## Browser Testing

The easiest way to test on Windows:

1. **Open browser**: http://localhost:8080
2. **Open Developer Tools**: Press `F12`
3. **Go to Network tab**: See all requests
4. **Check Console tab**: See any JavaScript errors
5. **Test API directly**: Open http://localhost:8080/api/metrics in browser

---

## Verify Containers (Windows)

```bash
# Check all containers
docker ps

# Check specific container
docker ps --filter "name=app-server"

# View logs
docker logs app-server
docker logs web-server-1
docker logs load-balancer

# Check container health
docker ps --format "table {{.Names}}\t{{.Status}}"

# Check network (use Docker Compose command for correct network name)
docker compose network inspect app-net
# Or find the actual network name:
docker network ls | Select-String "app-net"
```

---

## Common Windows Issues

### Port Already in Use
```cmd
netstat -ano | findstr :8080
taskkill /PID <PID> /F
```

### Docker Desktop Not Running
- Start Docker Desktop from Start menu
- Wait for whale icon in system tray

### curl Not Found
- Windows 10/11: `curl` is built-in
- Older Windows: Download from https://curl.se/windows/

### Docker Network Not Found

If you get `network app-net not found`, use:

```powershell
# Use Docker Compose command (recommended)
docker compose network inspect app-net

# Or find the actual network name
docker network ls | Select-String "app-net"
docker network inspect server-sorcery-101_app-net
```

**Why?** Docker Compose prefixes network names with the project directory name.

---

**Tip**: Use the browser for testing - it's the easiest on Windows! 🌐

