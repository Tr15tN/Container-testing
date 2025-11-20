#!/bin/bash

# Server Sorcery 101 - Final Infrastructure Validation
# This script validates that all services are working correctly

set +e  # Don't exit on errors, we want to see all results

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Counters
TESTS_RUN=0
TESTS_PASSED=0
TESTS_FAILED=0

log() { echo -e "${BLUE}[$(date '+%H:%M:%S')]${NC} $1"; }
success() { echo -e "${GREEN}✅${NC} $1"; ((TESTS_PASSED++)); }
error() { echo -e "${RED}❌${NC} $1"; ((TESTS_FAILED++)); }
warning() { echo -e "${YELLOW}⚠️${NC} $1"; }

test_functionality() {
    local test_name="$1"
    local test_command="$2"
    local expected_result="$3"
    
    log "Testing: $test_name"
    ((TESTS_RUN++))
    
    if eval "$test_command" > /dev/null 2>&1; then
        if [ "$expected_result" = "success" ]; then
            success "$test_name"
            return 0
        else
            error "$test_name (unexpected success)"
            return 1
        fi
    else
        if [ "$expected_result" = "fail" ]; then
            success "$test_name"
            return 0
        else
            error "$test_name (unexpected failure)"
            return 1
        fi
    fi
}

echo "🚀 Server Sorcery 101 - Final Infrastructure Validation"
echo "========================================================"
log "Starting validation at $(date)"

# Test 1: Core Services Accessibility
echo ""
echo "📡 Testing Core Services..."
test_functionality "Load Balancer (Port 8080)" "curl -s --connect-timeout 5 http://localhost:8080" "success"
test_functionality "App Server (Port 3000)" "curl -s --connect-timeout 5 http://localhost:3000/health" "success"
test_functionality "Web Server 1 (Port 8081)" "curl -s --connect-timeout 5 http://localhost:8081" "success"
test_functionality "Web Server 2 (Port 8082)" "curl -s --connect-timeout 5 http://localhost:8082" "success"
test_functionality "Monitoring (Port 19999)" "curl -s --connect-timeout 5 http://localhost:19999" "success"

# Test 2: API Functionality
echo ""
echo "🔌 Testing API Endpoints..."
test_functionality "Load Balancer API" "curl -s --connect-timeout 5 http://localhost:8080/api/status | grep -q running" "success"
test_functionality "Direct App API" "curl -s --connect-timeout 5 http://localhost:3000/api/status | grep -q running" "success"

# Test 3: Container Status
echo ""
echo "🐳 Testing Container Status..."
test_functionality "App Server Container" "docker ps --format '{{.Names}}' | grep -q app-server" "success"
test_functionality "Load Balancer Container" "docker ps --format '{{.Names}}' | grep -q load-balancer" "success"
test_functionality "Web Server 1 Container" "docker ps --format '{{.Names}}' | grep -q web-server-1" "success"
test_functionality "Web Server 2 Container" "docker ps --format '{{.Names}}' | grep -q web-server-2" "success"
test_functionality "Monitoring Container" "docker ps --format '{{.Names}}' | grep -q monitoring" "success"
test_functionality "VPN Server Container" "docker ps --format '{{.Names}}' | grep -q vpn-server" "success"

# Test 4: Security Features
echo ""
echo "🔒 Testing Security Features..."
test_functionality "Security Headers" "curl -s -I http://localhost:8080 | grep -qi 'x-frame-options\|x-content-type-options'" "success"
test_functionality "Security Scanner" "test -f logs/security/scan-results.json" "success"

# Test 5: Load Balancing
echo ""
echo "⚖️ Testing Load Balancing..."
local load_test_passes=0
for i in {1..3}; do
    if curl -s --connect-timeout 5 http://localhost:8080/api/status | grep -q running; then
        ((load_test_passes++))
    fi
    sleep 1
done

if [ $load_test_passes -gt 0 ]; then
    success "Load Balancing ($load_test_passes/3 requests successful)"
    ((TESTS_PASSED++))
else
    error "Load Balancing (0/3 requests successful)"
    ((TESTS_FAILED++))
fi
((TESTS_RUN++))

# Test 6: VPN Server
echo ""
echo "🌐 Testing VPN Server..."
test_functionality "VPN Configuration" "test -f configs/wireguard/wg_confs/wg0.conf" "success"
test_functionality "VPN Server Running" "docker ps --format '{{.Names}}' | grep -q vpn-server" "success"

# Test 7: Fail2Ban Intrusion Prevention
echo ""
echo "🛡️ Testing Fail2Ban Intrusion Prevention..."
test_functionality "Fail2Ban Service" "docker exec fail2ban fail2ban-client status" "success"
test_functionality "Fail2Ban Configuration" "docker exec fail2ban test -f /etc/fail2ban/jail.d/jail.local" "success"
test_functionality "Fail2Ban Container" "docker ps --format '{{.Names}}' | grep -q fail2ban" "success"

# Final Results
echo ""
echo "📊 VALIDATION RESULTS"
echo "===================="
log "Tests run: $TESTS_RUN"
success "Tests passed: $TESTS_PASSED"
if [ $TESTS_FAILED -gt 0 ]; then
    error "Tests failed: $TESTS_FAILED"
else
    success "Tests failed: $TESTS_FAILED"
fi

# Calculate success rate
local success_rate=$((TESTS_PASSED * 100 / TESTS_RUN))
echo ""
echo "🎯 Success Rate: $success_rate%"

if [ $TESTS_FAILED -eq 0 ]; then
    echo ""
    echo "🎉 ALL TESTS PASSED! Infrastructure is fully operational!"
    echo ""
    echo "🌐 Access your services:"
    echo "   • Load Balancer: http://localhost:8080"
    echo "   • App Server: http://localhost:3000"
    echo "   • Web Server 1: http://localhost:8081"
    echo "   • Web Server 2: http://localhost:8082"
    echo "   • Monitoring: http://localhost:19999"
    echo "   • VPN Server: Port 51820 (WireGuard)"
    echo "   • Fail2Ban: Port 8083 (Intrusion Prevention)"
    echo ""
    echo "📚 Documentation:"
    echo "   • Docker Cheat Sheet: docs/DOCKER_CHEAT_SHEET.md"
    echo "   • Troubleshooting: docs/TROUBLESHOOTING_LOG.md"
    echo "   • Technical Decisions: docs/TECHNICAL_DECISIONS.md"
    exit 0
else
    echo ""
    echo "⚠️ Some tests failed. Check the output above for details."
    exit 1
fi
