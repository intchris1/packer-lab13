packer {
  required_plugins {
    yandex = {
      source  = "github.com/hashicorp/yandex"
      version = ">= 1.1.2"
    }
    ansible = {
      source  = "github.com/hashicorp/ansible"
      version = ">= 1.1.1"
    }
  }
}

variable "zone" {
  type    = string
  default = "ru-central1-d"
}

variable "subnet_id" {
  type    = string
  default = "fl8etj6kqo1c5cplj2hg"
}

source "yandex" "flask" {
  source_image_family = "ubuntu-2204-lts"
  zone                = var.zone
  subnet_id           = var.subnet_id
  use_ipv4_nat        = true

  ssh_username = "ubuntu"

  platform_id    = "standard-v3"
  instance_cores = 2
  instance_mem_gb = 2
  disk_type      = "network-hdd"
  disk_size_gb   = 10

  image_name        = "flask-nginx-{{timestamp}}"
  image_family      = "flask-nginx"
  image_description = "Ubuntu 22.04 with Flask (Gunicorn+systemd) behind Nginx, built by Packer/Ansible"
}

build {
  sources = ["source.yandex.flask"]

  provisioner "ansible" {
    playbook_file   = "${path.root}/../ansible/provision.yml"
    user            = "ubuntu"
    command         = "/opt/homebrew/bin/ansible-playbook"
    extra_arguments = ["--scp-extra-args=-O"]
  }
}
