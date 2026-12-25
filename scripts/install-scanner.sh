#!/usr/bin/env bash
# Linux x86_64 CI runner; release archive digests recorded from GitHub release metadata.
set -euo pipefail

case "${1:-}" in
  trivy)
    url="https://github.com/aquasecurity/trivy/releases/download/v0.77.0/trivy_0.77.0_Linux-64bit.tar.gz"
    sha="c9504e6ff8184b91e8e7266c84ad8538f76347f1e5488e07cb083855883cd9a6"
    binary=trivy
    ;;
  gitleaks)
    url="https://github.com/gitleaks/gitleaks/releases/download/v8.30.1/gitleaks_8.30.1_linux_x64.tar.gz"
    sha="551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb"
    binary=gitleaks
    ;;
  *) echo "Usage: $0 trivy|gitleaks" >&2; exit 2 ;;
esac

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl --fail --silent --show-error --location --retry 3 "$url" -o "$tmp/release.tar.gz"
printf '%s  %s\n' "$sha" "$tmp/release.tar.gz" | sha256sum --check
tar -xzf "$tmp/release.tar.gz" -C "$tmp" "$binary"
install -m 0755 "$tmp/$binary" "$HOME/.local/bin/$binary" 2>/dev/null || {
  mkdir -p "$HOME/.local/bin"
  install -m 0755 "$tmp/$binary" "$HOME/.local/bin/$binary"
}
if [[ -n "${GITHUB_PATH:-}" ]]; then
  printf '%s\n' "$HOME/.local/bin" >> "$GITHUB_PATH"
fi
"$HOME/.local/bin/$binary" --version
