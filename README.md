## Reticulum server for local VIA VR (Windows)

### Installation Guide

In the root folder of Reticulum, execute either `run_check_install.ps1` if you only want to install the dependencies without starting Reticulum, or `run_Windows_Reticulum.ps1` if you also want to start Reticulum afterward.

#### What Does the Installation/Check Script Do?

- First, it sets all necessary PATH variables for Reticulum to work. Afterward, it executes `scripts/Windows/CheckInstallation.ps1` and waits for the script to conclude with an exit code of either `0` or `1`. To determine the exit code, it checks the `$LASTEXITCODE` variable in PowerShell.
    - **If the `CheckInstallation` script is successful (Exit code `1`)**, it proceeds to start Reticulum by running `mix ecto.create` (which sets up the PostgreSQL database, if not already done) and `mix phx.server` (which starts Reticulum).
    - **If the script is unsuccessful (Exit code `0`)**, it simply exits.

##### The `CheckInstallation` Script

- After setting the necessary PATH variables again, it checks the current `ExecutionPolicy`.
    - This policy might prevent certain PowerShell actions necessary for the installation. If the script detects a policy other than `RemoteSigned` or `Unrestricted`, it restarts itself with administrator rights to set the policy accordingly.
        - **Note:** This is the only time the script should require administrator rights.
- Next, it checks if the Cygwin folder exists at `C:\cygwin64`.
    - **If the folder does not exist**, the script executes `scripts/Windows/Cygwin/cygwinInstaller.ps1`, which downloads the Cygwin installer and tries to install only the necessary package under the specified location.
    - **If the folder exists**, the script also verifies if the `df` command is available in the current shell environment. Reticulum relies on the `df` command to function properly, which is why Cygwin needs to be installed.
- Next, it checks if the PostgreSQL folder exists at `C:\Program Files\PostgreSQL\16\bin`.
    - Similar to the Cygwin check, if the folder does not exist, it executes `scripts/Windows/Postgres/pgresInstaller.ps1`, which downloads the installer and attempts to install PostgreSQL.
    - If the folder exists, the script checks whether the PostgreSQL port `5432` is available on `localhost`. This step ensures compatibility, as Reticulum relies on this port.
- If both the Cygwin and PostgreSQL checks are successful, the script verifies if `elixir --version` is available in the current PowerShell environment.
    - If this check fails, it attempts to install Elixir. The script automates the process outlined in the **"Elixir & Erlang"** section of the **"Installation Guide (Without Script)"**.
- Finally, the script checks if the folders `_build`, `priv`, or `deps` exist in the Reticulum root folder.
    - If it does not find all of these folders, it deletes any that are present, unpacks the `Dependencies.zip` file, and moves the unpacked `_build`, `priv`, and `deps` folders to the root directory.

#### Notes on the Installation/Check Script:

- Due to limitations on the testing machines, it is currently untested whether the `ExecutionPolicy` test feature works as intended.
- The script uses `cygwin.mirror.constant.com` to install the Cygwin package. If this mirror becomes unavailable, the script will not be able to install Cygwin.
- It installs PostgreSQL version `16`. If any other working PostgreSQL installations are present, the script cannot recognize them.
    - Additionally, the PostgreSQL installer sets `--superpassword "postgres"`, which is required for Reticulum to function. This feature has not been tested.
- It is currently unknown whether the script can reliably execute without requiring administrator rights.

