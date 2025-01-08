#Prep PATH
$env:Path += ";C:\cygwin64\bin"
$installs_dir = "$env:USERPROFILE\.elixir-install\installs"	
$env:PATH = "$env:USERPROFILE\.elixir-install\installs\otp\23.3.4.20\bin;$env:PATH"
$env:PATH = "$env:USERPROFILE\.elixir-install\installs\elixir\1.14.3-otp-23\bin;$env:PATH"
$env:MIX_ENV = "dev"
$UserHome = $env:USERPROFILE
$env:MIX_HOME = "$UserHome\.mix"
$env:MIX_ARCHIVES = "$UserHome\.mix\archives"


#Start Checks
cd scripts\Windows
Write-Host "Starting checks for Reticulum" -ForegroundColor Yellow
&"$PWD\CheckInstallation.ps1"
if($LASTEXITCODE -eq 1)
{
    cd .. 
    cd ..
    Write-Host "Checks successfull. Trying to start Reticulum..." -ForegroundColor Green
    mix ecto.create
    mix phx.server
}
else
{
    Write-Host "Checks failed please look at the Output." -ForegroundColor Red
}