variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
  default     = "project-cluster"
}

variable "subnet_ids" {
  description = "Subnets the EKS cluster and node group will use"
  type        = list(string)
}

variable "cluster_role_arn" {
  description = "IAM role ARN for the EKS control plane"
  type        = string
}

variable "node_role_arn" {
  description = "IAM role ARN for the EKS worker nodes"
  type        = string
}

variable "jenkins_role_arn" {
  description = "IAM role ARN for the Jenkins EC2 instance, granted kubectl access via an EKS access entry"
  type        = string
}

variable "node_instance_types" {
  description = "Instance types for the managed node group"
  type        = list(string)
  default     = ["t3.medium"]
}

variable "desired_size" {
  type    = number
  default = 2
}

variable "min_size" {
  type    = number
  default = 1
}

variable "max_size" {
  type    = number
  default = 3
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version"
  type        = string
  default     = "1.29"
}
