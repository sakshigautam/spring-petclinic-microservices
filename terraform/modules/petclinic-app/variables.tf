variable "namespace" {
  description = "Kubernetes namespace for the PetClinic workloads."
  type        = string
  default     = "petclinic"
}

variable "image_repository" {
  description = "Container registry/repository prefix for the PetClinic images."
  type        = string
  default     = "springcommunity"
}

variable "image_tag" {
  description = "Tag used for all PetClinic service images."
  type        = string
  default     = "4.0.1"
}

variable "replica_counts" {
  description = "Optional per-service replica count overrides."
  type        = map(number)
  default     = {}
}

variable "genai_secret_name" {
  description = "Pre-created Kubernetes Secret name holding optional GenAI provider credentials."
  type        = string
  default     = "petclinic-genai-credentials"
}
