# Production Ansible Infrastructure

## Architecture

| Node | Role | IP | Services |
|------|------|----|----------|
| node1 | Load Balancer | 192.168.1.16 | Nginx |
| node2 | App Server | 192.168.1.17 | App1, App2 |
| node3 | App Server | 192.168.1.18 | App3, App4 |
| node4 | Database | 192.168.1.19 | PostgreSQL |
| node5 | Database | 192.168.1.20 | PostgreSQL |
| node6 | Management | 192.168.1.21 | Monitoring |

## Quick Start

```bash
chmod 600 .ssh/ansible_key

vim inventories/production/inventory.yaml

export VAULT_PASSWORD="your-strong-password"
./scripts/vault-setup.sh init
./scripts/vault-setup.sh edit     
./scripts/vault-setup.sh encrypt

head -1 inventories/production/group_vars/all/vault.yaml

ansible-playbook playbooks/site.yaml
```

## Troubleshooting

```bash
head -1 inventories/production/group_vars/all/vault.yaml

echo $VAULT_PASSWORD

ansible-vault view inventories/production/group_vars/all/vault.yaml

ansible -i inventories/production/inventory.yaml all -m debug -a "var=ansible_become_pass"
```

## File Structure

```
inventories/production/
├── inventory.yaml
└── group_vars/
    ├── all/
    │   ├── main.yaml
    │   ├── vault.yaml          # Encrypted
    │   └── vault.yaml.example
    ├── appservers/
    ├── databases/
    └── loadbalancers/
```

## Vault Commands

```bash
./scripts/vault-setup.sh init
./scripts/vault-setup.sh edit
./scripts/vault-setup.sh encrypt
./scripts/vault-setup.sh decrypt
./scripts/vault-setup.sh status
```

## Security

| File | Status |
|------|--------|
| `vault.yaml` | Gitignored |
| `.ssh/ansible_key` | Gitignored (chmod 600) |