### Installation guide (without Script)
---
### Requirements
- [Cygwin](https://www.cygwin.com)
- [Postgres](https://www.postgresql.org/download/windows/)
- Exlixir + Erlang 
---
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

---
### Explanation

[Reticulum](https://github.com/Hubs-Foundation/reticulum) is, at its core, a web server written in [Elixir](https://elixir-lang.org) and built using the [Phoenix Framework](https://www.phoenixframework.org). It was developed by Mozilla to enable their Hubs ecosystem. Reticulum facilitates communication between various systems within Hubs and provides essential services for the ecosystem. For the VIA-VR project, the most relevant functionality is the model-loading and caching system from the [Sketchfab 3D Web Library](https://sketchfab.com/feed), which is integrated into the [Spoke Scene Editor](https://github.com/Hubs-Foundation/Spoke) used in VIAVR.

---
#### Is Reticulum still in active development?

No, at least not by Mozilla, since they [deprecated their Hubs ecosystem](https://support.mozilla.org/en-US/kb/end-support-mozilla-hubs). Although Mozilla transferred control of the codebase to the [community](https://hubsfoundation.org), it should be noted that the Hubs Foundation has not significantly revised or updated the system as of November 2024. Therefore, the Reticulum codebase has some limitations:

- **Aging core codebase:**
    - The codebase is around five years old and relies on outdated Elixir packages and environments (Elixir 1.14, OTP 23.4).
- **Designed primarily for Linux-like environments:**
    - For example, the system uses Bash scripts for tasks such as checking available disk space, making it challenging to run on non-Linux platforms. Thats the reason why cygwin is nessecary on windows platforms to run reticulum.
    - This is also why we rely on precompiled folders created on Linux, as compiling the system on Windows is notably difficult.

---
#### Things to Note When Compiling Reticulum

- **Do not use Windows to compile**: Use a Linux environment, such as [Ubuntu](https://ubuntu.com/download).
- **Use a version management tool**: Tools like [asdf](https://asdf-vm.com/guide/getting-started.html) or a script to fetch the correct versions of Elixir/Erlang OTP (like the one used to run Reticulum on Windows) are highly recommended. Reticulum will not compile if incorrect versions of Elixir/Erlang OTP are installed.
- **Set the correct environment variable**: Ensure you are using `$MIX_ENV = dev`; otherwise, Reticulum may try to compile in the "prod" environment, which requires valid SSL certificates.
    - After compilation, the `_build` and `deps` folders will contain the compiled packages.
    - Note: The Reticulum package (`ret`) gets recompiled whenever a configuration file changes, but this should not cause any issues.

---

#### How to Configure Reticulum for VIA VR

- **Main configuration file**: Reticulum's primary configuration file is `config/dev.exs`. Key settings include:
    - **`sketchfab_api_key`**: Location of the Sketchfab API.
    - **Host and proxy settings**:
        - The `host` and `cors_proxy_host` variables are set to `"localhost"` by us. If Reticulum needs to run on an external system, these values must be updated to the appropriate IP address or DNS entry.
    - **Listening ports**:
        - Reticulum mainly listens on port `4000`. Adjust these settings as needed.
    - **HTTPS in development**:
        - Even in the development environment, Reticulum enforces HTTPS. However, it will accept self-signed certificates without issues. The configuration file specifies where Reticulum looks for these certificate files. This is why the `priv` folder is included in the dependency package.
---
#### Reticulum's Main Functionality for VIA VR

- **Dependency on Sketchfab Model Loading/Caching**:  
    A significant concern with Reticulum in the context of VIA VR is its reliance on the Sketchfab model loading and caching functionality for Spoke.
    - There is a risk that this implementation may cease to work in the future (e.g., if Sketchfab changes its API).
    - Therefore, it could be prudent to document an entry point for how Reticulum achieves this functionality to potentially reverse-engineer or adapt it if necessary.
- **Understanding the Sketchfab Model Retrieval Process**:  
    When Spoke sends a request to Reticulum to retrieve a Sketchfab model, this request is handled by a function named `sketchfab_search`, located in the `lib/ret/media_search.ex` file.
    - This function is part of the `Ret.MediaSearch` module, which is managed by the `Api.V1.MediaSearchController`.
    - It is generally advised to search for the term "sketchfab" in Reticulum's codebase to identify other relevant code entries related to this functionality.
- **Thumbnail Retrieval with Imgproxy**:  
    Reticulum outsources the thumbnail retrieval for Sketchfab models to another service described in the codebase as `imgproxy`.
    - In this context, `imgproxy` (or the "thumbnail server" when used exclusively for Sketchfab) is implemented via [VIAVR-Nearspark](https://gitlab2.informatik.uni-wuerzburg.de/GE/Dev/ViaVR/editor/viavr-nearspark).
    - The function responsible for handling these requests to the image proxy is named `imgproxy_proxy`, which can be found in `lib/ret_web/controllers/page_controller.ex`.

---

### Uninstalling Reticulum Dependencies

- To uninstall the Reticulum dependencies, primarily `Cygwin`, `PostgreSQL`, and Elixir, you can execute the `UninstallAll.ps1` script located under `scripts\Windows\`.
    - Note: The script may throw an error related to `Cygwin` but will proceed with the uninstallation regardless. This occurs because it checks if any processes relying on Cygwin are active and attempts to terminate them. If it cannot, it throws an error but continues.
    - Only `PostgreSQL` has a proper uninstaller that can be called. For `Cygwin` and `Elixir`, the script simply removes the corresponding folders.


---
### Troubleshooting

