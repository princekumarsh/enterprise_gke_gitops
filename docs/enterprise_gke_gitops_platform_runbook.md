# Enterprise GKE GitOps Platform Runbook

## Overview

This document contains the complete architecture, deployment flow, networking setup, ingress setup, TLS setup, and operational commands for the enterprise-grade Kubernetes platform running on GKE.

---

# Final Architecture

```text
Internet
   ↓
Route53 DNS
   ↓
GCP Load Balancer
   ↓
Traefik Ingress Controller
   ↓
Traefik CRDs (IngressRoute)
   ↓
Applications / ArgoCD / Grafana / APIs
```

---

# Current Stack

| Layer | Technology |
|---|---|
| Cloud | GCP |
| Kubernetes | GKE Regional Private Cluster |
| IaC | Terraform |
| GitOps | ArgoCD |
| Ingress | Traefik |
| TLS | cert-manager + Let's Encrypt |
| DNS | Route53 |
| Container Registry | Artifact Registry |
| Future Monitoring | Prometheus + Grafana |

---

# Infrastructure Components

## Terraform Modules

### VPC
- Custom VPC
- Custom subnet
- Cloud NAT
- Firewall rules
- Private GKE networking

### GKE
- Regional cluster
- General node pool
- System node pool
- Batch node pool
- Workload Identity
- Autoscaling

### IAM
- GKE service accounts
- Artifact Registry access
- Monitoring permissions
- Logging permissions

### Artifact Registry
- Docker repository

---

# Current Networking Setup

## DNS

Managed using:
- GoDaddy registrar
- Route53 hosted zone

Current records:

| Record | Value |
|---|---|
| argocd.thunderweb.xyz | Traefik LB IP |
| traefik.thunderweb.xyz | Traefik LB IP |

---

# Traefik Installation

## Namespace

```bash
kubectl create namespace traefik
```

## Helm Repo

```bash
helm repo add traefik https://traefik.github.io/charts
helm repo update
```

## traefik-values.yaml

```yaml
deployment:
  replicas: 2

service:
  type: LoadBalancer

providers:
  kubernetesCRD:
    enabled: true

  kubernetesIngress:
    enabled: true

ingressRoute:
  dashboard:
    enabled: true

logs:
  general:
    level: INFO
```

## Install

```bash
helm install traefik traefik/traefik \
  --namespace traefik \
  -f traefik-values.yaml
```

---

# ArgoCD Installation

## Namespace

```bash
kubectl create namespace argocd
```

## Helm Repo

```bash
helm repo add argo https://argoproj.github.io/argo-helm
helm repo update
```

## Install

```bash
helm install argocd argo/argo-cd \
  --namespace argocd
```

---

# cert-manager Installation

## Install CRDs

```bash
kubectl apply -f https://github.com/cert-manager/cert-manager/releases/latest/download/cert-manager.crds.yaml
```

## Add Repo

```bash
helm repo add jetstack https://charts.jetstack.io
helm repo update
```

## Install

```bash
helm install cert-manager jetstack/cert-manager \
  --namespace cert-manager \
  --create-namespace
```

---

# Let's Encrypt Production Issuer

## clusterissuer-prod.yaml

```yaml
apiVersion: cert-manager.io/v1
kind: ClusterIssuer

metadata:
  name: letsencrypt-prod

spec:
  acme:
    email: YOUR_EMAIL@gmail.com

    server: https://acme-v02.api.letsencrypt.org/directory

    privateKeySecretRef:
      name: letsencrypt-prod

    solvers:
      - http01:
          ingress:
            class: traefik
```

## Apply

```bash
kubectl apply -f clusterissuer-prod.yaml
```

---

# ArgoCD TLS Certificate

## argocd-cert.yaml

```yaml
apiVersion: cert-manager.io/v1
kind: Certificate

metadata:
  name: argocd-cert
  namespace: argocd

spec:
  secretName: argocd-tls

  issuerRef:
    name: letsencrypt-prod
    kind: ClusterIssuer

  dnsNames:
    - argocd.thunderweb.xyz
```

## Apply

