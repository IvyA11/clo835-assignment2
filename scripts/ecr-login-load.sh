#!/bin/bash
# ECR Login & Load Images into kind
# Run: export AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY before executing

ACCOUNT_ID="506273369225"
REGION="us-east-1"
ECR_REGISTRY="${ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com"
CLUSTER_NAME="clo835"

echo "=== Logging into ECR ==="
aws ecr get-login-password --region $REGION | \
  docker login --username AWS --password-stdin $ECR_REGISTRY

echo "=== Pulling images ==="
docker pull $ECR_REGISTRY/webapp:v1
docker pull $ECR_REGISTRY/webapp:v2
docker pull $ECR_REGISTRY/mysql:v1
docker pull $ECR_REGISTRY/mysql:latest

echo "=== Loading images into kind cluster ==="
kind load docker-image $ECR_REGISTRY/webapp:v1 --name $CLUSTER_NAME
kind load docker-image $ECR_REGISTRY/webapp:v2 --name $CLUSTER_NAME
kind load docker-image $ECR_REGISTRY/mysql:v1 --name $CLUSTER_NAME
kind load docker-image $ECR_REGISTRY/mysql:latest --name $CLUSTER_NAME

echo "=== Images loaded successfully ==="
