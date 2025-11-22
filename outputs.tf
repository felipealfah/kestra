output "droplet_ip" {
  value       = digitalocean_droplet.kestra_server.ipv4_address
  description = "O endereço IP público do Droplet."
}

output "npm_admin_url" {
  value       = "http://${digitalocean_droplet.kestra_server.ipv4_address}:81"
  description = "URL para acessar a interface de administração do Nginx Proxy Manager."
}

output "database_connection_details" {
  value     = "Host: ${digitalocean_database_cluster.kestra_db.host}, Port: ${digitalocean_database_cluster.kestra_db.port}, User: ${digitalocean_database_cluster.kestra_db.user}"
  sensitive = true
}