# Interview questions, answered with this repo

**What happens from commit to production?**
PR checks → merge → publish and deploy dev → release branch → RC in qa → promote to staging →
merge to main → same digest released → approved PR to prod → Argo CD syncs.

**Why build once?** A rebuild can pick up different dependencies or base images, so you would
ship something you never tested.

**Tag or digest?** Digest to deploy (immutable), tag for people to read.

**SAST, SCA, DAST?** SAST reads your code (CodeQL), SCA checks third-party dependencies
(dependency review, OWASP), DAST attacks the running app (not in this repo; OWASP ZAP against
staging would be the addition).

**A scan finds a critical CVE with no fix. What do you do?** Assess reachability, mitigate,
record a suppression with owner and expiry. Here `ignore-unfixed` keeps it from blocking,
and the nightly scan picks it up once a fix exists.

**CI or CD, push or pull?** Actions does CI and records desired state in Git. Argo CD pulls
it, so CI needs no cluster credentials.

**What is drift and how is it handled?** Cluster differs from Git. `selfHeal` reverts it,
`prune` removes deleted resources.

**Why conftest if there is `helm lint`?** Lint checks that the chart is well formed; policy
checks that the output follows your rules (non-root, limits, probes, pinned images).
In a cluster, Kyverno or Gatekeeper enforce the same at admission.

**Liveness, readiness, startup?** Startup protects slow boots, readiness controls traffic,
liveness restarts a stuck process.

**How do you get zero downtime?** `maxUnavailable: 0`, readiness probe, graceful shutdown,
PodDisruptionBudget. Canary or blue-green would use Argo Rollouts.

**Database changes?** Not in this repo. Use Flyway or Liquibase with expand-then-contract
migrations so rollback stays possible.

**How are secrets handled?** CI uses the short-lived `GITHUB_TOKEN` and OIDC. Application
secrets would use External Secrets or Sealed Secrets, never values files.

**How do you protect the pipeline itself?** SHA-pinned actions, minimal permissions,
CODEOWNERS on `.github/`, protected branches and environments, signed artifacts.
(The 2025 and 2026 compromises of popular actions moved tags, which SHA pinning defends against.)

**Reusable workflow or composite action?** A reusable workflow is whole jobs with their own
runners and permissions; a composite action is steps inside a job.

**How would you speed up the pipeline?** Gradle and Docker layer caching, parallel jobs,
test splitting, run only what the changed paths need.

**How do you measure delivery?** DORA: deployment frequency, lead time, change failure rate,
time to restore.
