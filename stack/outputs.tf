output "cluster_name" {
  description = "Register this cluster with the environment's hub ArgoCD (see the argocd-platform repository)."
  value       = module.cluster.cluster_name
}

output "cluster_endpoint" {
  value = module.cluster.cluster_endpoint
}

output "bucket_name" {
  value = module.storage.bucket_name
}

output "queue_url" {
  value = module.queue.queue_url
}

output "database_endpoint" {
  value = module.database.endpoint
}
