## Reticulum server for local VIA VR (Windows)

### Requirements
- [Cygwin](https://www.cygwin.com)
- [Postgres](https://www.postgresql.org/download/windows/)
- Exlixir + Erlang 
---
### Installation guide
-  Cygwin 
	- Download from [Cygwin](https://www.cygwin.com).
	- The "Core Utils Package" is required for Reticulum to work.
	- Note where Cygwin is installed (important for setting required PATH variables).
	- Add the following to your PATH if Cygwin is installed in `C:\cygwin64`:
		```PowerShell
		$env:Path += ";C:\cygwin64\bin"
		```
		- To test, try running a Cygwin command, such as `df`, in PowerShell.
---
- Postgres
	- Download from [PostgreSQL](https://www.postgresql.org/download/windows/).
	- Ensure a PostgreSQL database with user `"postgres"` and password `"postgres"` is created (this is usually the default).
	- Confirm that the PostgreSQL instance on port 5432 is running.
	- The "Stack Builder" tools are not necessary.
---
- Elixir + Erlang
	- Unpack the `Dependencies.zip` folder and place its contents (folders `_build`, `deps`, and `priv`) in the root directory of Reticulum.
	- To install the correct Elixir and Erlang versions, run the following in PowerShell in the Reticulum root directory:
	```PowerShell
	curl.exe -fsSO https://elixir-lang.org/install.bat
	
	.\install.bat elixir@1.14.3 otp@23.3.4.20
	
	$installs_dir = "$env:USERPROFILE\.elixir-install\installs"
	
	$env:PATH = "$env:USERPROFILE\.elixir-install\installs\otp\23.3.4.20\bin;$env:PATH"
	
	$env:PATH = "$env:USERPROFILE\.elixir-install\installs\elixir\1.14.3-otp-23\bin;$env:PATH"

	$env:MIX_ENV = "dev"
	
	```
	- In the same Console install Hex and Rebar (required for managing dependencies):
		```PowerShell
		mix local.hex
		mix local.rebar
		```
		- If this step fails due to PowerShell restrictions, open PowerShell as Administrator and run:
			```PowerShell
			Set-ExecutionPolicy -ExecutionPolicy Unrestricted -force
			```
	- Confirm all necessary dependencies are installed (they should be included in the .zip `deps` folder):
	```PowerShell
	mix deps.get
	```
	- To create the PostgreSQL database `ret_dev`, run:
		```PowerShell
		mix ecto.create
		```
		- **Warning:** Make sure `$env:MIX_ENV = "dev"` is set in PowerShell to prevent re-compilation of the `_build` folder, which could cause you to re-download the entire project.
		- If this step fails, verify that PostgreSQL is running, that a database named `postgres` exists, and that the `postgres` user has the password `"postgres"`.
			- If issues persist, manually create the `ret_dev` database in the PostgreSQL shell:
				```psql
				ALTER USER postgres WITH PASSWORD 'postgres';
				create database ret_dev;
				```
---
### Starting Reticulum

Once setup is complete, start Reticulum with:
```PowerShell
mix phx.server
```

If you closed the project and want to restart it later, re-add the required PATH variables if they are not set as system variables. In PowerShell (from the Reticulum root directory):
```PowerShell
$env:Path += ";C:\cygwin64\bin"
$installs_dir = "$env:USERPROFILE\.elixir-install\installs"
	
$env:PATH = "$env:USERPROFILE\.elixir-install\installs\otp\23.3.4.20\bin;$env:PATH"
	
$env:PATH = "$env:USERPROFILE\.elixir-install\installs\elixir\1.14.3-otp-23\bin;$env:PATH"

$env:MIX_ENV = "dev"
```

Then start the server:
```PowerShell
mix phx.server
```

### Troubleshooting


### Explanation