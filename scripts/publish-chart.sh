#!/usr/bin/env bash
# Packages the chart with the given version and pushes it to GHCR.
# usage: publish-chart.sh <chart-dir> <version>   (needs GH_TOKEN and the GITHUB_* variables)
set -euo pipefail

chart=${1:?chart dir} version=${2:?version}
registry="ghcr.io/$(echo "${GITHUB_REPOSITORY_OWNER}" | tr '[:upper:]' '[:lower:]')/charts"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

cp -R "$chart" "$work/orders-service"
# Links the GHCR package to this repository
if ! grep -q '^sources:' "$work/orders-service/Chart.yaml"; then
  printf 'sources:\n  - %s/%s\n' "$GITHUB_SERVER_URL" "$GITHUB_REPOSITORY" >> "$work/orders-service/Chart.yaml"
fi

echo "$GH_TOKEN" | helm registry login ghcr.io -u "$GITHUB_ACTOR" --password-stdin
helm package "$work/orders-service" --version "$version" --app-version "$version" -d "$work"
helm push "$work/orders-service-${version}.tgz" "oci://${registry}"
