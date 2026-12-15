[CmdletBinding()]
param(
    [string]$PhpUrl = 'https://downloads.php.net/~windows/releases/archives/php-8.6.0-Win32-vs18-x64.zip',
    [string]$MariaDbUrl = 'https://archive.mariadb.org/mariadb-11.4.14/winx64-packages/mariadb-11.4.14-winx64.zip'
)
$ErrorActionPreference = 'Stop'
$portable = $PSScriptRoot; $dist = Join-Path $portable 'dist\OrderManagement'; $cache = Join-Path $portable 'runtime-cache'
if (Test-Path $dist) { Remove-Item $dist -Recurse -Force }
New-Item -ItemType Directory -Force -Path $dist, (Join-Path $cache 'php'), (Join-Path $cache 'mariadb') | Out-Null
function Ensure-Runtime($kind, $url, $target) {
    if ((Get-ChildItem $target -Force -ErrorAction SilentlyContinue | Measure-Object).Count -gt 0) { return }
    $zip = Join-Path $env:TEMP ("order-management-$kind.zip")
    Write-Host "Downloading $kind..."
    & curl.exe -L --fail --retry 3 --connect-timeout 20 --max-time 900 -o $zip $url
    if ($LASTEXITCODE -ne 0) { throw "Không tải được runtime $kind từ $url" }
    Expand-Archive $zip -DestinationPath $target -Force
    Remove-Item $zip -Force
    $children = @(Get-ChildItem $target -Force)
    if ($children.Count -eq 1 -and $children[0].PSIsContainer) {
        $nested = $children[0].FullName
        Get-ChildItem $nested -Force | Move-Item -Destination $target -Force
        Remove-Item $nested -Recurse -Force
    }
}
Ensure-Runtime 'php' $PhpUrl (Join-Path $cache 'php')
Ensure-Runtime 'mariadb' $MariaDbUrl (Join-Path $cache 'mariadb')
New-Item -ItemType Directory -Force -Path (Join-Path $dist 'runtime\php'), (Join-Path $dist 'runtime\mariadb') | Out-Null
function Copy-Runtime($name) {
    $source = Join-Path $cache $name
    $target = Join-Path $dist ("runtime\" + $name)
    & robocopy $source $target /E /NFL /NDL /NJH /NJS /NP | Out-Null
    if ($LASTEXITCODE -gt 7) { throw "Không thể copy runtime $name (robocopy exit code $LASTEXITCODE)." }
}
Copy-Runtime 'php'
Copy-Runtime 'mariadb'
Copy-Item (Join-Path $portable 'start.ps1'), (Join-Path $portable 'stop.ps1'), (Join-Path $portable 'php.ini') $dist -Force
New-Item -ItemType Directory -Force -Path (Join-Path $dist 'app'), (Join-Path $dist 'data') | Out-Null
$projectRoot = Split-Path $portable -Parent
Get-ChildItem $projectRoot -Force | Where-Object { $_.Name -notin @('portable','.git') } | ForEach-Object { Copy-Item $_.FullName (Join-Path $dist ('app\' + $_.Name)) -Recurse -Force }
& (Join-Path $portable 'build-launcher.ps1')
Write-Host "Portable package ready: $dist"
