#!/usr/bin/env bash
# MWIKI-2: install the CI check tools into .ci-tools/bin, only when missing.
# Downloads are pinned and verified against ci/tools.sha256.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
bin="$root/.ci-tools/bin"
dl="$root/.ci-tools/dl"
mkdir -p "$bin" "$dl"
export PATH="$bin:$PATH"

fetch() { # file url
  [ -f "$dl/$1" ] || curl -fsSL -o "$dl/$1" "$2"
  (cd "$dl" && grep -F "  $1" "$root/ci/tools.sha256" | sha256sum -c -)
}

case $(uname -m) in
  x86_64) a=amd64; sc=x86_64 ;;
  aarch64|arm64) a=arm64; sc=aarch64 ;;
  *) echo "unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

# True only if the installed tool actually runs (a stale binary of the wrong
# architecture in a reused workspace fails with Exec format error).
have() { "$@" >/dev/null 2>&1; }

if ! have shellcheck --version; then
  f=shellcheck-v0.10.0.linux.$sc.tar.xz
  fetch "$f" "https://github.com/koalaman/shellcheck/releases/download/v0.10.0/$f"
  tar -xJf "$dl/$f" -C "$dl" && cp "$dl/shellcheck-v0.10.0/shellcheck" "$bin/"
fi
if ! have kustomize version; then
  f=kustomize_v5.4.3_linux_$a.tar.gz
  fetch "$f" "https://github.com/kubernetes-sigs/kustomize/releases/download/kustomize%2Fv5.4.3/$f"
  tar -xzf "$dl/$f" -C "$bin" kustomize
fi
if ! have kubeconform -v; then
  f=kubeconform-linux-$a.tar.gz
  fetch "$f" "https://github.com/yannh/kubeconform/releases/download/v0.6.7/$f"
  tar -xzf "$dl/$f" -C "$bin" kubeconform
fi
if ! have yamllint --version; then
  python3 -m pip install --quiet --disable-pip-version-check --target "$root/.ci-tools/py" yamllint==1.35.1
  printf '#!/bin/sh\nPYTHONPATH="%s" exec python3 -m yamllint "$@"\n' "$root/.ci-tools/py" > "$bin/yamllint"
  chmod +x "$bin/yamllint"
fi
echo "tools ready: $(command -v shellcheck kustomize kubeconform yamllint | tr '\n' ' ')"
