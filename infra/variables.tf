variable "region" {
  description = "AWS region. Mumbai keeps latency low for India."
  type        = string
  default     = "ap-south-1"
}

variable "instance_type" {
  description = "t3.micro is free tier eligible (1 GB, x86). The host runs only Caddy, api, web, admin and bot: Postgres (Supabase) and Neo4j (Aura) are external. Move to t3.small or t4g.small if memory is tight."
  type        = string
  default     = "t3.micro"
}

variable "ami_arch" {
  description = "x86_64 for t3, arm64 for t4g. Must match the instance type and the images you build."
  type        = string
  default     = "x86_64"
}

variable "root_volume_gb" {
  type    = number
  default = 15
}

variable "web_domain" {
  description = "Doctor app and API host. Point an A record at the Elastic IP."
  type        = string
}

variable "admin_domain" {
  description = "Admin console host. Point an A record at the Elastic IP."
  type        = string
}

variable "acme_email" {
  description = "Email Let's Encrypt uses for certificate notices."
  type        = string
}
