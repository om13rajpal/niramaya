data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-${var.ami_arch}"
}

data "aws_caller_identity" "me" {}

resource "aws_eip" "host" {
  domain = "vpc"
  tags   = { Name = "niramaya" }
}

locals {
  registry   = "${data.aws_caller_identity.me.account_id}.dkr.ecr.${var.region}.amazonaws.com"
  param_path = "/niramaya"
}

resource "aws_security_group" "host" {
  name        = "niramaya-host"
  description = "HTTP and HTTPS only. Admin access is through SSM, so no SSH."
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "host" {
  ami                    = data.aws_ssm_parameter.al2023.value
  instance_type          = var.instance_type
  subnet_id              = data.aws_subnets.default.ids[0]
  vpc_security_group_ids = [aws_security_group.host.id]
  iam_instance_profile   = aws_iam_instance_profile.host.name

  root_block_device {
    volume_size = var.root_volume_gb
    volume_type = "gp3"
    encrypted   = true
  }

  metadata_options {
    http_tokens = "required"
  }

  user_data = templatefile("${path.module}/deploy/user_data.sh.tpl", {
    region       = var.region
    registry     = local.registry
    web_domain   = var.web_domain
    admin_domain = var.admin_domain
    acme_email   = var.acme_email
    param_path   = local.param_path
    compose_yml  = file("${path.module}/deploy/docker-compose.yml")
    caddyfile    = file("${path.module}/deploy/Caddyfile")
    deploy_sh    = file("${path.module}/deploy/deploy.sh")
  })
  user_data_replace_on_change = false

  # A newer Amazon Linux image must not replace the live host: the AMI is read from SSM at plan time and moves on its own.
  lifecycle {
    ignore_changes = [ami]
  }

  tags = { Name = "niramaya" }

  depends_on = [aws_ssm_parameter.generated, aws_ssm_parameter.manual]
}

resource "aws_eip_association" "host" {
  instance_id   = aws_instance.host.id
  allocation_id = aws_eip.host.id
}
