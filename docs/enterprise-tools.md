# Mapping to Artifactory and Sysdig

These are not wired in because they are not free. Here is where they would go.
The snippets are illustrative and have not been run.

## JFrog Artifactory
| Here | With Artifactory |
|---|---|
| GitHub Packages (jar) | Maven repos `libs-snapshot-local`, `libs-release-local` |
| GHCR (image) | Docker repos per maturity: `docker-dev`, `docker-rc`, `docker-release` |
| GHCR (chart) | Helm OCI repo |
| Maven Central | Virtual repo proxying Central, so builds survive outages and are auditable |
| Retag on release | Copy or promote the same digest from `docker-rc` to `docker-release` |
| Dependency review | JFrog Xray policies and watches |

Jar publishing changes only the repository block in `app/build.gradle`:
```groovy
maven {
    url = uri("${System.getenv('ARTIFACTORY_URL')}/libs-release-local")
    credentials {
        username = System.getenv('ARTIFACTORY_USER')
        password = System.getenv('ARTIFACTORY_TOKEN')
    }
}
```
Prefer OIDC (`jfrog/setup-jfrog-cli`) over a stored token.

## Sysdig
Replace or complement the Trivy gate in `_build.yml`:
```yaml
- uses: sysdiglabs/scan-action@<commit-sha>
  with:
    image-tag: orders-service:candidate
    sysdig-secure-token: ${{ secrets.SYSDIG_SECURE_TOKEN }}
    sysdig-secure-url: ${{ vars.SYSDIG_SECURE_URL }}
```
Sysdig adds central policies, runtime detection (it is built around Falco), "in use"
vulnerability prioritisation and an admission controller.
