terraform {
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.0"
    }
    template = {
      source  = "hashicorp/template"
      version = "2.2.0"
    }
  }
}

provider "digitalocean" {
  token = var.do_token
  spaces_access_id     = var.spaces_access_key
  spaces_secret_key    = var.spaces_secret_key
}

# 1. Agrupa os recursos em um projeto
resource "digitalocean_project" "kestra_project" {
  name        = "Kestra Production"
  description = "Recursos para a aplicação Kestra"
  purpose     = "Web Application"
  environment = "Production"
}

# 2. Cria o Banco de Dados PostgreSQL
resource "digitalocean_database_cluster" "kestra_db" {
  name       = "kestra-db-prod"
  engine     = "pg"
  version    = "15"
  size       = "db-s-1vcpu-1gb"
  region     = var.region
  node_count = 1
}

# 3. Cria o Bucket (Spaces)
resource "digitalocean_spaces_bucket" "kestra_storage" {
  name   = "kestra-storage-${lower(replace(var.domain_name, ".", "-"))}"
  region = var.region
  acl    = "private"
}

# 4. Renderiza o script de inicialização do Droplet
data "template_file" "user_data" {
  template = file("${path.module}/user_data.sh.tpl")

  vars = {
    db_user         = digitalocean_database_cluster.kestra_db.user
    db_password     = digitalocean_database_cluster.kestra_db.password
    db_host         = digitalocean_database_cluster.kestra_db.private_host
    db_port         = digitalocean_database_cluster.kestra_db.port
    db_name         = digitalocean_database_cluster.kestra_db.database
    bucket_name     = digitalocean_spaces_bucket.kestra_storage.name
    bucket_region   = digitalocean_spaces_bucket.kestra_storage.region
    bucket_endpoint = digitalocean_spaces_bucket.kestra_storage.endpoint
    spaces_key      = var.spaces_access_key
    spaces_secret   = var.spaces_secret_key
  }
}

# 5. Cria o Droplet
resource "digitalocean_droplet" "kestra_server" {
  image              = "ubuntu-22-04-x64"
  name               = "kestra-server"
  region             = var.region
  size               = var.droplet_size
  ssh_keys           = [var.ssh_key_fingerprint]
  monitoring         = true
  user_data          = data.template_file.user_data.rendered
}

# 6. Define o Firewall
resource "digitalocean_firewall" "kestra_fw" {
  name = "kestra-firewall"

  droplet_ids = [digitalocean_droplet.kestra_server.id]

  inbound_rule {
    protocol         = "tcp"
    port_range       = "22"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }
  inbound_rule {
    protocol         = "tcp"
    port_range       = "80"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }
  inbound_rule {
    protocol         = "tcp"
    port_range       = "443"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }
  inbound_rule {
    protocol         = "tcp"
    port_range       = "81"
    source_addresses = ["0.0.0.0/0", "::/0"]
  }

  outbound_rule {
    protocol              = "tcp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }
  outbound_rule {
    protocol              = "udp"
    port_range            = "1-65535"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }
  outbound_rule {
    protocol              = "icmp"
    destination_addresses = ["0.0.0.0/0", "::/0"]
  }
}

# 7. Associa todos os recursos ao projeto
resource "digitalocean_project_resources" "kestra_resources" {
  project = digitalocean_project.kestra_project.id
  resources = [
    digitalocean_droplet.kestra_server.urn,
    digitalocean_database_cluster.kestra_db.urn,
    digitalocean_spaces_bucket.kestra_storage.urn,
  ]
}