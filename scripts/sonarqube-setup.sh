#!/bin/bash
# Bootstraps a SonarQube server using Docker (simplest reliable setup)

set -e

apt-get update -y
apt-get install -y docker.io

# SonarQube requires this kernel setting, otherwise it fails to start
sysctl -w vm.max_map_count=262144
echo "vm.max_map_count=262144" >> /etc/sysctl.conf

systemctl enable docker
systemctl start docker

docker run -d \
  --name sonarqube \
  --restart unless-stopped \
  -p 9000:9000 \
  sonarqube:lts-community

echo "SonarQube bootstrap complete. Visit http://<EC2_PUBLIC_IP>:9000"
echo "Default login: admin / admin (you'll be asked to change it on first login)"
