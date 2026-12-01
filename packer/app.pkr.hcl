packer {
  required_plugins {
    amazon = {
      source  = "github.com/hashicorp/amazon"
      version = "~> 1.3"
    }
  }
}

variable "subnet_id" {
  type = string
}

variable "app_image" {
  type = string
}

source "amazon-ebs" "app" {
  region        = "eu-central-1"
  instance_type = "t4g.micro"
  ssh_username  = "ubuntu"

  subnet_id                   = var.subnet_id
  associate_public_ip_address = true
  temporary_security_group_source_public_ip = true

  source_ami_filter {
    filters = {
      name                = "ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-arm64-server-*"
      architecture        = "arm64"
      virtualization-type = "hvm"
      root-device-type    = "ebs"
    }

    owners      = ["099720109477"]
    most_recent = true
  }

  ami_name = "terraform-lab-app-{{timestamp}}"
}

build {
  sources = ["source.amazon-ebs.app"]
  provisioner "shell" {
    script = "setup-app.sh"
    environment_vars = [
      "APP_IMAGE=${var.app_image}"
    ]
  }
}
