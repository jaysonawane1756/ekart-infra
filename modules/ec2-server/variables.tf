variable "name" {
  description = "Name tag for this instance, e.g. jenkins-server"
  type        = string
}

variable "ami_id" {
  description = "AMI ID to launch (Ubuntu 22.04 recommended)"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.medium"
}

variable "subnet_id" {
  description = "Subnet to launch the instance in"
  type        = string
}

variable "security_group_ids" {
  description = "Security group IDs to attach"
  type        = list(string)
}

variable "key_name" {
  description = "EC2 key pair name for SSH access"
  type        = string
}

variable "user_data" {
  description = "Bootstrap script (install Jenkins/SonarQube/Nexus etc.)"
  type        = string
  default     = ""
}

variable "root_volume_size" {
  description = "Root EBS volume size in GB"
  type        = number
  default     = 20
}

variable "iam_instance_profile" {
  description = "IAM instance profile name to attach (used by Jenkins for AWS/EKS access)"
  type        = string
  default     = null
}
