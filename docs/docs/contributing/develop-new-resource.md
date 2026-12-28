# Developing new resources

Before getting ready to contribute a resource to the project, make sure you've read and followed the steps described in [Setting up your Environment to Contribute to the Project](getting-started.md).

## Select the Resource to Add

DSC resources need to support CRUD operations, meaning that we need to be able to read them, create (or set) instances of them, update them and sometimes remove them. In that regards, your first step in selecting a resource to add should be to make sure there are associated PowerShell cmdlets (or APIs) available to support your resource.

For example, the SCComplianceCase resource has the following cmdlets available in the Security and Compliance Powershell module: **New-ComplianceCase**, **Set-ComplianceCase**, **Get-ComplianceCase** and **Remove-ComplianceCase**. It is therefore a candidate to be added as a resource to the project.

A few rules also apply to your resource selection:

* Some cmdlets in the Exchange and Security and Compliance modules are only available to certain SKUs. You will need to make sure that executing a configuration that uses your resource against a SKU that doesn't support its underlying cmdlets or API is gracefully handled, and does not throw a blocking error.

## Create the Resource Files

The best way to get started here is to simply copy an existing resource, and then to rename and modify it. All resources are found under **/Modules/Microsoft365DSC/DscResources**. Each resource is represented by a folder containing a .psm1 file which holds the resource class, and a readme.md file which describes what the resource is for.

The folder and module files need to be named based on the following pattern:

* Need to start with **MSFT_** to indicate that this is for a project under the Microsoft organization.
* Need to then contain letters representing the workload associated to the resource (EXO for Exchange Online, SPO for SharePoint Online, OD for OneDrive, SC for Security and Compliance, TEAMS for teams, and O365 for generic admin resources).
* The rest of the name should normally follow the same naming convention as the cmdlet it represents. For example, because the cmdlet to create a new compliance case is New-ComplianceCase, the associated resource would be named **MSFT_SCComplianceCase**.

The class inside the file carries the same name without the **MSFT_** prefix, and derives from **M365DSCResourceBase**:

```powershell
using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class SCComplianceCase : M365DSCResourceBase
{
}
```

## Start with the Properties

Now that you've identified what resource you wish to work on, take a look at the documentation for the associated cmdlets or APIs. For example, the MSFT_SCComplianceCase cmdlet information is found at [https://docs.microsoft.com/en-us/powershell/module/exchange/policy-and-compliance-ediscovery/new-compliancecase?view=exchange-ps](https://docs.microsoft.com/en-us/powershell/module/exchange/policy-and-compliance-ediscovery/new-compliancecase?view=exchange-ps).

Take a look at the list of parameters and figure out which one should be implemented by your resource. For the Compliance Case example, the documentation lists the following properties:

```powershell
New-ComplianceCase
   [-Name] String
   [-Confirm]
   [-Description] String
   [-DomainController]FQDN
   [-Sources] Object[]
   [-WhatIf]
   [CommonParameters]
```

Some of these parameters can be ignored since they do not make sense to implement in a resource or for Office 365 altogether. From the list of parameters above, we can see that parameter **Name** should be our key indicator. We can also see that we won't need to implement the Confirm, WhatIf and CommonParameters properties in our resources since they don't make sense in the context of DSC. On top of that, if we read through the documentation, we can see that the **DomainController** and **Sources** properties are reserved for internal Microsoft use. Therefore we won't be implementing them within our resource.

The list of properties is not yet complete at this point. If we take a look at the update cmdlet **Set-ComplianceCase**, we can see from its documentation that it accepts a **-Close** and **-Reopen** property to define if a case is opened or closed. We will add this property to our resource as **Status** and will accept **Active** or **Closed** as values.

The properties are declared on the class, and they *are* the schema - there is no separate file to keep in sync. Each one needs:

