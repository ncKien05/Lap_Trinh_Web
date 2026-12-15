$ErrorActionPreference = 'SilentlyContinue'
Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -match 'php.exe.*-S 127\.0\.0\.1:8088' -or $_.CommandLine -match 'mariadb|mysqld.exe.*--port=3307' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
