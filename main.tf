provider "aws" {
  region = "us-east-1"
}

terraform {
  backend "s3" {
    bucket         = "msaa-state-bucket"
    key            = "roboshop/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}

# Use the route table ID from your variables
resource "aws_route_table_association" "public" {
  subnet_id      = var.public_subnet_ids[0]
  route_table_id = var.public_route_table_id
}

# The Main EC2 Resource
resource "aws_instance" "ec2" {
  count         = length(local.ec2_instances)
  ami           = "ami-0220d79f3f480ecf5"
  instance_type = "t3.medium"
  
  # References your terraform.tfvars
  subnet_id              = var.public_subnet_ids[0]
  vpc_security_group_ids = [var.security_group_id]
  
  key_name      = "mern-sai"
  user_data     = file("userdata.sh")

  associate_public_ip_address = true

  root_block_device {
    volume_size           = 50
    volume_type           = "gp3"
    delete_on_termination = true
  }

  tags = {
    Name = local.ec2_instances[count.index]
  }
}

# Route53 Setup
data "aws_route53_zone" "public" {
  name         = "saidevops.site"
  private_zone = false
}

resource "aws_route53_record" "app_records" {
  count   = length(local.ec2_instances)
  zone_id = data.aws_route53_zone.public.zone_id

  name = (local.ec2_instances[count.index] == "frontend"
    ? "saidevops.site"
    : "${local.ec2_instances[count.index]}.saidevops.site"
  )
  type = "A"
  ttl  = 299

  records = [
    local.ec2_instances[count.index] == "frontend"
    ? aws_instance.ec2[count.index].public_ip
    : aws_instance.ec2[count.index].private_ip
  ]
}
