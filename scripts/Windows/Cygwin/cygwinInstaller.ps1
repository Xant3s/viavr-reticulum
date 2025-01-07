# Get the current directory
$currentPath = (Get-Location).Path

# Check if the current path does not end with "Cygwin"
if (-not ($currentPath -like "*\Cygwin")) 
{
    # Change to the Cygwin directory
    Set-Location -Path "Cygwin\"
    Write-Host "Changed directory to Cygwin" -ForegroundColor Green
} 
else 
{
    Write-Host "Already in the Cygwin directory" -ForegroundColor Yellow
}


# Step: Downloading Cygwin
$cygwinURL = "https://cygwin.com/setup-x86_64.exe"
try
{
    Invoke-WebRequest -Uri $cygwinURL -OutFile ".\cygwinInstall.exe" -UseBasicParsing
}catch
{
    Write-Output "Failed to Download Cygwin. Aborting..."
    return
}
Write-Output "Download successfull."

# Step: Install Cygwin
Write-Output "Installing Cygwin..."

$cygwinRoot = "C:\cygwin64"
$cygwinSetup = ".\cygwinInstall.exe"
$localPackageDir = (Resolve-Path -LiteralPath ".\cygwin_packages").Path


Start-Process -FilePath $cygwinSetup -ArgumentList @(
    "--quiet-mode",
    "--no-startmenu",
    "--no-desktop",
    "--no-shortcuts",

    "--root", "`"$cygwinRoot`"",
    "--no-admin",
    #"--local-install", uncomment if local package should be used
    "--local-package-dir", "`"$localPackageDir`"",
    "--site", "http://cygwin.mirror.constant.com",
    "--packages", "coreutils"
) -Wait -NoNewWindow


#If Other Packages need to be installed uncomment:
#$packageToDownload = "coreutils"
#Start-Process -FilePath "$cygwinSetup" -ArgumentList @(
#    "--quiet-mode",
#    "--no-admin",
#    "--download",            # Download packages only
#    "--local-package-dir", "`"$PWD\cygwin_packages`"",
#    "--site", "http://cygwin.mirror.constant.com",
#    "--packages", "packageToDownload"
#) -Wait -NoNewWindow