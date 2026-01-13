#!/bin/bash

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Helper functions
log() {
    echo -e "$1"
}

run_cmd() {
    eval "$1" > /dev/null 2>&1
}

# Main execution
log "========================================="
log "       OrbStack DNS Test Runner"
log "========================================="
log ""

# Show OrbStack version
log "${YELLOW}OrbStack version:${NC}"
orbctl version || log "${RED}Error: orbctl not found - is OrbStack installed?${NC}"
log ""

# Create nginx LoadBalancer to enable *.k8s.orb.local domain
log "${YELLOW}Setting up nginx LoadBalancer...${NC}"
if ! run_cmd "kubectl apply -f k8s/nginx.yaml"; then
    log "${RED}Failed to create LoadBalancer. Is OrbStack running?${NC}"
    exit 1
fi

log "${YELLOW}Waiting for nginx pod...${NC}"
kubectl wait --for=condition=ready pod -l app=nginx --timeout=60s > /dev/null 2>&1

# Small delay for service to be fully available
sleep 2

SCRIPT="fetch('http://anything.k8s.orb.local').then(r => console.log('COMPLETE:', r.status)).catch(e => console.error('ERROR:', e))"

# Test from host
log ""
log "======== HOST CHECK ========"
node -e "$SCRIPT"
log "======== END HOST CHECK ========"

# Test from container
log ""
log "======== CONTAINER CHECK ========"
docker run --rm node:alpine node -e "$SCRIPT"
log "======== END CONTAINER CHECK ========"

# Cleanup
log ""
log "${YELLOW}Cleaning up resources...${NC}"
run_cmd "kubectl delete -f k8s/nginx.yaml --ignore-not-found=true"
log "${GREEN}Cleanup complete${NC}"
exit 0
