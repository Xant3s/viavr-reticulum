# Define paths for Cygwin and PostgreSQL installations
$cygwinPath = "C:\cygwin64"  # Replace with your Cygwin installation path
$postgresPath = "C:\Program Files\PostgreSQL\16\bin"  # Replace with your PostgreSQL installation path

$postgresPort = 5432  # Default PostgreSQL port

#Path var for cygwin and elixir to check
$env:Path += ";C:\cygwin64\bin"
$installs_dir = "$env:USERPROFILE\.elixir-install\installs"
$env:PATH = "$env:USERPROFILE\.elixir-install\installs\otp\23.3.4.20\bin;$env:PATH"
$env:PATH = "$env:USERPROFILE\.elixir-install\installs\elixir\1.14.3-otp-23\bin;$env:PATH"


<# 
!Isnt Required anymore (probably) 02.12.2024
#Check for Executionpolicy 
# Function to check if the script is running as Administrator
function Check-Admin 
{
    return ([bool](New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator))
}
# Function to relaunch the script as Administrator (if needed)
function Relaunch-AsAdmin 
{
    Write-Host "This action requires administrative privileges. Relaunching as Administrator..."
    Start-Process -FilePath "powershell.exe" -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$($MyInvocation.MyCommand.Path)`"" -Verb RunAs
    exit # Exit the current script to let the elevated instance handle the task
}
$currentPolicy = Get-ExecutionPolicy
# Check if the execution policy is not "Unrestricted" or "RemoteSigned"
if($currentPolicy -ne "RemoteSigned" -and $currentPolicy -ne "Unrestricted") 
{
    Write-Host "Current execution policy is $currentPolicy. Restarting as admin to change..." -ForegroundColor Red 

    # Check if we have admin privileges
    if (-not (Check-Admin)) 
    {
        Relaunch-AsAdmin # Relaunch with admin privileges if needed
    }

    # Change the execution policy (this runs after elevation if needed)
    Set-ExecutionPolicy -ExecutionPolicy Unrestricted -Force
    Write-Host "Execution policy successfully changed..."
}
else
{
    Write-Host "$currentPolicy is the current ExecutionPolicy." -ForegroundColor Green
} 
#>


# Function to check if a folder exists
function Check-FolderExists 
{
    param 
    (
        [string]$folderPath,
        [string]$softwareName
    )

    if (Test-Path $folderPath) 
    {
        Write-Host "$softwareName is installed at '$folderPath'." -ForegroundColor Green
        return $true
    } 
    else 
    {
        Write-Host "$softwareName is NOT installed." -ForegroundColor Red
        return $false
    }
}
# Function to check if a specific port is open
function Check-Port 
{
    param 
    (
        [int]$port,
        [string]$serviceName
    )

    $portOpen = Test-NetConnection -ComputerName "localhost" -Port $port -InformationLevel Quiet
    if ($portOpen) 
    {
        Write-Host "$serviceName is running on port $port." -ForegroundColor Green
        return $true
    } 
    else 
    {
        Write-Host "$serviceName is NOT running on port $port." -ForegroundColor Red
        return $false
    }
}

# Function to check if a command is available
function Check-Command 
{
    param 
    (
        [string]$command,
        [string]$softwareName
    )

    try 
    {
        & $command --help > $null 2>&1
        Write-Host "$softwareName command '$command' is available." -ForegroundColor Green
        return $true
    } 
    catch 
    {
        Write-Host "$softwareName command '$command' is NOT available." -ForegroundColor Red
        return $false
    }
}

# Check Cygwin installation and 'df' command
if (Check-FolderExists -folderPath $cygwinPath -softwareName "Cygwin") 
{
    if(Check-Command -command "df" -softwareName "Cygwin")
    {} #Just comes because the cygwin folder would be stuck there
}
else 
{
    Write-Host "Running Cygwin installation script..." -ForegroundColor Yellow
    & "$PWD\Cygwin\cygwinInstaller.ps1"
    if (Check-FolderExists -folderPath $cygwinPath -softwareName "Cygwin") 
    {
        if(Check-Command -command "df" -softwareName "Cygwin"){ cd ..}
        else
        {
            Write-Host "The nessecary commands from Cygwin are not functioning correctly despite Cygwin beeing installed. Exiting..." --ForegroundColor Red
            Exit 1
        }
    }
    else
    {
        Write-Host "Couldnt install cygwin correctly. Exiting..." --ForegroundColor Red
        Exit 2
    }
   
}


# Check PostgreSQL installation and port
if (Check-FolderExists -folderPath $postgresPath -softwareName "PostgreSQL") 
{
    if(Check-Port -port $postgresPort -serviceName "PostgreSQL")
    {}
}
else 
{
    Write-Host "Running Postgres installation script..." -ForegroundColor Yellow
    & "$PWD\Postgres\pgresInstaller.ps1"
    if (Check-FolderExists -folderPath $postgresPath -softwareName "PostgreSQL") 
    {
        if(Check-Port -port $postgresPort -serviceName "PostgreSQL"){ cd ..}
        else
        {
            Write-Host "The Postgres port:5432 isnt open on this machine despite Postgres beeing installed. Exiting..." --ForegroundColor Red
            Exit 3
        }
    }
    else
    {
        Write-Host "Couldnt install Postgres correctly. Exiting..." -ForegroundColor Red
        Exit 4
    }
   
}

# Check if Elixir is installed
function Check-ElixirInstalled 
{
    try 
    {
        & elixir --version > $null 2>&1  # Run the 'elixir' command and suppress output
        Write-Host "Elixir is installed and available in the PATH." -ForegroundColor Green
        return $true
    } 
    catch 
    {
        Write-Host "Elixir is NOT installed or not in the PATH." -ForegroundColor Red
        return $false
    }
}
if(Check-ElixirInstalled)
{}
else
{
    Write-Host "Running Elixir installation script..." -ForegroundColor Yellow
    curl.exe -fsSO https://elixir-lang.org/install.bat
    .\install.bat elixir@1.14.3 otp@23.3.4.20
    if(Check-ElixirInstalled){}
    else
    {
        Write-Host "Couldnt Install Elixir/OTP correctly. Exiting..." --ForegroundColor Red
        Exit 5
    }
    
    Write-Host "Installing the package manager for elixir called hex ... " -ForegroundColor Cyan

    # Dynamically resolve the user's home directory
    $UserHome = $env:USERPROFILE

    # Set MIX_HOME and MIX_ARCHIVES explicitly
    $env:MIX_HOME = "$UserHome\.mix"
    $env:MIX_ARCHIVES = "$UserHome\.mix\archives"

    # Ensure the directories exist
    if (-not (Test-Path -Path $env:MIX_HOME)) {
        New-Item -ItemType Directory -Path $env:MIX_HOME -Force
    }
    if (-not (Test-Path -Path $env:MIX_ARCHIVES)) {
        New-Item -ItemType Directory -Path $env:MIX_ARCHIVES -Force
    }

    # Install Hex
    mix local.hex --force
    
    Write-Host "Elixir/Erlang installation complete." -ForegroundColor Green 
}


#Now Checking if the Dependency Folders Exist
cd ..
cd ..
# Check if any of the specified folders exist
$source = "$PWD\Dependencys"
$destination = ".\"
$foldersToCheck = @("_build", "deps", "priv")

$UnpackDeps = $false
foreach ($folder in $foldersToCheck)
{
    $fullPath = Join-Path -Path $destination -ChildPath $folder
    if (Test-Path $fullPath) 
    {
        Write-Host "Folder '$folder' exists in 'viavr-reticulum\'." -ForegroundColor Green
    }
    else
    {
        Write-Host "Folder '$folder' dosent exist in 'viavr-reticulum\'." -ForegroundColor Red
        $UnpackDeps = $true     
    }
}
cd ".\scripts\Windows"
if($UnpackDeps)
{
    Write-Host "Unpacking dependencys ..." -ForegroundColor Yellow
    & "$PWD\UnzipCopyDeps.ps1"
    $UnpackDeps = $false
    cd ..
    cd ..
    foreach ($folder in $foldersToCheck)
    {
        $fullPath = Join-Path -Path $destination -ChildPath $folder
        if (Test-Path $fullPath) 
        {
            Write-Host "Folder '$folder' exists in 'viavr-reticulum\'." -ForegroundColor Green
        }
        else
        {
            Write-Host "Folder '$folder' dosent exist in 'viavr-reticulum\'." -ForegroundColor Red
            $UnpackDeps = $true;      
        }
    }
    cd ".\scripts\Windows"
    if($UnpackDeps)
    {
        Write-Host "Something went wrong unpacking the dependecys. Exiting script..." -ForegroundColor Red
        Exit 6
    }
}

Exit 0
