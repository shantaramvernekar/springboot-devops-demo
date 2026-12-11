#!/usr/bin/env bash
# Records what an environment should run, on the "environments" branch that Argo CD watches.
# usage: update-env.sh <env> <version> <chart-version> <image-digest> <source-sha> <push|pr>
# needs: GH_TOKEN, GITHUB_REPOSITORY
set -euo pipefail

env=${1:?env} version=${2:?version} chart_version=${3:?chart version}
digest=${4:?digest} source_sha=${5:?source sha} mode=${6:?push or pr}

[[ "$env" =~ ^(dev|qa|staging|prod)$ ]] || { echo "unknown env: $env" >&2; exit 1; }
[[ "$digest" =~ ^sha256:[0-9a-f]{64}$ ]] || { echo "bad digest: $digest" >&2; exit 1; }
[[ "$mode" =~ ^(push|pr)$ ]] || { echo "mode must be push or pr" >&2; exit 1; }

repository="ghcr.io/$(echo "${GITHUB_REPOSITORY%/*}" | tr '[:upper:]' '[:lower:]')/orders-service"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

gh auth setup-git
git clone --quiet --branch environments "https://github.com/${GITHUB_REPOSITORY}.git" "$work"
cd "$work"
git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"

[[ "$mode" == pr ]] && git switch --quiet -c "promote/${env}-${version}"

mkdir -p "envs/${env}"
cat > "envs/${env}/version.yaml" <<YAML
env: ${env}
version: "${version}"
chartVersion: "${chart_version}"
repository: ${repository}
digest: ${digest}
sourceSha: ${source_sha}
YAML

git add "envs/${env}/version.yaml"
if git diff --cached --quiet; then
  echo "${env} already records ${version}, nothing to do"
  exit 0
fi
git commit --quiet -m "deploy(${env}): ${version}"

if [[ "$mode" == push ]]; then
  # Another job may have updated a different env in the meantime
  for _ in 1 2 3 4 5; do
    git push --quiet origin environments && exit 0
    git pull --quiet --rebase origin environments
  done
  echo "could not push to environments" >&2
  exit 1
fi

git push --quiet --force origin HEAD
if [[ -z "$(gh pr list --base environments --head "promote/${env}-${version}" --json number --jq '.[].number')" ]]; then
  gh pr create --base environments --head "promote/${env}-${version}" \
    --title "deploy(${env}): ${version}" \
    --body "Promotes \`${version}\` (\`${digest}\`) to **${env}**. Merging this PR deploys it."
fi
