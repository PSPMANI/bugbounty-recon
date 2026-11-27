# recon.ps1 — authorized recon + scan pipeline with a hard scope guard.
#
# Usage:   ./recon.ps1 -ScopeFile scope.txt
#
# scope.txt holds one authorized ROOT domain per line (# = comment).
# Any discovered host not ending in one of those roots is DROPPED before
# any active traffic (httpx/katana/nuclei) is sent.
param(
    [string]$ScopeFile = "scope.txt"
)
$ErrorActionPreference = "Stop"
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path
$NucleiConfig = Join-Path $Here "config/nuclei-config.yaml"

# ---- preflight -------------------------------------------------------------
if (-not (Test-Path $ScopeFile)) {
    Write-Error "Scope file '$ScopeFile' not found. Copy scope.example.txt to scope.txt first."
    exit 1
}
# Resolve each tool directly from Go's bin dir first, so we never pick up a
# same-named binary from PATH (e.g. the Python 'httpx' library shadowing ours).
$GoBin = ""
try { $GoBin = Join-Path (go env GOPATH) "bin" } catch { }
function Resolve-Tool($name) {
    if ($GoBin) {
        $exe = Join-Path $GoBin "$name.exe"
        if (Test-Path $exe) { return $exe }
    }
    $cmd = Get-Command $name -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    Write-Error "'$name' not found. Run ./install.ps1"
    exit 1
}
$TOOL = @{}
foreach ($t in "subfinder","dnsx","httpx","katana","nuclei") { $TOOL[$t] = Resolve-Tool $t }
Write-Host "==> Using httpx: $($TOOL['httpx'])"

# Normalize scope: strip comments/blanks/whitespace, lowercase.
$Roots = Get-Content $ScopeFile |
    ForEach-Object { $_.Trim() } |
    Where-Object { $_ -ne "" -and -not $_.StartsWith("#") } |
    ForEach-Object { $_.ToLower() } |
    Select-Object -Unique
if ($Roots.Count -eq 0) { Write-Error "No root domains in '$ScopeFile'."; exit 1 }

$Run = Join-Path $Here ("output/" + (Get-Date -Format "yyyyMMdd-HHmmss"))
New-Item -ItemType Directory -Force -Path $Run | Out-Null
Write-Host "==> Run folder: $Run"
Write-Host "==> Authorized roots: $($Roots -join ', ')"
$Roots | Set-Content (Join-Path $Run "scope-used.txt")

# ---- scope guard -----------------------------------------------------------
function Test-InScope([string]$Host) {
    $h = $Host.Trim().ToLower()
    foreach ($r in $Roots) {
        if ($h -eq $r -or $h.EndsWith(".$r")) { return $true }
    }
    return $false
}

# ---- 1. passive subdomain enumeration -------------------------------------
Write-Host "==> [1/5] subfinder (passive subdomain enum)"
$subsRaw = Join-Path $Run "subs-raw.txt"
"" | Out-File $subsRaw
foreach ($root in $Roots) {
    & $TOOL['subfinder'] -silent -d $root 2>$null | Add-Content $subsRaw
}
$Roots | Add-Content $subsRaw
$all = Get-Content $subsRaw | Where-Object { $_ -ne "" } | Sort-Object -Unique
$all | Set-Content $subsRaw

# ---- 2. SCOPE GUARD --------------------------------------------------------
Write-Host "==> [2/5] scope guard (dropping out-of-scope hosts)"
$inScope = $all | Where-Object { Test-InScope $_ } | Sort-Object -Unique
$subsIn = Join-Path $Run "subs-inscope.txt"
$inScope | Set-Content $subsIn
Write-Host "    discovered: $($all.Count)   in-scope: $($inScope.Count)   dropped: $($all.Count - $inScope.Count)"
if ($inScope.Count -eq 0) { Write-Host "    nothing in scope; stopping."; exit 0 }

# ---- 3. resolve ------------------------------------------------------------
Write-Host "==> [3/5] dnsx (resolving live DNS)"
$resolved = Join-Path $Run "resolved.txt"
& $TOOL['dnsx'] -silent -l $subsIn -o $resolved 2>$null

# ---- 4. probe + crawl ------------------------------------------------------
Write-Host "==> [4/5] httpx (probing live web services)"
$httpxOut = Join-Path $Run "httpx.txt"
& $TOOL['httpx'] -silent -l $resolved -title -tech-detect -status-code -no-color -o $httpxOut 2>$null
$liveUrls = Join-Path $Run "live-urls.txt"
if (Test-Path $httpxOut) {
    Get-Content $httpxOut | ForEach-Object { ($_ -split '\s+')[0] } | Sort-Object -Unique | Set-Content $liveUrls
} else { "" | Set-Content $liveUrls }

Write-Host "==> [4b] katana (crawling for endpoints)"
& $TOOL['katana'] -silent -list $liveUrls -d 2 -jc -o (Join-Path $Run "endpoints.txt") 2>$null

# ---- 5. scan ---------------------------------------------------------------
Write-Host "==> [5/5] nuclei (vulnerability scan)"
& $TOOL['nuclei'] -silent -l $liveUrls -config $NucleiConfig `
    -o (Join-Path $Run "nuclei-findings.txt") `
    -je (Join-Path $Run "nuclei-findings.json") 2>$null

# ---- summary ---------------------------------------------------------------
$findFile = Join-Path $Run "nuclei-findings.txt"
$findCount = if (Test-Path $findFile) { (Get-Content $findFile | Measure-Object -Line).Lines } else { 0 }
Write-Host ""
Write-Host "==================== SUMMARY ===================="
Write-Host "  in-scope hosts : $($inScope.Count)"
Write-Host "  live web URLs  : $((Get-Content $liveUrls | Measure-Object -Line).Lines)"
Write-Host "  nuclei findings: $findCount"
Write-Host "  all output in  : $Run"
Write-Host "================================================="
Write-Host "Review nuclei-findings.txt - triage, verify manually, then report."
