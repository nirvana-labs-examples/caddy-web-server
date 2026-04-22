output "caddy_public_ip" {
  description = "Public IP of Caddy server"
  value       = nirvana_compute_vm.caddy.public_ip
}

output "caddy_private_ip" {
  description = "Private IP of Caddy server"
  value       = nirvana_compute_vm.caddy.private_ip
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = nirvana_networking_vpc.caddy.subnet.cidr
}

output "http_url" {
  description = "HTTP URL (redirects to HTTPS)"
  value       = "http://${nirvana_compute_vm.caddy.public_ip}"
}

output "https_url" {
  description = "HTTPS URL"
  value       = "https://${nirvana_compute_vm.caddy.public_ip}"
}
