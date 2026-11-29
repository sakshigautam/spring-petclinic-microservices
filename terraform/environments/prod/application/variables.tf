variable "aws_region" {
  description = "AWS region containing the EKS cluster."
  type        = string
}

variable "cluster_name" {
  description = "Existing EKS cluster name."
  type        = string
  default     = "petclinic-prod"
}

variable "image_repository" {
  description = "Image repository prefix."
  type        = string
  default     = "springcommunity"
}

variable "image_tag" {
  description = "Tag for all PetClinic images."
  type        = string
  default     = "4.0.1"
}

variable "replica_counts" {
  description = "Replica count overrides by service."
  type        = map(number)
  default     = {}
}

variable "genai_secret_name" {
  description = "Name of the optional Kubernetes Secret containing GenAI credentials."
  type        = string
  default     = "petclinic-genai-credentials"
}
