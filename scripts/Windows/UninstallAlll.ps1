Write-Host "Cygwin" -ForegroundColor Yellow
&"$PWD\Cygwin\cygwinUninstaller.ps1"

Write-Host "Postgres" -ForegroundColor Yellow
&"$PWD\Postgres\pgresUninstall.ps1"

Write-Host "Elixir" -ForegroundColor Yellow
&Remove-Item -Path "$env:USERPROFILE\.elixir-install\" -Recurse -Force