* **`[DscProperty()]`**, or **`[DscProperty(Key)]`** for a unique identifier. There can be more than one key property; any given configuration cannot define duplicates of the same combination of key values. Use **`[DscProperty(Mandatory)]`** for a property that is required but is not a key.
* **`[System.ComponentModel.Description('...')]`**, ending with a period. Ideally you should simply copy the description of the property from the official documentation on [docs.microsoft.com](https://docs.microsoft.com). These descriptions are what generate the documentation pages, so they are not optional.
* **`[ValidateSet(...)]`** when the property accepts a restricted set of values.

In the Compliance Case example, the properties translate to the following:

```powershell
[DscProperty(Key)]
[System.ComponentModel.Description('The Name parameter specifies the unique name of the compliance case.')]
[System.String] $Name

[DscProperty()]
[System.ComponentModel.Description('The description of the case.')]
[System.String] $Description

[DscProperty()]
[System.ComponentModel.Description('Status for the case. Can either be ''Active'' or ''Closed''')]
[ValidateSet('Active', 'Closed')]
[System.String] $Status
```

Note that single quotes inside a description are escaped by doubling them.

On top of these resource specific properties, each resource should define **Ensure** when it supports removing instances of the resource. Every resource is also required to define **Credential**:

```powershell
[DscProperty()]
[System.ComponentModel.Description('Specify if this case should exist or not.')]
[ValidateSet('Present', 'Absent')]
[System.String] $Ensure

[DscProperty()]
[System.ComponentModel.Description('Credentials of the Global Admin Account')]
[System.Management.Automation.PSCredential] $Credential
```

Other authentication properties should be added if the resource supports it:

* `ApplicationId` - The client id of the app registration
* `ApplicationSecret` - The client secret used for authentication with the app registration
* `CertificateThumbprint` - Alternative to client secret. Thumbprint of the certificate used for authentication with the app registration
* `TenantId` - The tenant name to be managed
* `ManagedIdentity` - If the resource supports managed identity for authentication
* `AccessTokens` - Access tokens passed to the authentication

```powershell
[DscProperty()]
[System.ComponentModel.Description('Id of the Azure Active Directory application to authenticate with.')]
[System.String] $ApplicationId

[DscProperty()]
[System.ComponentModel.Description('Secret of the Azure Active Directory application to authenticate with.')]
[System.Management.Automation.PSCredential] $ApplicationSecret

[DscProperty()]
[System.ComponentModel.Description('Thumbprint of the Azure Active Directory application''s authentication certificate to use for authentication.')]
[System.String] $CertificateThumbprint

[DscProperty()]
[System.ComponentModel.Description('Id of the Azure Active Directory tenant used for authentication.')]
[System.String] $TenantId

[DscProperty()]
[System.ComponentModel.Description('Managed ID being used for authentication.')]
[System.Nullable[System.Boolean]] $ManagedIdentity

[DscProperty()]
[System.ComponentModel.Description('Access token used for authentication.')]
[System.String[]] $AccessTokens
```

Use `[System.Nullable[System.Boolean]]` rather than `[System.Boolean]` for optional booleans, and the same for other value types such as `[System.Nullable[System.UInt32]]`. A plain value type cannot distinguish "not specified" from "specified as `$false`" or `0`.

A property that the export needs but that is not part of the schema - most commonly `$Filter` - is declared without the `[DscProperty()]` attribute:

```powershell
# Export-only. Not part of the resource schema.
[System.String] $Filter
```

## Write the Methods

Every resource implements these methods:

```powershell
[SCComplianceCase] Get() { }
[void] Set() { }
[bool] Test() { }
hidden [System.String] GetWorkload() { }
hidden [System.Object[]] GetExportInstances() { }
```

`Get()` and `Set()` start by handing off to PowerShell Core when required. `Get()` then connects and records telemetry, unless the export already read the object:

```powershell
[SCComplianceCase] Get()
{
    if ($this.RequiresPowerShellCore())
    {
        $remote = [SCComplianceCase]::new()
        $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
        return $remote
    }

    if (-not $this.ExportedInstance -or $this.ExportedInstance.Name -ne $this.Name)
    {
        $null = $this.Connect('SecurityComplianceCenter')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Get')

        $instance = Get-ComplianceCase -Identity $this.Name -ErrorAction SilentlyContinue
    }
    else
    {
        $instance = $this.ExportedInstance
    }
    ...
}
```

Read the configured values off `$this` (`$this.Name`, `$this.Ensure`), and use `$this.GetBoundParameters()` when you need to know which properties the configuration actually set. `Get()` builds a hashtable of results and hands it to `$this.AsResult()`, which produces the typed instance the method has to return. `Set()` reads the current state with `$this.Get().ToHashtable()`.

`Test()` is declared on every resource, but most of them just hand off to the base class, which implements the standard comparison:

```powershell
[bool] Test()
{
    return ([M365DSCResourceBase] $this).Test()
}
```

Write a real body only when the comparison itself is non-standard. If all you need is to exclude a property or post-process values before comparing, keep the delegation and override `GetCompareParameters()` instead.

If a property only fits some values of another property, call `AssertPropertyAllowed()` in `Test()` and `Set()`. It throws when the property has a value although it does not fit:

```powershell
$this.AssertPropertyAllowed('DisplayLanguageLocale', 'TargetPlatform', @('windows'))
```

Separate the names of nested properties with a dot, for example `MinimumSupportedOperatingSystem.V8_1`.

Microsoft365DSC also supports [ReverseDSC](https://github.com/Microsoft/ReverseDSC) natively, which is what `Export()` provides. The base class implements it. `Export()` loops through each instance of your resource in the tenant, stores it in `$this.ExportedInstance`, runs `Get()` without a second round trip to the service and converts the result into DSC strings. A resource only tells the base class what to export:

* `GetWorkload()` returns the name of the connection.
* `GetExportInstances()` returns the objects to export. When the list call supports a filter, it must honour the `$Filter` property and read all pages of a list. A resource with `IsSingleInstance` does not need it.
* `GetExportKey()` returns the values that `Get()` needs to read one object. Override it only when they are not the mandatory properties of the resource.

```powershell
hidden [System.String] GetWorkload()
{
    return 'MicrosoftTeams'
}

hidden [System.Object[]] GetExportInstances()
{
    return Get-CsTeamsMediaConnectivityPolicy -Filter $this.Filter -ErrorAction Stop
}

hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)
{
    return @{
        Identity = $Instance.Identity.Replace('Tag:', '')
    }
}
```

Intune resources derive from **M365DSCIntuneResourceBase**, which already implements `GetWorkload()` and `GetExportKey()`. `GetSettingsCatalogPolicies()` returns the policies of a settings catalog template:

```powershell
hidden [System.Object[]] GetExportInstances()
{
    return $this.GetSettingsCatalogPolicies('4cfd164c-5e8a-4ea9-b15d-9aa71e4ffff4_1')
}
```

Write your own `Export()` only when the objects cannot be read as one list.

Please refer to existing resources to better understand the logic of this method.

Do not add module scope functions to a resource file. The build merges many resources into one module, so a function there is visible to all of them. Inline code that `Get()` or `Set()` uses once. Code used in several places becomes a `hidden static` method on the class, called as e.g. `[SCComplianceCase]::ConvertSomething(...)`. Note that a static method has no `$this` variable available. If the static method needs to cache information, give it a `[System.Collections.Hashtable] $Cache` parameter and pass `$this.ResourceCache`.

Some things that work in a normal function do not work inside a class method:

* `$Script:` variables. All resources share one module scope, so per-resource state goes on `$this.ResourceCache['<Key>']`, seeded in a `SCComplianceCase() : base() { }` constructor.
* Automatic and global variables. Write `$Global:PSVersionTable`, `$Global:M365DSCEmojiGreenCheckMark`.
* `$this` inside a nested script block. Read the value into a local first.
* A local with the same name as a property. `$name` collides with `$Name`.
* Assigning a variable for the first time inside an `if` branch. Declare it as `$null` before the branch.

## Build and Test

`DscResources/` is source. Compile it before the module can be imported:

```powershell
./Utilities/Build-Microsoft365DSC.ps1
```

The build reports how many resources it found and discovered - your new resource should appear in both counts. It also updates `Microsoft365DSC.psd1`, so commit that file along with your resource.

While you iteratively work on a resource, `-Dev` writes only the class files and the manifest and skips the schema, permission, manifest bundle and discovery steps:

```powershell
./Utilities/Build-Microsoft365DSC.ps1 -Dev
```

`-Dev` keeps `SchemaDefinition.json` and the other files of the last full build, which `Test()` reads. Run the full build first, again after you add, remove or rename a property, and before you open a pull request. `Utilities/Build-DllFiles.ps1` is only needed after a change under `src/`.

Add a unit test at `Tests/Unit/Microsoft365DSC/Microsoft365DSC.<ResourceName>.Tests.ps1`, modelled on an existing one for the same workload, then run it:

```powershell
Invoke-Pester -Path Tests/Unit/Microsoft365DSC/Microsoft365DSC.SCComplianceCase.Tests.ps1
```

## Debug a Resource

The module runs the previously generated `Classes/Part<NN>.psm1` files and not the files under `DscResources/`. Error messages, stack traces and code coverage therefore start out with lines of those files. To still be able to correctly point to a DSC resource, the build writes `Classes/SourceMap.json`, which maps every generated line back to its source file and line, and puts a `# Source: DscResources/MSFT_<Name>/MSFT_<Name>.psm1:<line>` comment above every class.

Errors that go through `New-M365DSCLogEntry` already show the source location next to each generated frame:

```text
at Get, C:\...\Classes\Part12.psm1: line 4711 [C:\...\DscResources\MSFT_SCComplianceCase\MSFT_SCComplianceCase.psm1:118]
```

For any other error, pass the stack trace or the error record to `Resolve-M365DSCSourceLocation`:

```powershell
Resolve-M365DSCSourceLocation -InputObject $Error[0]
```

A breakpoint set on a source file in the editor never hits because that file does not run. Set it on the source line with `Set-M365DSCSourceBreakpoint`, which places it on the generated line:

```powershell
Set-M365DSCSourceBreakpoint -Path SCComplianceCase -Line 118
```

`-Path` takes the resource name, the file name or the full path of the source file. Rebuild and set the breakpoint again after you edit the resource because its generated line moves as you change the resource.

To run a single method without the Local Configuration Manager, create the instance inside the scope of the part module that contains the class:

```powershell
$part = (Get-Module -Name Microsoft365DSC).NestedModules |
    Where-Object -FilterScript { (Get-Content -Path $_.Path -Raw) -match 'class SCComplianceCase\b' }
& $part {
    $resource = [SCComplianceCase]::new()
    $resource.Name = 'Case 1'
    $resource.Credential = $Global:Credential
    $resource.Get()
}
```

### Test through the Local Configuration Manager

You can link the module of your local Microsoft365DSC checkout into the Windows PowerShell module path instead of copying every build. The version folder has to match `ModuleVersion` in `Microsoft365DSC.psd1`, and no other copy of that version may be installed. Run this elevated from the root of your checkout:

```powershell
$version = (Import-PowerShellDataFile -Path ./Modules/Microsoft365DSC/Microsoft365DSC.psd1).ModuleVersion
New-Item -ItemType Junction `
    -Path "$env:ProgramFiles\WindowsPowerShell\Modules\Microsoft365DSC\$version" `
    -Target (Resolve-Path -Path ./Modules/Microsoft365DSC).Path
```

Rename the junction when `ModuleVersion` changes. The Local Configuration Manager runs as SYSTEM, so the checkout has to be readable by SYSTEM.

The Local Configuration Manager caches the resource classes. You can set the property `DebugMode` to `ForceModuleImport` once, in Windows PowerShell, for the LCM to automatically import the module again on every run and pick up each build:

```powershell
[DSCLocalConfigurationManager()]
configuration M365DSCDevelopmentLcm
{
    Node localhost
    {
        Settings
        {
            DebugMode = 'ForceModuleImport'
        }
    }
}

M365DSCDevelopmentLcm -OutputPath "$env:TEMP\M365DSCDevelopmentLcm"
Set-DscLocalConfigurationManager -Path "$env:TEMP\M365DSCDevelopmentLcm" -Verbose
```

The meta configuration replaces the current settings. Make sure to add any setting you changed from its default to the `Settings` block. When you are done, reset `DebugMode` back to `None`.
