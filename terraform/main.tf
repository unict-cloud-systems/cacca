terraform {
  required_providers {
    multipass = {
      source  = "larstobi/multipass"
      version = "1.4.3"
    }
  }
}

provider "multipass" {
  # Configuration options
}

# ── Manager node ─────────────────────────────────────────────────────────────

resource "multipass_instance" "manager" {
  name      = "manager"
  image     = var.ubuntu_image
  cpus      = var.manager_cpus
  memory    = var.manager_memory
  disk           = var.manager_disk
  cloudinit_file = "${path.module}/cloud-init.yaml"
}

# ── Worker nodes ─────────────────────────────────────────────────────────────
# `count` creates N identical resources named worker1, worker2, …

resource "multipass_instance" "worker" {
  count = var.worker_count

  name      = "worker${count.index + 1}"
  image     = var.ubuntu_image
  cpus      = var.worker_cpus
  memory    = var.worker_memory
  disk           = var.worker_disk
  cloudinit_file = "${path.module}/cloud-init.yaml"
}
