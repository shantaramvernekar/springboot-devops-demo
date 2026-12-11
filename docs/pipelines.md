# Pipelines

## Reusable building blocks
| File | Access | Does |
|---|---|---|
| `_build.yml` | read | Spotless, unit and integration tests, 80% coverage gate, Sonar; image build, smoke test, Trivy gate |
| `_security.yml` | read + code scanning | CodeQL, OWASP Dependency-Check, Gitleaks, hadolint, Trivy config |
| `_helm.yml` | read | helm lint and unittest, conftest on the Dockerfile, kubeconform and conftest per environment |
| `_publish.yml` | **write** | jar, image push, SBOM, cosign signature, provenance, chart |

Publishing is separate so that PR runs stay read-only and nothing is pushed unless every check passed.

## Callers
| Workflow | Trigger | Result |
|---|---|---|
| `pr.yml` | PR to develop, main, release, hotfix | One required check, `pr-gate` |
| `ci-develop.yml` | push to develop | Publish `x.y.z-dev.N`, deploy dev |
| `release-candidate.yml` | push to release/*, hotfix/* | Publish `x.y.z-rc.N`, deploy qa |
| `promote.yml` | manual | qa → staging (PR), or dev → qa |
| `release.yml` | push to main | Final version of the tested artifacts, GitHub Release, prod PR, back-merge PR |
| `rollback.yml` | manual | Return an environment to an earlier version |
| `scheduled-scan.yml` | nightly | Scan the deployed images for new CVEs |

## Design choices worth explaining
- **Build once, promote the digest.** The jar is built in one job, reused by the image and by
  publishing, and every environment deploys `image@sha256:...`. Tags can move, digests cannot.
- **Environment state on its own branch.** CI commits go to `environments`, so protected code
  branches get no bot commits and deployments cannot retrigger builds.
- **Supply chain.** Actions pinned to commit SHAs (Dependabot updates them), keyless cosign
  signatures, SBOM and provenance. Promotion and release refuse images this repo's publish
  workflow did not sign.
- **Least privilege.** `GITHUB_TOKEN` is read-only by default; jobs ask for more. No long-lived
  credentials are stored.
- **Script injection.** Branch names and inputs reach shell steps through `env:`, not by
  pasting `${{ }}` into the script.
- **Concurrency.** Superseded PR runs are cancelled; deployments to one environment queue.
