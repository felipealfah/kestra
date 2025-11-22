variable "do_token" {
  description = "DigitalOcean API token."
  type        = string
  sensitive   = true
}

variable "region" {
  description = "A região da DigitalOcean para criar os recursos."
  type        = string
  default     = "sfo3"
}

variable "droplet_size" {
  description = "O tamanho do Droplet."
  type        = string
  default     = "s-2vcpu-4gb"
}

variable "ssh_key_fingerprint" {
  description = "A fingerprint da sua chave SSH pública cadastrada na DigitalOcean."
  type        = string
}

variable "domain_name" {
  description = "O seu nome de domínio que será usado para o Kestra e o NPM."
  type        = string
}

variable "spaces_access_key" {
  description = "A chave de acesso para o Spaces."
  type        = string
  sensitive   = true
}

variable "spaces_secret_key" {
  description = "A chave secreta para o Spaces."
  type        = string
  sensitive   = true
}