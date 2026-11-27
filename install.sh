#!/usr/bin/env bash
# Installs the recon toolkit's dependencies (ProjectDiscovery stack + helpers).
# Requires Go 1.21+ on PATH. Tools install to $(go env GOPATH)/bin.
set -euo pipefail

echo "==> Checking for Go..."
if ! command -v go >/dev/null 2>&1; then
  echo "ERROR: Go is not installed. Install Go 1.21+ from https://go.dev/dl/ and re-run." >&2
  exit 1
fi
echo "    $(go version)"

GOBIN="$(go env GOPATH)/bin"
echo "==> Tools will install to: $GOBIN"
echo "    Make sure that directory is on your PATH."

install_tool() {
  local name="$1" pkg="$2"
  echo "==> Installing $name ..."
  go install -v "$pkg" 2>&1 | sed 's/^/    /' || {
    echo "    WARNING: $name failed to install; continuing." >&2
    return 0
  }
}

install_tool subfinder github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
install_tool dnsx      github.com/projectdiscovery/dnsx/cmd/dnsx@latest
install_tool httpx     github.com/projectdiscovery/httpx/cmd/httpx@latest
install_tool katana    github.com/projectdiscovery/katana/cmd/katana@latest
install_tool nuclei    github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest

echo "==> Updating nuclei templates..."
"$GOBIN/nuclei" -update-templates 2>&1 | sed 's/^/    /' || true

echo ""
echo "==> Done. Verify with:"
echo "    subfinder -version && httpx -version && nuclei -version"
echo ""
echo "    If 'command not found', add Go's bin to your PATH, e.g.:"
echo "      echo 'export PATH=\$PATH:$GOBIN' >> ~/.bashrc && source ~/.bashrc"
