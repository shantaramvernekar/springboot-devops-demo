#!/usr/bin/env bash
set -euo pipefail
arch=$(dpkg --print-architecture)
curl -fsSLo /tmp/kind "https://kind.sigs.k8s.io/dl/v0.33.0/kind-linux-${arch}"
sudo install -m 0755 /tmp/kind /usr/local/bin/kind
