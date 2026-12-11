# Spring Boot DevOps demo

A small orders REST service with a complete delivery pipeline, using only free tools.

| Stage | Tool |
|---|---|
| Build, test, coverage | Gradle, JUnit, JaCoCo, Spotless |
| CI/CD | GitHub Actions |
| SAST | CodeQL, SonarQube Cloud (optional) |
| SCA | GitHub dependency review, Dependabot, OWASP Dependency-Check (optional key) |
| Secrets and IaC | Gitleaks, hadolint, Trivy config |
| Image | Docker, Trivy, Syft SBOM, cosign, build provenance |
| Artifacts | GitHub Packages (jar), GHCR (image and Helm chart) |
| Deployment checks | Helm, helm-unittest, kubeconform, conftest |
| Delivery | GitOps with Argo CD on kind (GitHub Codespaces) |

```
PR ──► pr-gate (build, test, scans, image, chart, policy)
develop ──► publish 1.0.0-dev.N ──► dev
release/1.0.0 ──► publish 1.0.0-rc.N ──► qa ──(promote)──► staging
main ──► same digest becomes 1.0.0 ──(PR + approval)──► prod
```

## Start here
1. [Setup](docs/setup.md): create the GitHub repo and run Argo CD
2. [Pipelines](docs/pipelines.md): what each workflow does and why
3. [Branching and promotion](docs/branching-and-promotion.md): release, hotfix and rollback
4. [Interview questions](docs/interview-qa.md)
5. [Mapping to Artifactory and Sysdig](docs/enterprise-tools.md)

## Run it
```bash
./gradlew build                      # tests + coverage gate (needs JDK 25)
docker build -t orders-service .     # packages the jar built above
docker run --rm -p 8080:8080 orders-service
curl -X POST localhost:8080/api/orders -H 'content-type: application/json' -d '{"item":"book","quantity":1}'
./scripts/check-manifests.sh         # render every env, kubeconform + conftest
```
