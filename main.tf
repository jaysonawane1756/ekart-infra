# =========================================
# Networking
# =========================================
module "vpc" {
  source = "./modules/vpc"

  vpc_cidr           = "10.0.0.0/16"
  availability_zones = var.availability_zones
  project_name       = var.project_name
}

# =========================================
# IAM (roles for EKS cluster, EKS nodes, Jenkins)
# =========================================
module "iam" {
  source = "./modules/iam"

  project_name = var.project_name
}

# =========================================
# Jenkins server
# =========================================
module "jenkins_server" {
  source = "./modules/ec2-server"

  name                 = "${var.project_name}-jenkins"
  ami_id               = var.ami_id
  instance_type        = var.ec2_instance_type
  subnet_id            = module.vpc.public_subnet_ids[0]
  security_group_ids   = [module.vpc.tools_sg_id]
  key_name             = var.key_name
  user_data            = file("${path.module}/scripts/jenkins-setup.sh")
  iam_instance_profile = module.iam.jenkins_instance_profile_name
}

# =========================================
# SonarQube server
# =========================================
module "sonarqube_server" {
  source = "./modules/ec2-server"

  name                = "${var.project_name}-sonarqube"
  ami_id              = var.ami_id
  instance_type       = var.ec2_instance_type
  subnet_id           = module.vpc.public_subnet_ids[0]
  security_group_ids  = [module.vpc.tools_sg_id]
  key_name            = var.key_name
  user_data           = file("${path.module}/scripts/sonarqube-setup.sh")
}

# =========================================
# Nexus server
# =========================================
module "nexus_server" {
  source = "./modules/ec2-server"

  name                = "${var.project_name}-nexus"
  ami_id              = var.ami_id
  instance_type       = var.ec2_instance_type
  subnet_id           = module.vpc.public_subnet_ids[0]
  security_group_ids  = [module.vpc.tools_sg_id]
  key_name            = var.key_name
  user_data           = file("${path.module}/scripts/nexus-setup.sh")
}

# =========================================
# EKS Cluster (where the EKart app actually runs)
# =========================================
module "eks" {
  source = "./modules/eks"

  cluster_name     = var.eks_cluster_name
  subnet_ids       = module.vpc.public_subnet_ids
  cluster_role_arn = module.iam.eks_cluster_role_arn
  node_role_arn    = module.iam.eks_node_role_arn
  jenkins_role_arn = module.iam.jenkins_role_arn
}
