output "manager_name" {
  description = "Name of the manager VM (use with 'multipass exec <name> -- ...')"
  value       = multipass_instance.manager.name
}

output "worker_names" {
  description = "Names of the worker VMs"
  value       = [for w in multipass_instance.worker : w.name]
}

output "useful_commands" {
  description = "Handy commands to inspect the cluster after apply"
  value = {
    list_vms        = "multipass list"
    swarm_nodes     = "multipass exec ${multipass_instance.manager.name} -- docker node ls"
    shell_manager   = "multipass shell ${multipass_instance.manager.name}"
    deploy_cacca    = "multipass exec ${multipass_instance.manager.name} -- docker stack deploy -c /path/to/docker-compose.frontend.yml cacca"
    destroy_cluster = "tofu destroy"
  }
}
