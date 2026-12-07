# Cow wisdom web server

## Prerequisites

```
sudo apt install fortune-mod cowsay -y
```

## How to use?

1. Run `./wisecow.sh`
2. Point the browser to server port (default 4499)

## What to expect?
![wisecow](https://github.com/nyrahul/wisecow/assets/9133227/8d6bfde3-4a5a-480e-8d55-3fef60300d98)

# Problem Statement
Deploy the wisecow application as a k8s app

## Requirement
1. Create Dockerfile for the image and corresponding k8s manifest to deploy in k8s env. The wisecow service should be exposed as k8s service.
2. Github action for creating new image when changes are made to this repo
3. [Challenge goal]: Enable secure TLS communication for the wisecow app.

## Expected Artifacts
1. Github repo containing the app with corresponding dockerfile, k8s manifest, any other artifacts needed.
2. Github repo with corresponding github action.
3. Github repo should be kept private and the access should be enabled for following github IDs: nyrahul


---

# My Solution

## Tech Stack
- Docker (image: `saradapradhan/wisecow`)
- Kubernetes (Minikube locally, kind in CI)
- NGINX Ingress + cert-manager (TLS)
- GitHub Actions (CI/CD)

## Files Added
- `Dockerfile`: container image for the app
- `k8s/deployment.yaml`: 2 replicas, resource limits, readiness probe
- `k8s/service.yaml`: ClusterIP service, port 80 -> 4499
- `k8s/issuer.yaml`: self-signed ClusterIssuer
- `k8s/ingress.yaml`: HTTPS for `wisecow.local`
- `.github/workflows/ci-cd.yaml`: CI/CD pipeline

## Deploy
```bash
minikube start --driver=docker
minikube addons enable ingress
kubectl apply -f https://github.com/cert-manager/cert-manager/releases/latest/download/cert-manager.yaml
kubectl apply -f k8s/
```

## Test HTTPS
```bash
kubectl port-forward -n ingress-nginx svc/ingress-nginx-controller 8443:443
curl -k --resolve wisecow.local:8443:127.0.0.1 https://wisecow.local:8443
```

## CI/CD
Every push to `main` builds the image, pushes it to Docker Hub (`latest` + commit SHA tags), then deploys it to a kind cluster and waits for the rollout.

Required secrets: `DOCKERHUB_USERNAME`, `DOCKERHUB_TOKEN`
