terraform {
  required_providers {
    nirvana = {
      source = "nirvana-labs/nirvana"
    }
  }
}

provider "nirvana" {}

# VPC for Caddy
resource "nirvana_networking_vpc" "caddy" {
  name        = var.vpc_name
  region      = var.region
  project_id  = var.project_id
  subnet_name = "${var.vpc_name}-subnet"
  tags        = var.tags
}

# Firewall rule - SSH access
resource "nirvana_networking_firewall_rule" "caddy_ssh" {
  vpc_id              = nirvana_networking_vpc.caddy.id
  name                = "caddy-ssh"
  protocol            = "tcp"
  source_address      = "0.0.0.0/0"
  destination_address = nirvana_networking_vpc.caddy.subnet.cidr
  destination_ports   = ["22"]
  tags                = var.tags
}

# Firewall rule - HTTP (for ACME challenge and redirect)
resource "nirvana_networking_firewall_rule" "caddy_http" {
  vpc_id              = nirvana_networking_vpc.caddy.id
  name                = "caddy-http"
  protocol            = "tcp"
  source_address      = "0.0.0.0/0"
  destination_address = nirvana_networking_vpc.caddy.subnet.cidr
  destination_ports   = ["80"]
  tags                = var.tags
}

# Firewall rule - HTTPS
resource "nirvana_networking_firewall_rule" "caddy_https" {
  vpc_id              = nirvana_networking_vpc.caddy.id
  name                = "caddy-https"
  protocol            = "tcp"
  source_address      = "0.0.0.0/0"
  destination_address = nirvana_networking_vpc.caddy.subnet.cidr
  destination_ports   = ["443"]
  tags                = var.tags
}

# Caddy VM
resource "nirvana_compute_vm" "caddy" {
  name              = "${var.vm_name_prefix}-server"
  project_id        = var.project_id
  region            = var.region
  subnet_id         = nirvana_networking_vpc.caddy.subnet.id
  public_ip_enabled = true
  os_image_name     = var.os_image
  instance_type     = var.instance_type

  boot_volume = {
    size = var.boot_volume_size
    type = "abs"
    tags = var.tags
  }

  ssh_key = {
    public_key = var.ssh_public_key
  }

  tags = var.tags
}
