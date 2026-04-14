#!/bin/bash
# Full Deployment Script - Assignment 2
# Run from the root of the k8s-assignment2 folder

MANIFESTS="./manifests"

echo "=== Step 1: Create Namespaces ==="
kubectl apply -f $MANIFESTS/namespaces.yaml
kubectl get namespaces

echo ""
echo "=== Step 2: Deploy Pods ==="
kubectl apply -f $MANIFESTS/pod-mysql.yaml
kubectl apply -f $MANIFESTS/pod-webapp.yaml
kubectl get pods -n mysql
kubectl get pods -n web

echo ""
echo "=== Port-forward to test webapp pod (runs in background) ==="
kubectl port-forward pod/webapp 8080:81 -n web &
sleep 3
curl http://localhost:8080
kill %1 2>/dev/null

echo ""
echo "=== Check webapp pod logs ==="
kubectl logs webapp -n web

echo ""
echo "=== Step 3: Deploy ReplicaSets ==="
kubectl apply -f $MANIFESTS/replicaset-mysql.yaml
kubectl apply -f $MANIFESTS/replicaset-webapp.yaml
kubectl get rs -n mysql
kubectl get rs -n web
kubectl get pods -n web --show-labels

echo ""
echo "=== Step 4: Deploy Deployments ==="
kubectl apply -f $MANIFESTS/deployment-mysql.yaml
kubectl apply -f $MANIFESTS/deployment-webapp.yaml
kubectl get deployments -n mysql
kubectl get deployments -n web

echo ""
echo "=== Step 5: Deploy Services ==="
kubectl apply -f $MANIFESTS/service-mysql.yaml
kubectl apply -f $MANIFESTS/service-webapp.yaml
kubectl get svc -n mysql
kubectl get svc -n web

echo ""
echo "=== Get Node IP for NodePort access ==="
NODE_IP=$(kubectl get nodes -o jsonpath='{.items[0].status.addresses[?(@.type=="InternalIP")].address}')
echo "Node IP: $NODE_IP"
echo "Access webapp at: http://$NODE_IP:30000"
curl http://$NODE_IP:30000

echo ""
echo "=== Step 6: Update webapp to v2 ==="
kubectl set image deployment/webapp-deployment \
  webapp=506273369225.dkr.ecr.us-east-1.amazonaws.com/webapp:v2 \
  -n web

kubectl rollout status deployment/webapp-deployment -n web
kubectl get pods -n web
echo ""
echo "=== Deployment complete ==="
