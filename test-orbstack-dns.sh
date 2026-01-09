#!/bin/bash

set -e

# Colors for output
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Helper functions
log() {
    echo -e "$1"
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

log ""
exit 0
