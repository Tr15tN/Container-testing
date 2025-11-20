#!/usr/bin/env bash
set -euo pipefail

echo "🚀 Starting Infrastructure Insight..."
echo ""

# Check if docker is installed
if ! command -v docker >/dev/null 2>&1; then
  echo "❌ Docker is not installed. Please run scripts/install_docker.sh first."
  exit 1
fi

# Check if docker-compose is available
if ! docker compose version >/dev/null 2>&1; then
  echo "❌ Docker Compose plugin is not available."
  exit 1
fi

echo "✅ Docker is installed"
echo ""

# Build and start containers
echo "📦 Building and starting containers..."
docker compose up -d --build

echo ""
echo "⏳ Waiting for services to become healthy..."
sleep 10

# Check container status
echo ""
docker compose ps

echo ""
echo "✅ Infrastructure Insight is running!"
echo ""
echo "📊 Access the application:"
echo "   - Main App (Load Balanced): http://localhost:8080"
echo "   - Web Server 1 (Direct):    http://localhost:8081"
echo "   - Web Server 2 (Direct):    http://localhost:8082"
echo "   - App API:                  http://localhost:3000/api/metrics"
echo "   - HAProxy Stats:            http://localhost:8404/stats"
echo "   - Netdata Monitoring:       http://localhost:19999"
echo ""
echo "🔧 Useful commands:"
echo "   - View logs:       docker compose logs -f"
echo "   - Stop services:   docker compose down"
echo "   - Restart all:     docker compose restart"
echo ""


