#!/usr/bin/env bash
# Prints the artifact version for a branch.
# usage: version.sh <branch> <build-number>
set -euo pipefail

branch=${1:?branch}
number=${2:?build number}
base=$(sed -n 's/^version=//p' "$(dirname "$0")/../gradle.properties")

case "$branch" in
  develop) echo "${base}-dev.${number}" ;;
  release/* | hotfix/*)
    wanted=${branch#*/}
    if [[ "$wanted" != "$base" ]]; then
      echo "branch ${branch} expects version=${wanted} in gradle.properties, found ${base}" >&2
      exit 1
    fi
    echo "${base}-rc.${number}"
    ;;
  *) echo "${base}-pr.${number}" ;;
esac
