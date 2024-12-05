cd ..
cd ..
# Check if any of the specified folders exist
$source = "$PWD\Dependencys"
$destination = ".\"
$foldersToCheck = @("_build", "deps", "priv")

foreach ($folder in $foldersToCheck)
{
    $fullPath = Join-Path -Path $destination -ChildPath $folder
    if (Test-Path $fullPath) 
    {
        Write-Host "WARNING: Folder '$folder' already exists in 'viavr-reticulum\'. The Script will delete this Folder." -ForegroundColor Yellow
        Remove-Item -Path $destination\$folder -Recurse -Force
    }
}


Write-Output "Unpacking Dependencys"
Expand-Archive -Path ".\Dependencys.zip" -DestinationPath ".\"
Write-Output "Dependencys Unpacked. Moving..."

#Check if the source exists and contains directories
if (Test-Path $source) {
    $directories = Get-ChildItem -Path $source -Directory

    if ($directories.Count -gt 0) {
        # Move directories if any are found
        $directories | ForEach-Object {
            Write-Host "Moving folder: $($_.FullName) to $destination"
            Move-Item -Path $_.FullName -Destination $destination
        }
    } else {
        Write-Host "No directories found in $source."
    }
} else {
    Write-Host "Source path $source does not exist."
}

Write-Output "Dependencys in place. Deleting old unpacked Dependency Folder"

Remove-Item -Path $source -Recurse -Force

Write-Output "Finished unpacking"

cd ".\scripts\Windows"