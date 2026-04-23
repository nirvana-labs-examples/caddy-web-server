<div align="center">
  <a href="https://nirvanalabs.io">
    <img src="https://nirvanalabs.io/brand-kit/logo/nirvana-logo-color-black-text.svg" alt="Nirvana Labs" width="320" />
  </a>

  [Sign Up](https://nirvanalabs.io/sign-up) · [Docs](https://docs.nirvanalabs.io) · [API](https://docs.nirvanalabs.io/api) · [Examples](https://github.com/nirvana-labs-examples) · [Terraform](https://registry.terraform.io/providers/nirvana-labs/nirvana/latest) · [TypeScript SDK](https://www.npmjs.com/package/@nirvana-labs/nirvana) · [Go SDK](https://github.com/Nirvana-Labs/nirvana-go) · [CLI](https://github.com/nirvana-labs/nirvana-cli) · [MCP](https://www.npmjs.com/package/@nirvana-labs/nirvana-mcp)
</div>

---

# Caddy Web Server on Nirvana Labs

Terraform & Ansible example for deploying Caddy with automatic HTTPS as a reverse proxy on Nirvana Labs.

## Architecture

```
+---------------------------------------------------------------------+
|                      Nirvana VPC (10.x.x.x/24)                      |
|                                                                     |
|  +---------------------------------------------------------------+  |
|  |                        Caddy Server                           |  |
|  |                         (Public IP)                           |  |
|  |                                                               |  |
|  |   Internet --> :80/:443 --> Caddy --> :8080                   |  |
|  |                               |                               |  |
|  |                               v                               |  |
|  |                      +----------------+                       |  |
|  |                      |    Upstream    |                       |  |
|  |                      |    Service     |                       |  |
|  |                      +----------------+                       |  |
|  |                                                               |  |
|  |   Features:                                                   |  |
|  |   - Automatic HTTPS (Let's Encrypt)                           |  |
|  |   - HTTP/2 and HTTP/3                                         |  |
|  |   - Auto certificate renewal                                  |  |
|  |   - Security headers                                          |  |
|  +---------------------------------------------------------------+  |
|                                                                     |
+---------------------------------------------------------------------+
```

## How It Works

1. **Terraform** provisions a VPC with firewall rules and a VM
2. **Ansible** installs Caddy and configures it as a reverse proxy
3. **Caddy** automatically obtains and renews TLS certificates
4. **Traffic flows**: Client → Caddy (80/443) → Upstream service (8080)

## Prerequisites

- [Terraform](https://www.terraform.io/downloads.html) >= 1.0
- [Ansible](https://docs.ansible.com/ansible/latest/installation_guide/intro_installation.html) >= 2.9
- [Nirvana Labs API Key](https://console.nirvanalabs.io)
- SSH key pair
- (Optional) A domain name for automatic HTTPS

## Quick Start

### 1. Configure Terraform

```bash
cd terraform

cat > terraform.tfvars << EOF
project_id     = "your-project-id"
ssh_public_key = "ssh-ed25519 AAAA... user@host"
EOF

export NIRVANA_LABS_API_KEY="your-api-key"
```

### 2. Deploy Infrastructure

```bash
terraform init
terraform apply
```

### 3. Generate Ansible Inventory

```bash
cd ..
chmod +x scripts/generate-inventory.sh
./scripts/generate-inventory.sh
```

### 4. Run Ansible Playbook

```bash
cd ansible
ansible-playbook playbook.yml
```

### 5. Test Access

```bash
# Access via HTTP (works immediately)
curl http://<PUBLIC_IP>
```

### 6. Enable Automatic HTTPS (Optional)

1. Point your domain's DNS A record to the server IP
2. Edit `/etc/caddy/Caddyfile` on the server:

```
your-domain.com {
    reverse_proxy localhost:8080
    tls your-email@example.com
}
```

3. Reload Caddy:

```bash
sudo systemctl reload caddy
```

Caddy will automatically obtain a Let's Encrypt certificate!

## Configuration

### Terraform Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `instance_type` | `n1-standard-2` | VM instance type |
| `boot_volume_size` | `64` | Boot volume size in GB |
| `vm_name_prefix` | `caddy` | Prefix for VM names |

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `CADDY_EMAIL` | `admin@example.com` | Email for Let's Encrypt |
| `UPSTREAM_PORT` | `8080` | Upstream service port |

## What Gets Deployed

| Resource | Description |
|----------|-------------|
| VPC | Private network for Caddy |
| VM | Ubuntu 24.04 with Caddy server |
| Firewall Rules | SSH, HTTP, HTTPS |
| Demo Service | Python HTTP server on port 8080 |

## Ports

| Port | Protocol | Service |
|------|----------|---------|
| 22 | TCP | SSH |
| 80 | TCP | HTTP (ACME + redirect) |
| 443 | TCP | HTTPS |
| 8080 | TCP | Upstream service (internal) |

## Caddyfile Examples

### Basic Reverse Proxy

```
example.com {
    reverse_proxy localhost:8080
}
```

### With Load Balancing

```
example.com {
    reverse_proxy localhost:8080 localhost:8081 {
        lb_policy round_robin
    }
}
```

### With Health Checks

```
example.com {
    reverse_proxy localhost:8080 {
        health_uri /health
        health_interval 30s
    }
}
```

### Multiple Sites

```
api.example.com {
    reverse_proxy localhost:3000
}

app.example.com {
    reverse_proxy localhost:8080
}
```

## Cleanup

```bash
cd terraform
terraform destroy
```

## Security Notes

- Caddy automatically redirects HTTP to HTTPS
- TLS certificates are auto-renewed before expiry
- Security headers are pre-configured
- Consider restricting SSH access to specific IPs

## Resources

- [Caddy Documentation](https://caddyserver.com/docs/)
- [Caddyfile Concepts](https://caddyserver.com/docs/caddyfile/concepts)
- [Automatic HTTPS](https://caddyserver.com/docs/automatic-https)
- [Nirvana Labs Documentation](https://docs.nirvanalabs.io)
