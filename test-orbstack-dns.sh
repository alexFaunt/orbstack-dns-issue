#!/bin/bash

set -e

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
log "OrbStack version:"
orbctl version || log "Error: orbctl not found - is OrbStack installed?"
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

exit 0
