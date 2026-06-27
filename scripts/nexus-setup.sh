#!/bin/bash
# Bootstraps a Nexus Repository server using Docker

set -e

apt-get update -y
apt-get install -y docker.io

systemctl enable docker
systemctl start docker

docker run -d \
  --name nexus \
  --restart unless-stopped \
  -p 8081:8081 \
  sonatype/nexus3

echo "Nexus bootstrap complete. Visit http://<EC2_PUBLIC_IP>:8081"
echo "It can take 1-2 minutes to fully start."
echo "Default admin password (after startup): docker exec nexus cat /nexus-data/admin.password"
