#!/usr/bin/env bash
# MWIKI-2: install the CI check tools into .ci-tools/bin, only when missing.
# Downloads are pinned and verified against ci/tools.sha256.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
bin="$root/.ci-tools/bin"
dl="$root/.ci-tools/dl"
mkdir -p "$bin" "$dl"
export PATH="$bin:$PATH"

case "$(uname -m)" in
  x86_64) a=amd64; sc=x86_64 ;;
  aarch64|arm64) a=arm64; sc=aarch64 ;;
  *) echo "unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

# have <tool>: true only if the tool runs here (a wrong-arch leftover does not)
have() { "$1" --version >/dev/null 2>&1; }

fetch() { # file url
  [ -f "$dl/$1" ] || curl -fsSL -o "$dl/$1" "$2"
  (cd "$dl" && grep -F "  $1" "$root/ci/tools.sha256" | sha256sum -c -)
}

if ! have shellcheck; then
  f=shellcheck-v0.10.0.linux.$sc.tar.xz
  fetch "$f" "https://github.com/koalaman/shellcheck/releases/download/v0.10.0/$f"
  tar -xJf "$dl/$f" -C "$dl" && cp "$dl/shellcheck-v0.10.0/shellcheck" "$bin/"
fi
if ! have kustomize; then
  f=kustomize_v5.4.3_linux_$a.tar.gz
  fetch "$f" "https://github.com/kubernetes-sigs/kustomize/releases/download/kustomize%2Fv5.4.3/$f"
  tar -xzf "$dl/$f" -C "$bin" kustomize
fi
if ! have kubeconform; then
  f=kubeconform-linux-$a.tar.gz
  fetch "$f" "https://github.com/yannh/kubeconform/releases/download/v0.6.7/$f"
  tar -xzf "$dl/$f" -C "$bin" kubeconform
fi
if ! command -v yamllint >/dev/null; then
  python3 -m pip install --quiet --disable-pip-version-check --target "$root/.ci-tools/py" yamllint==1.35.1
  printf '#!/bin/sh\nPYTHONPATH="%s" exec python3 -m yamllint "$@"\n' "$root/.ci-tools/py" > "$bin/yamllint"
  chmod +x "$bin/yamllint"
fi
echo "tools ready: $(command -v shellcheck kustomize kubeconform yamllint | tr '\n' ' ')"
