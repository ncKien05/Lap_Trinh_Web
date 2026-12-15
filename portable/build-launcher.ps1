$ErrorActionPreference = 'Stop'
$out = Join-Path $PSScriptRoot 'dist\OrderManagement\OrderManagement.exe'
New-Item -ItemType Directory -Force -Path (Split-Path $out) | Out-Null
$source = Join-Path $PSScriptRoot 'launcher.cs'
$csc = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\csc.exe'
if (-not (Test-Path $csc)) { throw "Không tìm thấy C# compiler: $csc" }
& $csc /nologo /target:winexe /out:$out /reference:System.dll /reference:System.Windows.Forms.dll $source
if ($LASTEXITCODE -ne 0) { throw 'Biên dịch launcher.exe thất bại.' }
Write-Host "Created $out"
