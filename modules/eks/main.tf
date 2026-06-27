# =========================================
# EKS Cluster (control plane)
# =========================================
resource "aws_eks_cluster" "main" {
  name     = var.cluster_name
  role_arn = var.cluster_role_arn
  version  = var.kubernetes_version

  vpc_config {
    subnet_ids              = var.subnet_ids
    endpoint_public_access  = true
    endpoint_private_access = false
  }

  # API mode is needed so aws_eks_access_entry below actually grants kubectl access.
  # Without this, IAM permissions alone are not enough - the cluster's own RBAC has
  # to know about the Jenkins role too.
  access_config {
    authentication_mode = "API"
  }

  tags = {
    Name = var.cluster_name
  }
}

# =========================================
# Managed Node Group (worker nodes - runs the EKart pods)
# =========================================
resource "aws_eks_node_group" "main" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = "${var.cluster_name}-nodes"
  node_role_arn   = var.node_role_arn
  subnet_ids      = var.subnet_ids
  instance_types  = var.node_instance_types

  scaling_config {
    desired_size = var.desired_size
    min_size     = var.min_size
    max_size     = var.max_size
  }

  # Ensures the cluster exists before nodes attempt to join
  depends_on = [aws_eks_cluster.main]

  tags = {
    Name = "${var.cluster_name}-nodes"
  }
}

# =========================================
# Grant the Jenkins role actual kubectl access inside the cluster.
# Without this, the IAM permissions on the Jenkins role only let it call
# the EKS API (describe/list) - they don't let `kubectl apply` succeed,
# because Kubernetes RBAC doesn't know who the Jenkins role is yet.
# =========================================
resource "aws_eks_access_entry" "jenkins" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = var.jenkins_role_arn
}

resource "aws_eks_access_policy_association" "jenkins_admin" {
  cluster_name  = aws_eks_cluster.main.name
  principal_arn = var.jenkins_role_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }

  depends_on = [aws_eks_access_entry.jenkins]
}