```bash
kubectl apply -f argocd-cert.yaml
```

---

# ArgoCD Route

## argocd-route.yaml

```yaml
apiVersion: traefik.io/v1alpha1
kind: IngressRoute

metadata:
  name: argocd
  namespace: argocd

spec:
  entryPoints:
    - websecure

  routes:
    - match: Host(`argocd.thunderweb.xyz`)
      kind: Rule
      services:
        - name: argocd-server
          port: 80

  tls:
    secretName: argocd-tls
```

## Apply

```bash
kubectl apply -f argocd-route.yaml
```

---

# Traefik Dashboard TLS

## traefik-cert.yaml

```yaml
apiVersion: cert-manager.io/v1
kind: Certificate

metadata:
  name: traefik-cert
  namespace: traefik

spec:
  secretName: traefik-tls

  issuerRef:
    name: letsencrypt-prod
    kind: ClusterIssuer

  dnsNames:
    - traefik.thunderweb.xyz
```

## Apply

```bash
kubectl apply -f traefik-cert.yaml
```

---

# Traefik Dashboard Route

## traefik-dashboard.yaml

```yaml
apiVersion: traefik.io/v1alpha1
kind: IngressRoute

metadata:
  name: traefik-dashboard
  namespace: traefik

spec:
  entryPoints:
    - websecure

  routes:
    - match: Host(`traefik.thunderweb.xyz`)
      kind: Rule
      services:
        - name: api@internal
          kind: TraefikService

  tls:
    secretName: traefik-tls
```

## Apply

```bash
kubectl apply -f traefik-dashboard.yaml
```

---

# Operational Verification Commands

## Cluster

```bash
kubectl get nodes
kubectl get pods -A
```

## Traefik

```bash
kubectl get pods -n traefik
kubectl get svc -n traefik
kubectl logs -n traefik deploy/traefik -f
```

## ArgoCD

```bash
kubectl get pods -n argocd
```

## Certificates

```bash
kubectl get certificate -A
kubectl get challenge -A
kubectl get certificaterequest -A
```

---

# Important Production Learnings

## Why cert-manager instead of Traefik ACME

Traefik OSS ACME does not support HA replicas cleanly.

cert-manager:
- works with HA ingress
- distributed cert lifecycle
- Kubernetes-native
- production-grade

---

# Why Traefik

Reasons:
- open source
- portable
- Gateway API support
- middleware support
- enterprise ingress features
- multi-cloud portability

---

# Future Roadmap

## Platform Engineering
- Prometheus
- Grafana
- Loki
- Alertmanager
- HPA
- PDB
- Anti-affinity
- Kafka
- PVCs
- RBAC
- Taints/Tolerations
- Gateway API

## Applications
- frontend
- backend-api
- worker service
- batch jobs

## GitOps
- ArgoCD applications
- app-of-apps pattern
- GitOps repo structure

## CI/CD
- GitHub Actions
- Docker build optimization
- Artifact Registry push
- ArgoCD auto-sync

---

# Can Everything Be Done Via Terraform?

YES.

Enterprise production teams usually manage:

| Component | Terraform? |
|---|---|
| VPC | Yes |
| GKE | Yes |
| IAM | Yes |
| Artifact Registry | Yes |
| DNS | Yes |
| Helm Charts | Yes |
| ArgoCD | Yes |
| cert-manager | Yes |
| Traefik | Yes |
| Kubernetes manifests | Yes |

---

# Recommended Enterprise Repo Structure

```text
platform/
├── terraform/
│   ├── modules/
│   └── environments/
│
├── kubernetes/
│   ├── traefik/
│   ├── cert-manager/
│   ├── argocd/
│   ├── monitoring/
│   └── apps/
│
├── helm-values/
│   ├── traefik/
│   ├── prometheus/
│   └── argocd/
│
└── github-actions/
```

---

# Final Goal

Enterprise-grade cloud-native platform with:
- Terraform IaC
- GitOps
- HA Kubernetes
- Open-source ingress
- Automated TLS
- Observability
- Secure networking
- CI/CD
- Microservices architecture

