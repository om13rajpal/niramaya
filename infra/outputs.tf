output "elastic_ip" {
  description = "Point the A records for both domains here."
  value       = aws_eip.host.public_ip
}

output "web_url" {
  value = "https://${var.web_domain}"
}

output "admin_url" {
  value = "https://${var.admin_domain}"
}

output "instance_id" {
  value = aws_instance.host.id
}

output "ecr_registry" {
  value = local.registry
}

output "ssm_shell" {
  value = "aws ssm start-session --target ${aws_instance.host.id} --region ${var.region}"
}
