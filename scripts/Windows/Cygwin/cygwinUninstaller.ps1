# Stop all Cygwin-related processes
Get-Process | Where-Object { $_.Name -like "bash" -or $_.Name -like "mintty" -or $_.Path -like "*cygwin*" } | Stop-Process -Force

# Define the installation folder
$cygwinRoot = "C:\cygwin64"  

# Ensure the folder exists before attempting deletion
if (Test-Path $cygwinRoot) {
    Remove-Item -Recurse -Force -Path $cygwinRoot
    Write-Host "Cygwin installation folder removed successfully."
} else {
    Write-Host "Cygwin folder not found. It may have already been removed."
}

# Remove Cygwin desktop shortcut
$desktopShortcut = "$([Environment]::GetFolderPath('Desktop'))\Cygwin.lnk"
if (Test-Path $desktopShortcut) {
    Remove-Item $desktopShortcut -Force
    Write-Host "Cygwin desktop shortcut removed."
}

# Remove Cygwin Start menu shortcut
$startMenuShortcut = "$([Environment]::GetFolderPath('Programs'))\Cygwin\Cygwin.lnk"
if (Test-Path $startMenuShortcut) {
    Remove-Item $startMenuShortcut -Force
    Write-Host "Cygwin Start menu shortcut removed."
}




