# CLO835 - Assignment 2: Kubernetes on EC2

**AWS Account:** 506273369225  
**Region:** us-east-1  
**ECR Registry:** 506273369225.dkr.ecr.us-east-1.amazonaws.com

---

## Folder Structure

```
k8s-assignment2/
├── manifests/
│   ├── namespaces.yaml          # web and mysql namespaces
│   ├── pod-mysql.yaml           # Step 2 - MySQL pod
│   ├── pod-webapp.yaml          # Step 2 - Webapp pod
│   ├── replicaset-mysql.yaml    # Step 3 - MySQL ReplicaSet (3 replicas)
│   ├── replicaset-webapp.yaml   # Step 3 - Webapp ReplicaSet (3 replicas)
│   ├── deployment-mysql.yaml    # Step 4 - MySQL Deployment
│   ├── deployment-webapp.yaml   # Step 4 - Webapp Deployment
│   ├── service-mysql.yaml       # Step 5/6 - MySQL ClusterIP Service
│   └── service-webapp.yaml      # Step 5/6 - Webapp NodePort Service (30000)
└── scripts/
    ├── setup-ec2.sh             # Installs Docker, kind, kubectl on EC2
    ├── ecr-login-load.sh        # Logs into ECR and loads images into kind
    └── deploy-all.sh            # Runs all kubectl apply steps in order
```

---

## Quick Start

### 1. On your EC2 instance, run setup
```bash
chmod +x scripts/setup-ec2.sh
./scripts/setup-ec2.sh
```

### 2. Export AWS credentials and load images
```bash
export AWS_ACCESS_KEY_ID=<your-key>
export AWS_SECRET_ACCESS_KEY=<your-secret>
export AWS_DEFAULT_REGION=us-east-1

chmod +x scripts/ecr-login-load.sh
./scripts/ecr-login-load.sh
```

### 3. Deploy everything
```bash
chmod +x scripts/deploy-all.sh
./scripts/deploy-all.sh
```

---

## Manual Step-by-Step

```bash
# Namespaces
kubectl apply -f manifests/namespaces.yaml

# Pods
kubectl apply -f manifests/pod-mysql.yaml
kubectl apply -f manifests/pod-webapp.yaml

# ReplicaSets
kubectl apply -f manifests/replicaset-mysql.yaml
kubectl apply -f manifests/replicaset-webapp.yaml

# Deployments
kubectl apply -f manifests/deployment-mysql.yaml
kubectl apply -f manifests/deployment-webapp.yaml

# Services
kubectl apply -f manifests/service-mysql.yaml
kubectl apply -f manifests/service-webapp.yaml

# Update webapp to v2
kubectl set image deployment/webapp-deployment \
  webapp=506273369225.dkr.ecr.us-east-1.amazonaws.com/webapp:v2 -n web
```

---

## Report Answers

**Q: What is the IP of the K8s API server?**  
Run `kubectl cluster-info` — look for the control plane URL.

**Q: Can both apps listen on the same port inside the container?**  
Yes. Each pod has its own isolated network namespace, so containers in separate pods can each bind to the same port (e.g., 81) without conflict.

**Q: Is the pod from Step 2 governed by the ReplicaSet in Step 3?**  
Yes — because the pod has the matching label (`app: employees` / `app: mysql`). The ReplicaSet adopts any existing pods that match its selector. It will count the existing pod and only create 2 new ones to reach 3 replicas.

**Q: Is the ReplicaSet from Step 3 part of the Deployment in Step 4?**  
No. A Deployment creates and manages its *own* ReplicaSet (with a generated hash suffix like `webapp-deployment-6d7b9f8c4`). The manually created RS from Step 3 is independent and not owned by the Deployment.

**Q: Why different service types for web and MySQL?**  
The web application uses **NodePort** so it can be accessed externally from a browser or curl via the EC2 node's IP on port 30000. MySQL uses **ClusterIP** because it should only be accessible internally within the cluster — exposing a database to the outside world is a security risk.
