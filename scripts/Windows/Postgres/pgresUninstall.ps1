# Step: Uninstall Postgres
Write-Output "Uninstalling PostgreSQL..."

$postgresVersion = "16" # Change to the installed version
$uninstallerPath = "C:\Program Files\PostgreSQL\$postgresVersion\uninstall-postgresql.exe"

if (Test-Path $uninstallerPath) {
    Write-Output "Starting PostgreSQL uninstallation... This will take a while without any popup"
    Start-Process -FilePath $uninstallerPath -ArgumentList "--mode unattended" -Wait -Verb RunAs
    Write-Output "PostgreSQL uninstalled successfully."
} else {
    Write-Error "Uninstaller not found at $uninstallerPath. Please check the installation path."
}