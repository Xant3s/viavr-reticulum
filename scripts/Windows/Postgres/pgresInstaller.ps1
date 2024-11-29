# Get the current directory
$currentPath = (Get-Location).Path

# Check if the current path does not end with "Cygwin"
if (-not ($currentPath -like "*\Postgres")) 
{
    # Change to the Cygwin directory
    Set-Location -Path "Postgres\"
    Write-Host "Changed directory to Postgres" -ForegroundColor Green
} 
else 
{
    Write-Host "Already in the Postgres directory" -ForegroundColor Yellow
}


# Step: Downloading Postgres
$postgresURL = "https://get.enterprisedb.com/postgresql/postgresql-16.6-1-windows-x64.exe"
try
{
    Invoke-WebRequest -Uri $postgresURL -OutFile ".\pgres.exe" -UseBasicParsing
}catch
{
    Write-Output "Failed to Download Postgres. Aborting..."
    return
}
Write-Output "Download successfull."

# Step: Install PostgreSQL
Write-Output "Installing PostgreSQL... "
Write-Output "A Pop up for admin rights will come shortly."
Write-Output "After that the installation will take a while."

$postgresInstaller = ".\pgres.exe"

Start-Process -FilePath $postgresInstaller -ArgumentList `
"--superpassword `"postgres`" --mode unattended --unattendedmodeui minimal --datadir `"C:\Program Files\PostgreSQL\16\data`" --serverport 5432 "`
-Wait #-Verb RunAs

$postgresRoot = "C:\Program Files\PostgreSQL\16"
# Verify PostgreSQL installation
if (-Not (Test-Path "$postgresRoot\bin\psql.exe")) {
    Write-Error "PostgreSQL installation failed. Exiting script."
    Exit 1
}
Write-Output "psql.exe. Found Installation Complete"