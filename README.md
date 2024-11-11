## Reticulum server for local VIA VR (Windows)

### Requirements
- [Cygwin](https://www.cygwin.com)
- [Postgres](https://www.postgresql.org/download/windows/)
- Exlixir + Erlang 
---
### Installation guide
-  [Cygwin](https://www.cygwin.com) 
	- "Core utils package" is (apperently) required for Reticulum to work
	- Make sure to remember where Cygwin is installed (because of the required PATH Varibels)
	- The following adds the required PATH varibels for Cygwin to work (if installed on C:\cygwin)
		```PowerShell
		$env:Path += ";C:\cygwin64\bin"
		```
		- To test you can try e.g. "df" in the Powershell Console 
---
- [Postgres](https://www.postgresql.org/download/windows/)
	- A postgres database with: user "postgres" and password "postgres" (which is the default created by the installer)
	- Make sure the Postgres instance on Port 5432 is running
	- "Stackbuildertools" are not nessecary
---
- Elixir + Erlang
	- For the right Version to be installed use in Powershell (in the working directory of reticulum)
	```PowerShell
	curl.exe -fsSO https://elixir-lang.org/install.bat
	
	.\install.bat elixir@1.14.3 otp@23.3.4.20
	
	$installs_dir = "$env:USERPROFILE\.elixir-install\installs"
	
	$env:PATH = "$env:USERPROFILE\.elixir-install\installs\otp\23.3.4.20\bin;$env:PATH"
	
	$env:PATH = "$env:USERPROFILE\.elixir-install\installs\elixir\1.14.3-otp-23\bin;$env:PATH"
	
	iex.bat
	```
	- After that you can use "mix" in the console and install "hex" which is required to eventually build dependencys
		```PowerShell
		mix
		```
		- If this steps fails because of Powershell refusing to execute Scripts open a Powershellconsole as administrator and use
			```PowerShell
			Set-ExecutionPolicy -ExecutionPolicy Unrestricted -force
			```
	- Also check if the dependencys nessecary are installed correctly (they should be already contained in the git repository)
	```PowerShell
	mix deps.get
	```
	- Now use mix ecto.create to automatically create a postgres database called ret_dev
		```PowerShell
		mix ecto.create
		```
		- If this steps fails you should check if postgres is running, if a database called postgres is active and if the user postgres exists with the password "postgres"
			- If it still fails create the ret_dev base database manually in the psql
				```psql
				ALTER USER postgres WITH PASSWORD 'postgres';
				create database ret_dev;
				```
	- ~~Now create a folder called storage/dev in the root irectory of Reticulum~~
---
Now Reticulum can be started with:
```PowerShell
mix phx.server
```

### Troubleshooting


### Explanation