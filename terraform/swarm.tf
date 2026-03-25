# ── Step 1: Initialise the Swarm on the manager ──────────────────────────────
#
# We use a null_resource + local-exec because Terraform has no native primitive
# for "run a command inside a VM".  The provisioner fires once after the
# manager instance exists and is replaced whenever the manager is recreated.
#
# The loop polls until `docker info` succeeds so we don't race against the
# cloud-init package installation.

resource "null_resource" "swarm_init" {
  triggers = {
    manager_name = multipass_instance.manager.name
  }

  depends_on = [multipass_instance.manager]

  provisioner "local-exec" {
    command = <<-EOT
      echo "==> Waiting for Docker to be ready on manager..."
      until multipass exec manager -- docker info > /dev/null 2>&1; do
        echo "    not ready yet – retrying in 3 s..."
        sleep 3
      done

      MANAGER_IP=$(multipass exec manager -- hostname -I | awk '{print $1}')
      echo "==> Initialising Docker Swarm on $MANAGER_IP..."
      multipass exec manager -- docker swarm init --advertise-addr "$MANAGER_IP"
    EOT
  }
}

# ── Step 2: Join each worker to the Swarm ────────────────────────────────────
#
# We re-read the join-token directly from the manager each time so the token
# never has to be stored in Terraform state.

resource "null_resource" "swarm_join" {
  count = var.worker_count

  triggers = {
    worker_name  = multipass_instance.worker[count.index].name
    manager_name = multipass_instance.manager.name
  }

  # All workers must exist and the swarm must be initialised first.
  depends_on = [
    null_resource.swarm_init,
    multipass_instance.worker,
  ]

  provisioner "local-exec" {
    command = <<-EOT
      WORKER="${multipass_instance.worker[count.index].name}"

      echo "==> Waiting for Docker to be ready on $WORKER..."
      until multipass exec "$WORKER" -- docker info > /dev/null 2>&1; do
        echo "    not ready yet – retrying in 3 s..."
        sleep 3
      done

      TOKEN=$(multipass exec manager -- docker swarm join-token worker -q)
      MANAGER_IP=$(multipass exec manager -- hostname -I | awk '{print $1}')

      echo "==> Joining $WORKER to the Swarm at $MANAGER_IP:2377..."
      multipass exec "$WORKER" -- docker swarm join --token "$TOKEN" "$MANAGER_IP:2377"
      echo "==> Done: $WORKER joined."
    EOT
  }
}
