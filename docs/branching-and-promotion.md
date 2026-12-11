# Branching and promotion

| Branch | From | Merges into | Deploys |
|---|---|---|---|
| `feature/*` | develop | develop (PR) | nothing |
| `develop` | | | dev |
| `release/x.y.z` | develop | main (PR) | qa, then staging |
| `hotfix/x.y.z` | main | main (PR) | qa, then staging |
| `main` | | back to develop | prod |

`x.y.z` must equal `version` in `gradle.properties`.

## Walk through a release
1. Merge a feature PR into `develop`. It reaches dev automatically.
2. `git switch -c release/1.0.0 develop && git push -u origin release/1.0.0`. QA gets `1.0.0-rc.N`.
3. Actions → **Promote** → `staging`. Approve, then merge the PR on `environments`.
4. Open a PR from `release/1.0.0` to `main` and merge it.
5. **Release** retags the staging digest as `1.0.0`, creates tag and GitHub Release, and opens
   the prod PR. Approve and merge it.
6. Merge the back-merge PR, then raise `version` on `develop` to `1.1.0`.

Release refuses to continue if the code on `main` differs from the code that was tested.
The fix is to put the change on the release branch, get a new RC and promote it again.

## Hotfix
Branch `hotfix/1.0.1` from `main`, set `version=1.0.1`, fix, push, then follow steps 3 to 6.

## Rollback
Actions → **Rollback** → environment and a version it ran before. dev and qa change at once;
staging and prod get a PR. Git history of `environments` is the deployment audit log.
With Argo CD self-heal on, a manual `kubectl` or `helm rollback` would be reverted, so roll
back in Git.
