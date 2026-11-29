output "namespace" {
  description = "Namespace containing the PetClinic workloads."
  value       = kubernetes_namespace_v1.petclinic.metadata[0].name
}

output "gateway_service_name" {
  description = "LoadBalancer service exposing the API Gateway."
  value       = kubernetes_service_v1.service["api-gateway"].metadata[0].name
}
