variable "ubuntu_image" {
  description = "Ubuntu image tag recognised by Multipass (e.g. '24.04', 'lts', '22.04')"
  type        = string
  default     = "24.04"
}

variable "worker_count" {
  description = "Number of Swarm worker nodes to create"
  type        = number
  default     = 2
}

# ── Manager ─────────────────────────────────────────────────────────────────

variable "manager_cpus" {
  description = "vCPUs allocated to the manager node"
  type        = number
  default     = 1
}

variable "manager_memory" {
  description = "RAM allocated to the manager node (e.g. '2G')"
  type        = string
  default     = "1G"
}

variable "manager_disk" {
  description = "Disk size for the manager node (e.g. '10G')"
  type        = string
  default     = "5G"
}

# ── Workers ──────────────────────────────────────────────────────────────────

variable "worker_cpus" {
  description = "vCPUs allocated to each worker node"
  type        = number
  default     = 1
}

variable "worker_memory" {
  description = "RAM allocated to each worker node (e.g. '1G')"
  type        = string
  default     = "1G"
}

variable "worker_disk" {
  description = "Disk size for each worker node (e.g. '10G')"
  type        = string
  default     = "5G"
}
