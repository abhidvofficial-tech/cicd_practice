variable "project_name" {
  description = "Prefix used to name the AWS resources."
  type        = string
  default     = "cicd-practice"
}

variable "aws_region" {
  description = "AWS region where the practice infrastructure will be created."
  type        = string
  default     = "us-east-1"
}

variable "cluster_version" {
  description = "A currently supported Amazon EKS Kubernetes version."
  type        = string
  default     = "1.35"
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "Public IPv4 CIDR ranges allowed to reach the EKS API. Supply your own IP as /32."
  type        = list(string)

  validation {
    condition     = length(var.cluster_endpoint_public_access_cidrs) > 0
    error_message = "Set at least one trusted CIDR; do not expose the Kubernetes API to all IPv4 addresses."
  }
}

variable "node_instance_types" {
  description = "EC2 instance types for the EKS managed node group."
  type        = list(string)
  default     = ["t3.medium"]
}

variable "tags" {
  description = "Additional tags applied to created resources."
  type        = map(string)
  default     = {}
}
