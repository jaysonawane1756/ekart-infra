variable "aws_region" {
  description = "AWS region to deploy into"
  type        = string
  default     = "ap-south-1"
}

variable "availability_zones" {
  description = "AZs in the chosen region (EKS needs at least 2)"
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b"]
}

variable "key_name" {
  description = "Name of an EXISTING EC2 key pair in your AWS account, used for SSH access"
  type        = string
}

variable "ami_id" {
  description = "Ubuntu 22.04 LTS AMI ID for your chosen region (check AWS console > AMI Catalog)"
  type        = string
}

variable "ec2_instance_type" {
  description = "Instance type for Jenkins/SonarQube/Nexus servers"
  type        = string
  default     = "t2.medium"
}

variable "project_name" {
  description = "Prefix used for naming/tagging all resources"
  type        = string
  default     = "ekart"
}

variable "eks_cluster_name" {
  description = "Name of the EKS cluster - MUST match the Jenkinsfile's `--name` flag"
  type        = string
  default     = "project-cluster"
}
