<#
.SYNOPSIS
    Rebuilds the installed Microsoft365DSC module from a local repository checkout on a runtime-only image.

.DESCRIPTION
    Synchronizes an installed Microsoft365DSC module with the sources in RepoPath. The script exits
    with code 1 when the .NET SDK is already present, because SDK images build the module from the
    checkout and do not need this synchronization.

    The script requires an installed Microsoft365DSC module to resolve the target version and path.
    It installs the .NET SDK, imports the repository module, installs DscResource.Authoring at the
    version pinned in DevManifest.psd1, updates the module dependencies, builds the DLL files and the
    module layout, then replaces the installed version folder with the built repository content.

    On Windows the target folder is
    C:/Program Files/WindowsPowerShell/Modules/Microsoft365DSC/<version>. On other platforms it is
    /usr/local/share/powershell/Modules/Microsoft365DSC/<version>.

.PARAMETER RepoPath
    Root folder of the Microsoft365DSC repository. The folder must contain
    Modules/Microsoft365DSC/Microsoft365DSC.psd1, Modules/Microsoft365DSC/Dependencies/DevManifest.psd1,
    Utilities/Build-DllFiles.ps1 and Utilities/Build-Microsoft365DSC.ps1.

.EXAMPLE
    ./Utilities/Sync-DeltaFiles.ps1 -RepoPath '/DSC'
    Rebuilds the installed Microsoft365DSC module from the checkout at /DSC.

.EXAMPLE
    pwsh -NoLogo -NoProfile -File ./Utilities/Sync-DeltaFiles.ps1 -RepoPath 'C:/DSC'
    Runs the synchronization unattended on Windows.

.INPUTS
    None. The script does not accept pipeline input.

.OUTPUTS
    System.String. Progress messages written to the success stream. The script exits with code 1
    on an SDK image and throws a terminating error when a prerequisite or build step fails.

.NOTES
    Requires PowerShell 7 with Microsoft.PowerShell.PSResourceGet, an installed Microsoft365DSC
    module, network access to dot.net and PSGallery, and permission to install packages in AllUsers
    scope and overwrite the installed module folder.
#>
[CmdletBinding()]
Param(
    [Parameter(Mandatory = $true)]
    [String]
    $RepoPath
)

$isSDK = dotnet --list-sdks
if (-not [String]::IsNullOrEmpty($isSDK))
{
    Write-Output "This is an SDK image so the script doesn't need to be run, quitting"
    exit 1
}

$M365DSC = Get-Module -Name "Microsoft365DSC" -ListAvailable
if (-not $M365DSC)
{
    throw "Microsoft365DSC module is not installed. Please install the module before running this script"
}
$M365DSCVersion = $M365DSC.Version.ToString()
if ($isWindows)
{
    $M365DSCPath = Join-Path -Path "C:\Program Files\WindowsPowerShell\Modules\Microsoft365DSC" -ChildPath $M365DSCVersion
}
else
{
    $M365DSCPath = Join-Path -Path "/usr/local/share/powershell/Modules/Microsoft365DSC" -ChildPath $M365DSCVersion
}

Write-Output "Installing .NET SDK"
if ($isWindows)
{
    $dotnetInstallPath = Join-Path -Path $env:TEMP -ChildPath 'dotnet-install.ps1'
    try
    {
        Invoke-RestMethod -Uri https://dot.net/v1/dotnet-install.ps1 -OutFile $dotnetInstallPath
        & $dotnetInstallPath
    }
    catch
    {
        throw $_
    }
}
else
{
    wget -q -O /tmp/dotnet-install.sh https://dot.net/v1/dotnet-install.sh && chmod +x /tmp/dotnet-install.sh && /tmp/dotnet-install.sh --version latest
    if ($LASTEXITCODE -ne 0)
    {
        throw "Could not install .NET SDK, aborting"
    }
}

$repoModulePath = Join-Path -Path $RepoPath -ChildPath "Modules/Microsoft365DSC/Microsoft365DSC.psd1"
try
{
    Import-Module $repoModulePath -Force
}
catch
{
    throw $_
}

$devManifestPath = Join-Path -Path $RepoPath -ChildPath "Modules/Microsoft365DSC/Dependencies/DevManifest.psd1"
$devManifest = Import-PowerShellDataFile -Path $devManifestPath
$dscResourceAuthoring = $devmanifest.Dependencies | Where-Object -Property ModuleName -EQ 'DscResource.Authoring'
$Parameters = @{
    Name                = 'DscResource.Authoring'
    Version             = $dscResourceAuthoring.RequiredVersion
    Repository          = 'PSGallery'
    Scope               = 'AllUsers'
    SkipDependencyCheck = $true
    TrustRepository     = $true
    AcceptLicense       = $true
    ErrorAction         = 'Stop'
}
$message = "Using Install-PSResource to install DscResource.Authoring with version ({0})" -f $dscResourceAuthoring.RequiredVersion
Write-Output $message
try
{
    Install-PSResource @Parameters
}
catch
{
    throw $_
}

try
{
    Update-M365DSCDependencies
    Uninstall-M365DSCOutdatedDependencies
    Remove-Module -Name 'Microsoft365DSC' -Force
}
catch
{
    throw $_
}

$buildDllsPath = Join-Path -Path "$RepoPath/Utilities" -ChildPath "Build-DllFiles.ps1"
if ($isWindows)
{
    $env:DOTNET_CLI_TELEMETRY_OPTOUT=1
    try {
        & $buildDllsPath
    }
    catch {
        throw $_
    }
}
else
{
    bash -c "PATH=/root/.dotnet:`$PATH pwsh -NoLogo -NoProfile -Command '`$env:DOTNET_CLI_TELEMETRY_OPTOUT=1; $buildDllsPath'"
    if ($LASTEXITCODE -ne 0)
    {
        throw "Could not build the Dll files, aborting"
    }
}

$buildModulePath = Join-Path -Path "$RepoPath/Utilities" -ChildPath "Build-Microsoft365DSC.ps1"
try
{
    & $buildModulePath
}
catch
{
    throw $_
}

Write-Output "Removing files from $M365DSCPath"
try
{
    Remove-Item -Path "$M365DSCPath/*" -Recurse -Force
}
catch
{
    throw $_
}

Write-Output "Copying repo files to $M365DSCPath"
try
{
    Copy-Item -Path "$RepoPath/Modules/Microsoft365DSC/*" -Destination $M365DSCPath -Recurse -Force
}
catch
{
    throw $_
}
