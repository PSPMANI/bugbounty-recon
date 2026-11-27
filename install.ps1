# Installs the recon toolkit's dependencies (ProjectDiscovery stack).
# Requires Go 1.21+ on PATH. Tools install to $(go env GOPATH)\bin.
# Run from PowerShell:  ./install.ps1
$ErrorActionPreference = "Stop"

Write-Host "==> Checking for Go..."
if (-not (Get-Command go -ErrorAction SilentlyContinue)) {
    Write-Error "Go is not installed. Install Go 1.21+ from https://go.dev/dl/ and re-run."
    exit 1
}
Write-Host "    $(go version)"

$goBin = Join-Path (go env GOPATH) "bin"
Write-Host "==> Tools will install to: $goBin"
Write-Host "    Make sure that directory is on your PATH."

function Install-Tool($name, $pkg) {
    Write-Host "==> Installing $name ..."
    try {
        go install -v $pkg
    } catch {
        Write-Warning "$name failed to install; continuing."
    }
}

Install-Tool "subfinder" "github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest"
Install-Tool "dnsx"      "github.com/projectdiscovery/dnsx/cmd/dnsx@latest"
Install-Tool "httpx"     "github.com/projectdiscovery/httpx/cmd/httpx@latest"
Install-Tool "katana"    "github.com/projectdiscovery/katana/cmd/katana@latest"
Install-Tool "nuclei"    "github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest"

Write-Host "==> Updating nuclei templates..."
try { & (Join-Path $goBin "nuclei") -update-templates } catch { }

Write-Host ""
Write-Host "==> Done. Verify with:  subfinder -version; httpx -version; nuclei -version"
Write-Host "    If 'not recognized', add $goBin to your PATH (System > Environment Variables),"
Write-Host "    or for this session:  `$env:PATH += `";$goBin`""
