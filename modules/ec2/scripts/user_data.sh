#!/bin/bash

exec > /var/log/user-data.log 2>&1
set -e

echo "Starting setup - $(date)"

# Update package index
apt-get update -y

# Install base packages
apt-get install -y \
  git \
  curl \
  unzip \
  apt-transport-https \
  ca-certificates \
  gnupg \
  lsb-release

# ─── Docker (official repo) ───────────────────────────────────────────────────
mkdir -p /etc/apt/keyrings

curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  | gpg --dearmor -o /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" \
  | tee /etc/apt/sources.list.d/docker.list > /dev/null

apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

systemctl enable --now docker
usermod -aG docker ubuntu || true
echo "Docker: $(docker --version)"

# ─── kubectl ──────────────────────────────────────────────────────────────────
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.29/deb/Release.key \
  | gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg

echo 'deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.29/deb/ /' \
  | tee /etc/apt/sources.list.d/kubernetes.list

apt-get update -y
apt-get install -y kubectl
echo "kubectl: $(kubectl version --client)"

# ─── AWS CLI v2 ───────────────────────────────────────────────────────────────
curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o /tmp/awscliv2.zip
unzip /tmp/awscliv2.zip -d /tmp
/tmp/aws/install
rm -rf /tmp/awscliv2.zip /tmp/aws
echo "AWS CLI: $(aws --version)"

# ─── kubeconfig for EKS ───────────────────────────────────────────────────────
mkdir -p /home/ubuntu/.kube
chmod 700 /home/ubuntu/.kube
aws eks wait cluster-active --region ${aws_region} --name ${eks_cluster_name}
aws eks update-kubeconfig --region ${aws_region} --name ${eks_cluster_name} --kubeconfig /home/ubuntu/.kube/config
chown -R ubuntu:ubuntu /home/ubuntu/.kube

mkdir -p /root/.kube
cp /home/ubuntu/.kube/config /root/.kube/config
chmod 600 /root/.kube/config

echo "Kubeconfig created at /home/ubuntu/.kube/config and /root/.kube/config"

echo "Setup complete - $(date)"