#!/usr/bin/env bash
# One-time bootstrap: creates a PUBLIC GitHub repository, pushes the branches and configures it.
# usage: setup-github.sh [repo-name]
set -euo pipefail
cd "$(dirname "$0")/.."

name=${1:-springboot-devops-demo}
owner=$(gh api user --jq .login)
slug="$owner/$name"
user_id=$(gh api user --jq .id)

gh repo create "$slug" --public --description "Spring Boot CI/CD and GitOps demo"
git remote add origin "https://github.com/$slug.git"
gh auth setup-git

echo "== settings"
gh api -X PUT "repos/$slug/actions/permissions/workflow" \
  -f default_workflow_permissions=read -F can_approve_pull_request_reviews=true
gh api -X PUT "repos/$slug/vulnerability-alerts"
for env in dev qa; do
  gh api -X PUT "repos/$slug/environments/$env" >/dev/null
done
for env in staging prod; do
  echo "{\"reviewers\":[{\"type\":\"User\",\"id\":$user_id}]}" |
    gh api -X PUT "repos/$slug/environments/$env" --input - >/dev/null
done

echo "== environments branch (must exist before the first pipeline run)"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cp -R gitops/envs "$work/envs"
mkdir -p "$work/.github"
echo "/envs/prod/ @$owner" > "$work/.github/CODEOWNERS"
git -C "$work" init --quiet -b environments
git -C "$work" add -A
git -C "$work" commit --quiet -m "chore: seed environment values"
git -C "$work" push --quiet "https://github.com/$slug.git" environments

echo "== code branches"
git push --quiet origin develop:main
git push --quiet -u origin develop
gh repo edit "$slug" --default-branch develop

echo "== branch protection"
for branch in develop main; do
  gh api -X PUT "repos/$slug/branches/$branch/protection" --input - >/dev/null <<JSON
{
  "required_status_checks": {"strict": true, "contexts": ["pr-gate"]},
  "enforce_admins": false,
  "required_pull_request_reviews": {"required_approving_review_count": 0},
  "restrictions": null
}
JSON
done

echo "Done: https://github.com/$slug"
echo "After the first CI run, set the GHCR packages orders-service and charts/orders-service to public (see docs/setup.md)."
