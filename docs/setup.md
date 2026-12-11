# Setup

## 1. Create the repository
With the GitHub CLI logged in:
```bash
git commit -m "initial"          # if not committed yet
./scripts/setup-github.sh
```
It creates a **public** repo, the `environments` branch, `main` and `develop` (default), the
`dev`/`qa`/`staging`/`prod` environments (you approve the last two), and branch protection
requiring `pr-gate`.

Change `.github/CODEOWNERS` if you are not its listed owner.

## 2. After the first CI run: make the packages public
GHCR packages start private. For `orders-service` and `charts/orders-service`:
GitHub profile → Packages → the package → Package settings → Change visibility → Public.
Without this, Argo CD and Kubernetes cannot pull them.

## 3. Optional free extras
| Name | Kind | Enables |
|---|---|---|
| `SONAR_TOKEN` | secret | SonarQube Cloud analysis |
| `SONAR_ORGANIZATION`, `SONAR_PROJECT_KEY` | variables | same (also turn off "Automatic Analysis" in Sonar) |
| `NVD_API_KEY` | secret | OWASP Dependency-Check |

## 4. Argo CD in Codespaces
Open the repo in a Codespace (4-core is more comfortable), then:
```bash
./scripts/setup-argocd.sh
```
It prints the admin password and the port-forward commands. An application appears for each
environment once something has been deployed to it. Stop the Codespace when you are done to
save the free quota. Anything promoted meanwhile syncs on the next start (run the script
again if the kind cluster is gone).

## Known limitation
PRs opened by a workflow (back-merge) do not trigger other workflows, a GitHub safeguard
against loops. Close and reopen the PR to run `pr-gate`. In a company you would open it with
a GitHub App token instead.
