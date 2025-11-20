#!/bin/bash

# Server Sorcery 101 - Reviewer Test Script
# Simple tests for reviewers to verify functionality

set -e

echo "🚀 Server Sorcery 101 - Reviewer Tests"
echo "======================================"
echo ""

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

success() { echo -e "${GREEN}✅${NC} $1"; }
error() { echo -e "${RED}❌${NC} $1"; }
warning() { echo -e "${YELLOW}⚠️${NC} $1"; }
info() { echo -e "${BLUE}ℹ️${NC} $1"; }

# Test 1: Check if Docker is running
echo "🐳 Testing Docker Environment..."
if docker --version > /dev/null 2>&1; then
    success "Docker is installed"
else
    error "Docker is not installed or not running"
    exit 1
fi

# Test 2: Check if project files exist
echo ""
echo "📁 Testing Project Structure..."
if [ -f "docker-compose.yml" ]; then
    success "docker-compose.yml exists"
else
    error "docker-compose.yml not found"
    exit 1
fi

if [ -f "README.md" ]; then
    success "README.md exists"
else
    error "README.md not found"
fi

if [ -d "docs" ]; then
    success "Documentation directory exists"
else
    error "Documentation directory not found"
fi

# Test 3: Start infrastructure
echo ""
echo "🚀 Starting Infrastructure..."
if docker-compose up -d > /dev/null 2>&1; then
    success "Infrastructure started"
else
    error "Failed to start infrastructure"
    exit 1
fi

# Wait for services to start
echo "⏳ Waiting for services to start..."
sleep 30

# Test 4: Check container status
echo ""
echo "🐳 Testing Container Status..."
containers=("app-server" "load-balancer" "web-server-1" "web-server-2" "monitoring" "vpn-server" "fail2ban")

for container in "${containers[@]}"; do
    if docker ps --format '{{.Names}}' | grep -q "^${container}$"; then
        success "${container} is running"
    else
        error "${container} is not running"
    fi
done

# Test 5: Test service accessibility
echo ""
echo "🌐 Testing Service Accessibility..."

# Load Balancer
if curl -s -o /dev/null -w "%{http_code}" http://localhost:8080 | grep -q "200"; then
    success "Load Balancer (Port 8080) is accessible"
else
    error "Load Balancer (Port 8080) is not accessible"
fi

# App Server
if curl -s -o /dev/null -w "%{http_code}" http://localhost:3000 | grep -q "200"; then
    success "App Server (Port 3000) is accessible"
else
    error "App Server (Port 3000) is not accessible"
fi

# Web Servers
if curl -s -o /dev/null -w "%{http_code}" http://localhost:8081 | grep -q "200"; then
    success "Web Server 1 (Port 8081) is accessible"
else
    error "Web Server 1 (Port 8081) is not accessible"
fi

if curl -s -o /dev/null -w "%{http_code}" http://localhost:8082 | grep -q "200"; then
    success "Web Server 2 (Port 8082) is accessible"
else
    error "Web Server 2 (Port 8082) is not accessible"
fi

# Monitoring
if curl -s -o /dev/null -w "%{http_code}" http://localhost:19999 | grep -q "200"; then
    success "Monitoring (Port 19999) is accessible"
else
    error "Monitoring (Port 19999) is not accessible"
fi

# Test 6: Test security features
echo ""
echo "🛡️ Testing Security Features..."

# Fail2Ban
if docker exec fail2ban fail2ban-client status > /dev/null 2>&1; then
    success "Fail2Ban is active"
else
    error "Fail2Ban is not working"
fi

# VPN Server
if docker exec vpn-server wg show > /dev/null 2>&1; then
    success "VPN Server is configured"
else
    error "VPN Server is not configured"
fi

# Security Scanner
if [ -f "logs/security/scan-results.json" ]; then
    success "Security Scanner has generated reports"
else
    warning "Security Scanner reports not found"
fi

# Test 7: Test load balancing
echo ""
echo "⚖️ Testing Load Balancing..."
load_balancer_working=false
for i in {1..3}; do
    if curl -s http://localhost:8080 > /dev/null 2>&1; then
        load_balancer_working=true
        break
    fi
    sleep 2
done

if [ "$load_balancer_working" = true ]; then
    success "Load Balancing is working"
else
    error "Load Balancing is not working"
fi

# Test 8: Test documentation
echo ""
echo "📚 Testing Documentation..."

if [ -f "docs/TESTING_GUIDE.md" ]; then
    success "Testing Guide exists"
else
    error "Testing Guide not found"
fi

if [ -f "docs/REVIEWER_QA.md" ]; then
    success "Reviewer Q&A exists"
else
    error "Reviewer Q&A not found"
fi

if [ -f "docs/DOCKER_CHEAT_SHEET.md" ]; then
    success "Docker Cheat Sheet exists"
else
    error "Docker Cheat Sheet not found"
fi

# Final Results
echo ""
echo "📊 REVIEWER TEST RESULTS"
echo "======================="
echo ""
echo "🌐 Access your services:"
echo "   • Load Balancer: http://localhost:8080"
echo "   • App Server: http://localhost:3000"
echo "   • Web Server 1: http://localhost:8081"
echo "   • Web Server 2: http://localhost:8082"
echo "   • Monitoring: http://localhost:19999"
echo "   • HAProxy Stats: http://localhost:8404/stats (admin/server-sorcery-101)"
echo "   • Fail2Ban: http://localhost:8083"
echo ""
echo "📚 Documentation:"
echo "   • Testing Guide: docs/TESTING_GUIDE.md"
echo "   • Reviewer Q&A: docs/REVIEWER_QA.md"
echo "   • Docker Cheat Sheet: docs/DOCKER_CHEAT_SHEET.md"
echo ""
echo "🎯 If all tests passed, the infrastructure is working correctly!"
echo "   If any tests failed, check the troubleshooting guide."








