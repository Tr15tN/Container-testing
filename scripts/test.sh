#!/usr/bin/env bash
set -euo pipefail

echo "🧪 Testing Infrastructure Insight..."
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

pass=0
fail=0

test_endpoint() {
  local name=$1
  local url=$2
  local expected=$3
  
  echo -n "Testing $name... "
  
  if response=$(curl -s -o /dev/null -w "%{http_code}" "$url" 2>/dev/null); then
    if [ "$response" -eq "$expected" ]; then
      echo -e "${GREEN}✓ PASS${NC} (HTTP $response)"
      ((pass++))
    else
      echo -e "${RED}✗ FAIL${NC} (Expected HTTP $expected, got $response)"
      ((fail++))
    fi
  else
    echo -e "${RED}✗ FAIL${NC} (Connection failed)"
    ((fail++))
  fi
}

test_load_balancing() {
  echo -n "Testing load balancing distribution... "
  
  local web1_count=0
  local web2_count=0
  
  for i in {1..10}; do
    response=$(curl -s http://localhost:8080/health 2>/dev/null)
    if [[ "$response" == *"web-server-1"* ]]; then
      ((web1_count++))
    elif [[ "$response" == *"web-server-2"* ]]; then
      ((web2_count++))
    fi
  done
  
  if [ $web1_count -gt 0 ] && [ $web2_count -gt 0 ]; then
    echo -e "${GREEN}✓ PASS${NC} (web1: $web1_count, web2: $web2_count)"
    ((pass++))
  else
    echo -e "${RED}✗ FAIL${NC} (web1: $web1_count, web2: $web2_count - no distribution)"
    ((fail++))
  fi
}

test_metrics_json() {
  echo -n "Testing metrics endpoint returns valid JSON... "
  
  if response=$(curl -s http://localhost:8080/api/metrics 2>/dev/null); then
    if echo "$response" | jq . >/dev/null 2>&1; then
      if echo "$response" | jq -e '.hostname' >/dev/null 2>&1; then
        echo -e "${GREEN}✓ PASS${NC}"
        ((pass++))
      else
        echo -e "${RED}✗ FAIL${NC} (Missing expected fields)"
        ((fail++))
      fi
    else
      echo -e "${RED}✗ FAIL${NC} (Invalid JSON)"
      ((fail++))
    fi
  else
    echo -e "${RED}✗ FAIL${NC} (Connection failed)"
    ((fail++))
  fi
}

echo "=== Container Health ==="
test_endpoint "Load Balancer" "http://localhost:8080/health" 200
test_endpoint "Web Server 1" "http://localhost:8081/health" 200
test_endpoint "Web Server 2" "http://localhost:8082/health" 200
test_endpoint "App Server Health" "http://localhost:3000/health" 200

echo ""
echo "=== API Endpoints ==="
test_endpoint "API Status" "http://localhost:3000/api/status" 200
test_endpoint "API Metrics" "http://localhost:3000/api/metrics" 200
test_endpoint "Load Balanced Metrics" "http://localhost:8080/api/metrics" 200

echo ""
echo "=== Monitoring ==="
test_endpoint "HAProxy Stats" "http://localhost:8404/stats" 200
test_endpoint "Netdata Dashboard" "http://localhost:19999" 200

echo ""
echo "=== Load Balancing ==="
test_load_balancing

echo ""
echo "=== JSON Validation ==="
test_metrics_json

echo ""
echo "=== Docker Containers ==="
echo -n "Checking container status... "
if docker compose ps --format json | jq -e '.[] | select(.Health != "healthy")' >/dev/null 2>&1; then
  echo -e "${YELLOW}⚠ WARNING${NC} (Some containers not healthy)"
else
  echo -e "${GREEN}✓ PASS${NC}"
  ((pass++))
fi

echo ""
echo "================================"
echo "Test Results:"
echo -e "${GREEN}Passed: $pass${NC}"
echo -e "${RED}Failed: $fail${NC}"
echo "================================"

if [ $fail -eq 0 ]; then
  echo -e "${GREEN}All tests passed! ✓${NC}"
  exit 0
else
  echo -e "${RED}Some tests failed. Check the output above.${NC}"
  exit 1
fi


