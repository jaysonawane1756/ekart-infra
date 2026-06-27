# EKart Infrastructure — Terraform

Provisions the AWS infrastructure that the [EKart CI/CD pipeline](https://github.com/jaysonawane1756/Ekart)
needs: a VPC, three EC2 servers (Jenkins, SonarQube, Nexus), and an EKS cluster with a
managed node group.

This project provisions **infrastructure only**. The Jenkinsfile, application code, and
Kubernetes manifests live in the separate `Ekart` repo and are unchanged.

## What gets created

| Resource | Purpose |
|---|---|
| VPC + 2 public subnets + Internet Gateway | Networking foundation, spread across 2 AZs (EKS requirement) |
| Security group | Opens SSH (22), Jenkins (8080), SonarQube (9000), Nexus (8081) |
| EC2 — Jenkins | Java 17, Maven, Jenkins, Docker, AWS CLI v2, kubectl — everything the Jenkinsfile's `sh` steps need |
| EC2 — SonarQube | Runs SonarQube via Docker on port 9000 |
| EC2 — Nexus | Runs Nexus Repository OSS via Docker on port 8081 |
| IAM roles | EKS cluster role, EKS node role, Jenkins instance profile (lets Jenkins call `aws eks update-kubeconfig`) |
| EKS access entry | Separately grants the Jenkins role actual `kubectl` permissions inside the cluster — IAM alone isn't enough for this |
| EKS cluster + managed node group | Where the EKart app actually runs |

## Project layout

```
ekart-infra/
├── main.tf                  # wires all modules together
├── variables.tf              # top-level inputs you set
├── outputs.tf                 # IPs and cluster info printed after apply
├── provider.tf
├── terraform.tfvars.example   # copy to terraform.tfvars and fill in
├── scripts/
│   ├── jenkins-setup.sh
│   ├── sonarqube-setup.sh
│   └── nexus-setup.sh
└── modules/
    ├── vpc/
    ├── iam/
    ├── ec2-server/            # reusable - used 3x for Jenkins/SonarQube/Nexus
    └── eks/
```

## Before you run this

1. **AWS CLI configured locally** with credentials that have permission to create
   VPCs, EC2 instances, IAM roles, and EKS clusters (`aws configure`).
2. **An EC2 key pair already created** in your target region (AWS Console → EC2 → Key
   Pairs → Create key pair). You'll reference its name in `terraform.tfvars`.
3. **Terraform installed** (v1.5+): https://developer.hashicorp.com/terraform/install
4. **A current Ubuntu 22.04 AMI ID** for your region — AMI IDs change over time, so look
   up the current one at https://cloud-images.ubuntu.com/locator/ec2/ rather than trusting
   the placeholder in the example file.

## Setup

```bash
cp terraform.tfvars.example terraform.tfvars
# edit terraform.tfvars: set key_name and ami_id to real values

terraform init
terraform plan      # review what will be created
terraform apply      # type 'yes' to confirm
```

Apply takes roughly 10–15 minutes (EKS cluster creation is the slow part).

## After apply

Terraform will print:
```
jenkins_public_ip    = "x.x.x.x"
sonarqube_public_ip  = "x.x.x.x"
nexus_public_ip      = "x.x.x.x"
eks_cluster_name      = "project-cluster"
eks_cluster_endpoint  = "https://..."
```

1. **Jenkins**: visit `http://<jenkins_public_ip>:8080`. SSH in to grab the initial admin
   password:
   ```bash
   ssh -i your-key.pem ubuntu@<jenkins_public_ip>
   sudo cat /var/lib/jenkins/secrets/initialAdminPassword
   ```
2. **SonarQube**: visit `http://<sonarqube_public_ip>:9000` (default login `admin`/`admin`,
   you'll be asked to change it).
3. **Nexus**: visit `http://<nexus_public_ip>:8081`. Get the admin password:
   ```bash
   ssh -i your-key.pem ubuntu@<nexus_public_ip>
   docker exec nexus cat /nexus-data/admin.password
   ```
4. **Configure the Ekart Jenkinsfile to match**: the `pom.xml` in the Ekart repo has a
   placeholder `NEXUS_SERVER_IP` in `distributionManagement` — update it to the real
   `nexus_public_ip` from the output above.
5. **EKS is already named to match the Jenkinsfile** — the default `eks_cluster_name` is
   `project-cluster` in the `ap-south-1` region, which is exactly what the Jenkinsfile's
   `aws eks update-kubeconfig --region ap-south-1 --name project-cluster` expects. If you
   change the region or cluster name here, update the Jenkinsfile to match.
6. **`kubectl apply` should work out of the box from the Jenkins box** — the Jenkins IAM
   role is registered as an EKS access entry with cluster-admin permissions, so once
   `aws eks update-kubeconfig` runs, `kubectl` commands against this cluster will actually
   succeed (this is a separate mechanism from the IAM role itself — IAM alone only lets
   Jenkins talk to the EKS *API*, not act inside the cluster).

## Tearing down

```bash
terraform destroy
```

This deletes everything Terraform created — EC2 instances, the EKS cluster, the VPC. Run
this when you're done practicing to avoid ongoing AWS charges (EKS clusters cost money even
when idle — roughly $0.10/hour for the control plane alone).

## Notes on security (for a real deployment, not just a lab)

- The security group currently allows SSH (22) and the tool ports from `0.0.0.0/0` (anywhere).
  For real use, restrict `cidr_blocks` in `modules/vpc/main.tf` to your own IP.
- The Jenkins IAM policy uses `eks:DescribeCluster` / `eks:ListClusters` scoped to `*`
  (all clusters) for simplicity. In production, scope `Resource` to the specific cluster ARN.
- EC2 instances are in public subnets for simplicity (so you can reach the UIs directly).
  A production setup would put them in private subnets behind a bastion host or VPN.
