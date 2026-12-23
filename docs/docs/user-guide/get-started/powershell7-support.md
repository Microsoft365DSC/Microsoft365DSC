# PowerShell 7+ support

Microsoft365DSC requires PowerShell 7.6 or higher to be installed on the machine. The module and all of its resources are written against PowerShell 7, and every cmdlet of the module has to be run from a PowerShell 7 console. You can download the latest release from [aka.ms/powershell-release](https://aka.ms/powershell-release).

If you start a session with an older PowerShell version, or with Windows PowerShell, the module emits a warning at import time telling you which version is running and what is supported in that session.

## Windows PowerShell and the Local Configuration Manager

There is one scenario in which Windows PowerShell 5.1 is still involved: applying or testing a compiled configuration through the Local Configuration Manager, using `Start-DscConfiguration` and `Test-DscConfiguration`. The classic LCM only runs on Windows PowerShell.

In that case, the resources do not execute on Windows PowerShell. Each resource method detects the edition it runs on and relays the call into a PowerShell 7 session on the same machine, then rebuilds the typed result from what comes back. PowerShell 7 therefore still has to be installed and reachable, even when the LCM drives the module.

Two things have to be in place for the relay to work:

* WinRM has to be configured, and the `PowerShell.7` session configuration has to be registered. Run `Enable-PSRemoting -Force -SkipNetworkProfileCheck` from an elevated **PowerShell 7** console to register it.
* The LCM resolves the module through the Windows PowerShell module path. If you drive the module through the LCM, Microsoft365DSC has to be available under `C:\Program Files\WindowsPowerShell\Modules\Microsoft365DSC` as well. Its dependencies are only needed in PowerShell 7.

Everything else, including `Export-M365DSCConfiguration`, `Update-M365DSCDependencies`, `New-M365DSCDeltaReport` and `Assert-M365DSCBlueprint`, runs directly on PowerShell 7 and needs no Windows PowerShell at all.

!!! note
    Compile your configuration with `Invoke-M365DSCConfigurationBuild -Path .\M365TenantConfig.ps1` from a PowerShell 7 console. It keeps properties whose value is an empty array in the resulting MOF file. Executing the configuration script directly in PowerShell 7 uses the `PSDesiredStateConfiguration` 2.x module, which omits these properties. In that case, compile the configuration in Windows PowerShell 5.1 instead.

## Installing the module and its dependencies

If you plan to use the LCM, install Microsoft365DSC from an elevated Windows PowerShell console. Installed for all users, the module is found by both Windows PowerShell and PowerShell 7:

```powershell
Install-Module Microsoft365DSC -Scope AllUsers -Force
```

Without the LCM, you can install the module from an elevated PowerShell 7 console instead.

Then install the dependencies from an elevated PowerShell 7 console:

```powershell
Update-M365DSCDependencies
```

`Update-M365DSCDependencies` reads the dependency list that ships with the module and installs the pinned versions. Run it after every update of the module. The dependencies are not needed in Windows PowerShell, so you don't have to run it there.
