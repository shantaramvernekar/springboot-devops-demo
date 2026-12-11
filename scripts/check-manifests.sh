#!/usr/bin/env bash
# Renders the chart with each environment's values, then runs kubeconform and conftest.
# usage: check-manifests.sh [chart-dir-or-tgz] [values-dir] [env...]
set -euo pipefail
cd "$(dirname "$0")/.."

chart=${1:-charts/orders-service}
values_dir=${2:-gitops/envs}
if [[ $# -gt 2 ]]; then shift 2; else set -- dev qa staging prod; fi

for env in "$@"; do
  echo "== ${env}"
  manifests=$(helm template orders "$chart" -f "${values_dir}/${env}/values.yaml" \
    --set image.digest=sha256:0000000000000000000000000000000000000000000000000000000000000000)
  echo "$manifests" | docker run --rm -i ghcr.io/yannh/kubeconform:v0.8.0 -strict -summary
  echo "$manifests" | docker run --rm -i -v "$PWD:/project" openpolicyagent/conftest:v0.71.1 test -p policy/k8s -
done
