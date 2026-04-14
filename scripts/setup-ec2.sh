#!/bin/bash
# EC2 Setup Script - Run this on your Amazon Linux EC2 instance

set -e

echo "=== Installing Docker ==="
sudo yum update -y
sudo yum install -y docker
sudo service docker start
sudo usermod -aG docker ec2-user
newgrp docker

echo "=== Installing kind ==="
curl -Lo ./kind https://kind.sigs.k8s.io/dl/v0.20.0/kind-linux-amd64
chmod +x ./kind
sudo mv ./kind /usr/local/bin/kind
kind version

echo "=== Installing kubectl ==="
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
chmod +x kubectl
sudo mv kubectl /usr/local/bin/kubectl
kubectl version --client

echo "=== Creating kind cluster ==="
kind create cluster --name clo835

echo "=== Verifying cluster ==="
kubectl get nodes
kubectl get pods -A
kubectl cluster-info

echo "=== Setup complete ==="
