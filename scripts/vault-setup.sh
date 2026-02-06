#!/bin/bash
# ==========================================
# Simple Vault Setup Script
# ==========================================
# Single vault file for DB passwords only
# SSH key is used directly from .ssh/ansible_key
#
# USAGE:
#   export VAULT_PASSWORD="your-password"
#   ./vault-setup.sh init
#   ./vault-setup.sh encrypt

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VAULT_DIR="${SCRIPT_DIR}/../inventories/production/group_vars"
SSH_KEY="${SCRIPT_DIR}/../.ssh/ansible_key"
VAULT_FILE="${VAULT_DIR}/all/vault.yaml"
EXAMPLE_FILE="${VAULT_DIR}/all/vault.yaml.example"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }
log_cmd() { echo -e "${CYAN}[CMD]${NC} $1"; }

usage() {
    cat << EOF
${CYAN}Vault Setup - DB Passwords Only${NC}

SSH key is used directly from .ssh/ansible_key
This vault is for: Database passwords only

Commands:
    init      Copy example to vault.yaml
    edit      Edit vault.yaml
    encrypt   Encrypt vault.yaml
    decrypt   Decrypt vault.yaml
    status    Check if vault.yaml is encrypted

Quick Start:
    ${CYAN}# 1. Fix SSH key permissions${NC}
    chmod 600 .ssh/ansible_key
    
    ${CYAN}# 2. Edit IPs in inventory${NC}
    vim inventories/production/inventory.yaml
    
    ${CYAN}# 3. Setup vault${NC}
    export VAULT_PASSWORD="your-password"
    ./vault-setup.sh init
    ./vault-setup.sh edit      # Edit DB passwords
    ./vault-setup.sh encrypt
    
    ${CYAN}# 4. Deploy${NC}
    ansible-playbook playbooks/site.yaml   # No --vault-password-file needed!
EOF
    exit 1
}

check_vault_password() {
    if [ -z "$VAULT_PASSWORD" ]; then
        log_error "VAULT_PASSWORD not set!"
        log_cmd "export VAULT_PASSWORD=\"your-password\""
        exit 1
    fi
}

is_encrypted() {
    [ -f "$VAULT_FILE" ] && head -1 "$VAULT_FILE" 2>/dev/null | grep -q "^\$ANSIBLE_VAULT"
}

status() {
    echo ""
    if [ ! -f "$VAULT_FILE" ]; then
        log_warn "vault.yaml not found. Run: ./vault-setup.sh init"
    elif is_encrypted; then
        echo -e "  ${GREEN}🔒 ENCRYPTED${NC}   vault.yaml"
    else
        echo -e "  ${YELLOW}🔓 UNENCRYPTED${NC} vault.yaml"
    fi
    echo ""
}

init() {
    log_info "Initializing vault.yaml from example..."
    
    if [ ! -f "$EXAMPLE_FILE" ]; then
        log_error "Example file not found: $EXAMPLE_FILE"
        exit 1
    fi
    
    if [ -f "$VAULT_FILE" ]; then
        log_warn "vault.yaml already exists, skipping copy"
    else
        cp "$EXAMPLE_FILE" "$VAULT_FILE"
        log_info "Created vault.yaml from example"
    fi
    
    # Fix SSH key permissions
    if [ -f "$SSH_KEY" ]; then
        log_info "Setting SSH key permissions..."
        chmod 600 "$SSH_KEY"
        log_info "SSH key permissions set to 600"
    else
        log_warn "SSH key not found at $SSH_KEY"
    fi
    
    echo ""
    log_info "✅ vault.yaml created!"
    echo ""
    log_warn "Next steps:"
    log_cmd "./vault-setup.sh edit    # Edit DB passwords"
    log_cmd "./vault-setup.sh encrypt # Encrypt when ready"
    echo ""
}

edit() {
    if [ ! -f "$VAULT_FILE" ]; then
        log_error "vault.yaml not found. Run: ./vault-setup.sh init"
        exit 1
    fi
    
    if is_encrypted; then
        check_vault_password
        ansible-vault edit "$VAULT_FILE"
    else
        ${EDITOR:-vim} "$VAULT_FILE"
    fi
}

encrypt() {
    check_vault_password
    
    if [ ! -f "$VAULT_FILE" ]; then
        log_error "vault.yaml not found. Run: ./vault-setup.sh init"
        exit 1
    fi
    
    if is_encrypted; then
        log_warn "Already encrypted!"
        return 0
    fi
    
    log_info "Encrypting vault.yaml..."
    ansible-vault encrypt "$VAULT_FILE"
    log_info "✅ Encrypted!"
}

decrypt() {
    check_vault_password
    
    if [ ! -f "$VAULT_FILE" ]; then
        log_error "vault.yaml not found"
        exit 1
    fi
    
    if ! is_encrypted; then
        log_warn "Already decrypted!"
        return 0
    fi
    
    log_warn "Decrypting vault.yaml - secrets will be exposed!"
    read -p "Continue? (yes/no): " confirm
    [ "$confirm" = "yes" ] || { log_info "Cancelled"; exit 0; }
    
    ansible-vault decrypt "$VAULT_FILE"
    log_info "✅ Decrypted!"
}

case "${1:-}" in
    init) init ;;
    edit) edit ;;
    encrypt) encrypt ;;
    decrypt) decrypt ;;
    status) status ;;
    *) usage ;;
esac
