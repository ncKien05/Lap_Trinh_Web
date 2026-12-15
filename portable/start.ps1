$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$app = Join-Path $root 'app'
$phpRoot = Join-Path $root 'runtime\php'
$dbRoot = Join-Path $root 'runtime\mariadb'
$dataRoot = Join-Path $root 'data'
$dbData = Join-Path $dataRoot 'mysql'
$logs = Join-Path $dataRoot 'logs'
$port = 8088; $dbPort = 3307
$dbName = 'order_management'; $dbUser = 'order_app'; $dbPassword = 'order_local_password'; $dbRootPassword = 'root_local_password'
New-Item -ItemType Directory -Force -Path $dataRoot, (Join-Path $dataRoot 'sessions'), $logs | Out-Null
$mysqld = Join-Path $dbRoot 'bin\mysqld.exe'; $mysql = Join-Path $dbRoot 'bin\mysql.exe'; $php = Join-Path $phpRoot 'php.exe'
if (-not (Test-Path $mysqld) -or -not (Test-Path $mysql) -or -not (Test-Path $php)) { throw 'Thiếu PHP hoặc MariaDB trong thư mục runtime.' }
$init = Join-Path $dbRoot 'bin\mariadb-install-db.exe'
if (-not (Test-Path $init)) { $init = Join-Path $dbRoot 'bin\mysql_install_db.exe' }
if (-not (Test-Path (Join-Path $dbData 'ibdata1'))) {
    New-Item -ItemType Directory -Force -Path $dbData | Out-Null
    if (-not (Test-Path $init)) { throw 'Không tìm thấy chương trình khởi tạo MariaDB.' }
    & $init --datadir=$dbData --password=$dbRootPassword --auth-root-authentication-method=normal 2>&1 | Out-File (Join-Path $logs 'db-init.log')
    if ($LASTEXITCODE -ne 0) { throw 'Khởi tạo MariaDB thất bại. Xem data\logs\db-init.log.' }
}
$dbLog = Join-Path $logs 'mariadb.log'
Start-Process $mysqld -ArgumentList "--datadir=$dbData --port=$dbPort --bind-address=127.0.0.1 --skip-name-resolve --log-error=$dbLog" -WindowStyle Hidden
$ready = $false
for ($i = 0; $i -lt 60; $i++) { Start-Sleep -Milliseconds 500; & $mysql --protocol=tcp -h127.0.0.1 -P$dbPort -uroot -p$dbRootPassword -e 'SELECT 1' 2>$null | Out-Null; if ($LASTEXITCODE -eq 0) { $ready = $true; break } }
if (-not $ready) { throw 'MariaDB không khởi động được. Xem data\logs\mariadb.log.' }
$sql = "CREATE DATABASE IF NOT EXISTS ``$dbName`` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci; CREATE USER IF NOT EXISTS '$dbUser'@'localhost' IDENTIFIED BY '$dbPassword'; ALTER USER '$dbUser'@'localhost' IDENTIFIED BY '$dbPassword'; GRANT ALL PRIVILEGES ON ``$dbName``.* TO '$dbUser'@'localhost'; FLUSH PRIVILEGES;"
& $mysql --protocol=tcp -h127.0.0.1 -P$dbPort -uroot -p$dbRootPassword -e $sql 2>&1 | Out-File (Join-Path $logs 'db-setup.log')
$hasTables = (& $mysql --protocol=tcp -h127.0.0.1 -P$dbPort -u$dbUser -p$dbPassword $dbName -N -e 'SELECT COUNT(*) FROM information_schema.tables WHERE table_schema=DATABASE()' 2>$null)
if ([int]$hasTables -eq 0) { Get-Content (Join-Path $app 'database.sql') | & $mysql --protocol=tcp -h127.0.0.1 -P$dbPort -u$dbUser -p$dbPassword $dbName }
$env:DB_HOST = '127.0.0.1'; $env:DB_PORT = "$dbPort"; $env:DB_NAME = $dbName; $env:DB_USER = $dbUser; $env:DB_PASS = $dbPassword
$ini = Join-Path $root 'php.ini'
(Get-Content (Join-Path $PSScriptRoot 'php.ini') -Raw).Replace('{APP_ROOT}', $root.Replace('\','/')).Replace('{PHP_ROOT}', $phpRoot.Replace('\','/')) | Set-Content $ini -Encoding ascii
Start-Process $php -ArgumentList "-c `"$ini`" -S 127.0.0.1:$port -t `"$app`"" -WorkingDirectory $app -WindowStyle Hidden
Start-Sleep -Seconds 1
Start-Process "http://127.0.0.1:$port/login.php"
