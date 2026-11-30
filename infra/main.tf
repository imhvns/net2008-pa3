
terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

# Docker network
resource "docker_network" "pa3_net" {
  name = "pa3-net"
}

# Shared output volume
resource "docker_volume" "pa3_out" {
  name = "pa3-out"
}

# Application image (built by run.sh)
resource "docker_image" "app" {
  name         = "net2008-pa3:1.0"
  keep_locally = true
}

# Report container image
resource "docker_image" "debian" {
  name         = "debian:bookworm-slim"
  keep_locally = true
}

# Application container
resource "docker_container" "pa3_app" {
  name  = "pa3-app"
  image = docker_image.app.image_id

  must_run = false

  command = [
    "/data/access.log",
    "/out"
  ]

  networks_advanced {
    name = docker_network.pa3_net.name
  }

  mounts {
    target    = "/data"
    source    = abspath("${path.module}/../data")
    type      = "bind"
    read_only = true
  }

  mounts {
    target = "/out"
    source = docker_volume.pa3_out.name
    type   = "volume"
  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }

  depends_on = [
    docker_network.pa3_net,
    docker_volume.pa3_out
  ]
}

# Report container
resource "docker_container" "pa3_report" {
  name  = "pa3-report"
  image = docker_image.debian.image_id

  command = ["sleep", "infinity"]

  ports {
    internal = 80
    external = var.report_port
    protocol = "tcp"
  }

  networks_advanced {
    name = docker_network.pa3_net.name
  }

  mounts {
    target = "/out"
    source = docker_volume.pa3_out.name
    type   = "volume"
  }

  labels {
    label = "owner"
    value = var.student_id_last4
  }

  depends_on = [
    docker_network.pa3_net,
    docker_volume.pa3_out
  ]
}
