output "namespace" {
  description = "Kubernetes namespace hosting the application."
  value       = module.petclinic.namespace
}

output "gateway_service" {
  description = "LoadBalancer service for the PetClinic API Gateway."
  value       = module.petclinic.gateway_service_name
}
