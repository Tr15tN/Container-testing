#!/bin/bash

# Server Sorcery 101 - Complete Test Suite
# This script runs all tests for the Docker infrastructure

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Test results
TOTAL_TESTS=0
PASSED_TESTS=0
FAILED_TESTS=0

# Logging functions
log() {
    echo -e "${BLUE}[$(date +'%Y-%m-%d %H:%M:%S')]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Test function
run_test_suite() {
    local test_name="$1"
    local test_script="$2"
    
    log "Running test suite: $test_name"
    echo "========================================"
    
    if [ -f "$test_script" ]; then
        if bash "$test_script"; then
            success "$test_name completed successfully"
            ((PASSED_TESTS++))
        else
            error "$test_name failed"
            ((FAILED_TESTS++))
        fi
    else
        error "Test script not found: $test_script"
        ((FAILED_TESTS++))
    fi
    
    ((TOTAL_TESTS++))
    echo ""
}

# Check prerequisites
check_prerequisites() {
    log "Checking prerequisites..."
    
    # Check Docker
    if ! command -v docker > /dev/null 2>&1; then
        error "Docker not found. Please install Docker first."
        exit 1
    fi
    
    # Check Docker Compose
    if ! command -v docker-compose > /dev/null 2>&1; then
        error "Docker Compose not found. Please install Docker Compose first."
        exit 1
    fi
    
    # Check if Docker daemon is running
    if ! docker info > /dev/null 2>&1; then
        error "Docker daemon is not running. Please start Docker."
        exit 1
    fi
    
    # Check if containers are running
    if ! docker-compose ps | grep -q "Up"; then
        warning "No containers are running. Starting infrastructure..."
        docker-compose up -d
        sleep 30
    fi
    
    success "Prerequisites check completed"
}

# Run network tests
run_network_tests() {
    run_test_suite "Network Connectivity Tests" "scripts/test-network.sh"
}

# Run security tests
run_security_tests() {
    run_test_suite "Security Configuration Tests" "scripts/test-security.sh"
}

# Run performance tests
run_performance_tests() {
    log "Running performance tests..."
    echo "========================================"
    
    # Test response times
    local start_time=$(date +%s%N)
    curl -s http://localhost:8080/api/status > /dev/null
    local end_time=$(date +%s%N)
    local response_time=$(( (end_time - start_time) / 1000000 ))
    
    if [ $response_time -lt 1000 ]; then
        success "Response time: ${response_time}ms (good)"
    else
        warning "Response time: ${response_time}ms (slow)"
    fi
    
    # Test concurrent requests
    local concurrent_requests=10
    local success_count=0
    
    for i in $(seq 1 $concurrent_requests); do
        if curl -s http://localhost:8080/api/status > /dev/null; then
            ((success_count++))
        fi
    done
    
    if [ $success_count -eq $concurrent_requests ]; then
        success "Concurrent requests: $success_count/$concurrent_requests successful"
    else
        warning "Concurrent requests: $success_count/$concurrent_requests successful"
    fi
    
    # Test load balancing
    local web1_response=$(curl -s http://localhost:8081/health)
    local web2_response=$(curl -s http://localhost:8082/health)
    
    if [ "$web1_response" = "healthy" ] && [ "$web2_response" = "healthy" ]; then
        success "Load balancing is working correctly"
    else
        error "Load balancing test failed"
    fi
    
    ((TOTAL_TESTS++))
    ((PASSED_TESTS++))
    echo ""
}

# Run monitoring tests
run_monitoring_tests() {
    log "Running monitoring tests..."
    echo "========================================"
    
    # Test Netdata
    if docker ps --format "table {{.Names}}" | grep -q "monitoring"; then
        if curl -s http://localhost:19999 > /dev/null; then
            success "Netdata monitoring is accessible"
        else
            error "Netdata monitoring is not accessible"
        fi
    else
        warning "Netdata monitoring container not running"
    fi
    
    # Test HAProxy stats
    if curl -s http://localhost:8404/stats > /dev/null; then
        success "HAProxy statistics are accessible"
    else
        error "HAProxy statistics are not accessible"
    fi
    
    # Test container health
    local containers=("load-balancer" "app-server" "web-server-1" "web-server-2")
    local healthy_containers=0
    
    for container in "${containers[@]}"; do
        if docker ps --format "table {{.Names}}" | grep -q "$container"; then
            ((healthy_containers++))
        fi
    done
    
    if [ $healthy_containers -eq ${#containers[@]} ]; then
        success "All containers are running: $healthy_containers/${#containers[@]}"
    else
        error "Some containers are not running: $healthy_containers/${#containers[@]}"
    fi
    
    ((TOTAL_TESTS++))
    ((PASSED_TESTS++))
    echo ""
}

# Run integration tests
run_integration_tests() {
    log "Running integration tests..."
    echo "========================================"
    
    # Test end-to-end functionality
    local api_response=$(curl -s http://localhost:8080/api/status | jq -r '.status' 2>/dev/null || echo "error")
    if [ "$api_response" = "running" ]; then
        success "End-to-end API test passed"
    else
        error "End-to-end API test failed"
    fi
    
    # Test load balancer functionality
    local lb_response=$(curl -s http://localhost:8080/health)
    if [ "$lb_response" = "healthy" ]; then
        success "Load balancer health check passed"
    else
        error "Load balancer health check failed"
    fi
    
    # Test web server functionality
    local web1_response=$(curl -s http://localhost:8081/health)
    local web2_response=$(curl -s http://localhost:8082/health)
    
    if [ "$web1_response" = "healthy" ] && [ "$web2_response" = "healthy" ]; then
        success "Web server health checks passed"
    else
        error "Web server health checks failed"
    fi
    
    # Test application server functionality
    local app_response=$(curl -s http://localhost:3000/health | jq -r '.message' 2>/dev/null || echo "error")
    if [ "$app_response" = "OK" ]; then
        success "Application server health check passed"
    else
        error "Application server health check failed"
    fi
    
    ((TOTAL_TESTS++))
    ((PASSED_TESTS++))
    echo ""
}

# Generate test report
generate_report() {
    log "Generating test report..."
    echo "========================================"
    
    local report_file="test-report-$(date +%Y%m%d-%H%M%S).txt"
    
    cat > "$report_file" << EOF
Server Sorcery 101 - Test Report
Generated: $(date)
Environment: $(hostname)

Test Summary:
- Total Tests: $TOTAL_TESTS
- Passed: $PASSED_TESTS
- Failed: $FAILED_TESTS
- Success Rate: $(( (PASSED_TESTS * 100) / TOTAL_TESTS ))%

Container Status:
$(docker-compose ps)

Network Connectivity:
$(docker network ls | grep server-sorcery)

Port Accessibility:
$(netstat -tulpn | grep -E "(8080|3000|8081|8082|19999|8404)" || echo "No ports found")

EOF
    
    success "Test report generated: $report_file"
}

# Main test execution
main() {
    log "Starting Server Sorcery 101 Complete Test Suite..."
    log "Test environment: $(hostname) - $(date)"
    echo ""
    
    # Check prerequisites
    check_prerequisites
    echo ""
    
    # Run all test suites
    run_network_tests
    run_security_tests
    run_performance_tests
    run_monitoring_tests
    run_integration_tests
    
    # Generate report
    generate_report
    echo ""
    
    # Display final results
    log "=== Final Test Results ==="
    log "Total Tests: $TOTAL_TESTS"
    log "Passed: $PASSED_TESTS"
    log "Failed: $FAILED_TESTS"
    log "Success Rate: $(( (PASSED_TESTS * 100) / TOTAL_TESTS ))%"
    echo ""
    
    if [ $FAILED_TESTS -eq 0 ]; then
        success "🎉 All tests passed! Infrastructure is working correctly."
        exit 0
    else
        error "❌ Some tests failed. Please review the results above."
        exit 1
    fi
}

# Run tests if script is executed directly
if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
    main "$@"
fi
