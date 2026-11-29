variable "aws_region" {
  description = "AWS region to deploy the production cluster into."
  type        = string
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "prod"
}

variable "cluster_name" {
  description = "EKS cluster name."
  type        = string
  default     = "petclinic-prod"
}

variable "cluster_version" {
  description = "Kubernetes version supported by EKS in the selected region."
  type        = string
  default     = "1.34"
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "Trusted CIDRs allowed to connect to the EKS API."
  type        = list(string)
}

variable "availability_zones" {
  description = "Two availability zones for the environment."
  type        = list(string)
}

variable "vpc_cidr" {
  description = "VPC CIDR."
  type        = string
  default     = "10.40.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs."
  type        = list(string)
  default     = ["10.40.0.0/20", "10.40.16.0/20"]
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDRs."
  type        = list(string)
  default     = ["10.40.32.0/20", "10.40.48.0/20"]
}

variable "single_nat_gateway" {
  description = "Use one NAT gateway to reduce cost, or one per AZ for higher availability."
  type        = bool
  default     = false
}

variable "node_instance_types" {
  description = "Instance types for the EKS managed node group."
  type        = list(string)
  default     = ["m6i.large"]
}

variable "node_min_size" {
  description = "Minimum worker count."
  type        = number
  default     = 3
}

variable "node_max_size" {
  description = "Maximum worker count."
  type        = number
  default     = 6
}

variable "node_desired_size" {
  description = "Initial worker count."
  type        = number
  default     = 3
}
