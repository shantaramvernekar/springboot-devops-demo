#!/usr/bin/env bash
# Accepts only images signed by this repository's publish workflow.
# usage: verify-image.sh <image@digest>
set -euo pipefail
cosign verify "${1:?image}" \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com \
  --certificate-identity-regexp "^${GITHUB_SERVER_URL}/${GITHUB_REPOSITORY}/\.github/workflows/_publish\.yml@refs/heads/(develop|release/.+|hotfix/.+)$" \
  > /dev/null
echo "signature OK: $1"
