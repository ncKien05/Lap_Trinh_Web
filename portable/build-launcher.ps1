$ErrorActionPreference = 'Stop'
$out = Join-Path $PSScriptRoot 'dist\OrderManagement\OrderManagement.exe'
New-Item -ItemType Directory -Force -Path (Split-Path $out) | Out-Null
$source = Get-Content (Join-Path $PSScriptRoot 'launcher.cs') -Raw
Add-Type -TypeDefinition $source -Language CSharp -ReferencedAssemblies 'System.Windows.Forms' -OutputAssembly $out -OutputType WindowsApplication
Write-Host "Created $out"
