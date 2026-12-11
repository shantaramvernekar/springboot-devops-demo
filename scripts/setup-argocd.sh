#!/usr/bin/env bash
# Creates a local kind cluster, installs Argo CD and registers the environments.
# Meant for GitHub Codespaces, works anywhere with docker, kind and kubectl.
set -euo pipefail
cd "$(dirname "$0")/.."

ARGOCD_VERSION=v3.6.6
slug=${GITHUB_REPOSITORY:-$(git remote get-url origin | sed -E 's#^(git@github.com:|https://github.com/)##; s#\.git$##')}
owner=$(echo "${slug%/*}" | tr '[:upper:]' '[:lower:]')

grep -qx demo <<<"$(kind get clusters)" || kind create cluster --name demo
kubectl config use-context kind-demo

kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n argocd --server-side --force-conflicts \
  -f "https://raw.githubusercontent.com/argoproj/argo-cd/${ARGOCD_VERSION}/manifests/install.yaml"
kubectl -n argocd rollout status deployment/argocd-server --timeout=5m
kubectl -n argocd rollout status deployment/argocd-repo-server --timeout=5m

for file in gitops/argocd/project.yaml gitops/argocd/applicationset.yaml; do
  sed "s#__OWNER_REPO__#${slug}#g; s#__OWNER__#${owner}#g" "$file" | kubectl apply -f -
done

password=$(kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d)
cat <<MSG

Argo CD is ready.
  UI:       kubectl -n argocd port-forward svc/argocd-server 8443:443   (then open port 8443)
  login:    admin / ${password}
  apps:     kubectl -n argocd get applications
  app (dev): kubectl -n orders-dev port-forward svc/orders-orders-service 8080:80
MSG
