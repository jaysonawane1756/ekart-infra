#!/bin/bash
# Bootstraps a Jenkins server with everything the Ekart Jenkinsfile needs:
# Java, Maven, Jenkins, Docker, AWS CLI v2, kubectl

set -e

# --- Java 17 ---
apt-get update -y
apt-get install -y openjdk-17-jdk maven unzip curl gnupg

# --- Jenkins ---
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key | tee \
  /usr/share/keyrings/jenkins-keyring.asc > /dev/null
echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] \
  https://pkg.jenkins.io/debian-stable binary/" | tee \
  /etc/apt/sources.list.d/jenkins.list > /dev/null

apt-get update -y
apt-get install -y jenkins
systemctl enable jenkins
systemctl start jenkins

# --- Docker (so Jenkins can build/push images) ---
apt-get install -y docker.io
usermod -aG docker jenkins
systemctl enable docker
systemctl start docker

# --- AWS CLI v2 (needed for `aws eks update-kubeconfig`) ---
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o awscliv2.zip
unzip -q awscliv2.zip
./aws/install
rm -rf awscliv2.zip aws

# --- kubectl (needed for `kubectl apply`) ---
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl
rm -f kubectl

# Restart Jenkins so the docker group membership takes effect
systemctl restart jenkins

echo "Jenkins bootstrap complete. Visit http://<EC2_PUBLIC_IP>:8080"
echo "Initial admin password: cat /var/lib/jenkins/secrets/initialAdminPassword"
