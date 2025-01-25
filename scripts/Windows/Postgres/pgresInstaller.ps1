function Download-File {
    param (
        [string]$url,
        [string]$destination
    )

    Write-Host "Attempting to download from: $url"

    # Try using BitsTransfer
    try {
        Write-Host "Using BitsTransfer..."
        $transferJob = Start-BitsTransfer -Source $url -Destination $destination -Asynchronous
        Wait-BitsTransfer -BitsJob $transferJob
        Write-Host "Download completed using BitsTransfer." -ForegroundColor Green
        return
    } catch {
        Write-Host "BitsTransfer failed: $_" -ForegroundColor Red
    }

    # Try using WebClient if BitsTransfer fails
    try {
        Write-Host "Using WebClient..."
        $webClient = New-Object System.Net.WebClient
        $webClient.DownloadFile($url, $destination)
        Write-Host "Download completed using WebClient." -ForegroundColor Green
        return
    } catch {
        Write-Host "WebClient failed: $_" -ForegroundColor Red
    }

    # Finally, try using Invoke-WebRequest if both above methods fail
    try {
        Write-Host "Using Invoke-WebRequest..."
        Invoke-WebRequest -Uri $url -OutFile $destination
        Write-Host "Download completed using Invoke-WebRequest." -ForegroundColor Green
        return
    } catch {
        Write-Host "Invoke-WebRequest failed: $_" -ForegroundColor Red
        Write-Host "All download methods failed." -ForegroundColor Red
    }
}


# Get the current directory
$currentPath = (Get-Location).Path

# Check if the current path does not end with "Postgres"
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
$postgresInstaller = "pgres.exe"
if (-not (Test-Path $postgresInstaller))
{
    try
    {
        Write-Host "Starting Postgres installer download. This will take a while."
        Download-File -url $postgresURL -destination $postgresInstaller
    }catch
    {
        Write-Output "Failed to Download Postgres. Aborting..."
        return
    }
    Write-Output "Download successfull."
}
else
{
    Write-Host "$postgresInstaller already downloaded" -ForegroundColor Green
}


# Step: Install PostgreSQL
Write-Output "Installing PostgreSQL... "
#Write-Host "A Pop up will come shortly that must be agreed to in time therefore a pause." -ForegroundColor Yellow
#Pause
Write-Output "The postgres Installation will also take a while to complete."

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