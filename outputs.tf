output "jenkins_public_ip" {
  description = "Jenkins URL: http://<this_ip>:8080"
  value       = module.jenkins_server.public_ip
}

output "sonarqube_public_ip" {
  description = "SonarQube URL: http://<this_ip>:9000"
  value       = module.sonarqube_server.public_ip
}

output "nexus_public_ip" {
  description = "Nexus URL: http://<this_ip>:8081"
  value       = module.nexus_server.public_ip
}

output "eks_cluster_name" {
  value = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  value = module.eks.cluster_endpoint
}
