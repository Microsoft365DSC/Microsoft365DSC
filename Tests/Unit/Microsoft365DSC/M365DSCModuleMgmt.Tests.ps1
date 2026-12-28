BeforeAll {
    if (-not (Test-Path -Path 'Function:\New-M365DSCLogEntry'))
    {
        Import-Module -Name "$PSScriptRoot/../Stubs/Generic.psm1" -Function 'New-M365DSCLogEntry' -Global -WarningAction SilentlyContinue
    }

    $Script:ModuleMgmtModule = Get-Module -Name 'M365DSCModuleMgmt' -All | Select-Object -First 1
    if ($null -eq $Script:ModuleMgmtModule)
    {
        $Script:ModuleMgmtModule = Import-Module "$PSScriptRoot/../../../Modules/Microsoft365DSC/Modules/M365DSCModuleMgmt.psm1" -DisableNameChecking -PassThru
    }

    function Set-TestDependencies
    {
        param ([System.Collections.Hashtable[]] $Dependencies)

        & $Script:ModuleMgmtModule {
            param ($Dependencies)

            $saved = @{
                Dependencies    = $Script:M365DSCDependencies
                DevDependencies = $Script:M365DSCDevDependencies
                PsResourceGet   = $Script:IsPsResourceGetAvailable
            }
            $Script:M365DSCDependencies = [System.Collections.Generic.Dictionary[System.String, System.Object]]::new([System.StringComparer]::OrdinalIgnoreCase)
            foreach ($dependency in $Dependencies)
            {
                $Script:M365DSCDependencies.Add($dependency.ModuleName, $dependency)
            }
            $Script:M365DSCDevDependencies = [System.Collections.Generic.Dictionary[System.String, System.Object]]::new([System.StringComparer]::OrdinalIgnoreCase)
            return $saved
        } $Dependencies
    }

    function Restore-TestDependencies
    {
        param ($Saved)

        & $Script:ModuleMgmtModule {
            param ($Saved)

            $Script:M365DSCDependencies = $Saved.Dependencies
            $Script:M365DSCDevDependencies = $Saved.DevDependencies
            $Script:IsPsResourceGetAvailable = $Saved.PsResourceGet
        } $Saved
    }
}

Describe 'M365DSCModuleMgmt' {
    Context 'Test-M365DSCDependenciesForNewVersions' {
        BeforeAll {
            $Script:Saved = Set-TestDependencies -Dependencies @(
                @{ ModuleName = 'Test.NotInstalled'; RequiredVersion = '1.0.0' }
                @{ ModuleName = 'Test.Outdated'; RequiredVersion = '1.0.0' }
                @{ ModuleName = 'Test.Current'; RequiredVersion = '2.0.0' }
                @{ ModuleName = 'Test.NotInGallery'; RequiredVersion = '1.0.0' }
            )
            & $Script:ModuleMgmtModule { $Script:IsPsResourceGetAvailable = $true }
        }

        AfterAll {
            Restore-TestDependencies -Saved $Script:Saved
        }

        BeforeEach {
            $Script:HostMessages = @()
            Mock -ModuleName M365DSCModuleMgmt -CommandName Write-Host -MockWith {
                $Script:HostMessages += [System.String]$Object
            }
            Mock -ModuleName M365DSCModuleMgmt -CommandName Find-PSResource -MockWith {
                @(
                    [PSCustomObject]@{ Name = 'Test.NotInstalled'; Version = [System.Version]'1.5.0' }
                    [PSCustomObject]@{ Name = 'Test.Outdated'; Version = [System.Version]'1.2.0' }
                    [PSCustomObject]@{ Name = 'Test.Current'; Version = [System.Version]'2.0.0' }
                )
            }
            Mock -ModuleName M365DSCModuleMgmt -CommandName Get-Module -ParameterFilter { $ListAvailable } -MockWith {
                switch ($Name)
                {
                    'Test.Outdated' { @([PSCustomObject]@{ Name = 'Test.Outdated'; Version = [System.Version]'1.0.0' }, [PSCustomObject]@{ Name = 'Test.Outdated'; Version = [System.Version]'1.1.0' }) }
                    'Test.Current' { [PSCustomObject]@{ Name = 'Test.Current'; Version = [System.Version]'2.0.0' } }
                    default { $null }
                }
            }
        }

        It 'Queries the gallery once and reports each dependency against its own installed versions' {
            Test-M365DSCDependenciesForNewVersions

            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Find-PSResource -Times 1 -Exactly -ParameterFilter { $null -eq $Repository }
            $Script:HostMessages | Should -HaveCount 3
            $Script:HostMessages[0] | Should -Be 'Module {Test.NotInstalled} is not installed, latest version available is {1.5.0}'
            $Script:HostMessages[1] | Should -Be 'New version of {Test.Outdated} is available {1.2.0}'
            $Script:HostMessages[2] | Should -Be 'Module {Test.NotInGallery} was not found in the gallery'
        }

        It 'Writes a single error instead of per-module messages when the gallery query fails entirely' {
            Mock -ModuleName M365DSCModuleMgmt -CommandName Find-PSResource -MockWith {
                Write-Error -Message 'Repository is unreachable.' -ErrorAction SilentlyContinue
            }

            Test-M365DSCDependenciesForNewVersions -ErrorVariable queryErrors -ErrorAction SilentlyContinue

            $wrappedErrors = @($queryErrors | Where-Object { $_.Exception.Message -like 'Could not query the gallery*' })
            $wrappedErrors | Should -HaveCount 1
            $wrappedErrors[0].Exception.Message | Should -BeLike '*Repository is unreachable.*'
            $Script:HostMessages | Should -HaveCount 0
        }
    }

    Context 'Update-M365DSCDependencies -ValidateOnly' {
        BeforeAll {
            $Script:Saved = Set-TestDependencies -Dependencies @(
                @{ ModuleName = 'Test.Present'; RequiredVersion = '1.0.0' }
                @{ ModuleName = 'Test.Missing'; RequiredVersion = '1.0.0' }
            )
            & $Script:ModuleMgmtModule { $Script:IsPsResourceGetAvailable = $false }
        }

        AfterAll {
            Restore-TestDependencies -Saved $Script:Saved
        }

        It 'Returns only the missing dependency and installs nothing' {
            Mock -ModuleName M365DSCModuleMgmt -CommandName Install-Module -MockWith {}
            Mock -ModuleName M365DSCModuleMgmt -CommandName Install-PSResource -MockWith {}
            Mock -ModuleName M365DSCModuleMgmt -CommandName Get-PSResource -MockWith { $null }
            Mock -ModuleName M365DSCModuleMgmt -CommandName Get-Module -ParameterFilter { $ListAvailable } -MockWith { $null }
            Mock -ModuleName M365DSCModuleMgmt -CommandName Test-M365DSCDependencyManifestPath -MockWith { $ModuleName -eq 'Test.Present' }
            Mock -ModuleName M365DSCModuleMgmt -CommandName Test-M365DSCCurrentUserIsAdministrator -MockWith { $false }

            $result = Update-M365DSCDependencies -ValidateOnly -ErrorAction Stop

            @($result).ModuleName | Should -Be @('Test.Missing')
            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Test-M365DSCCurrentUserIsAdministrator -Times 0 -Exactly
            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Install-Module -Times 0 -Exactly
            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Install-PSResource -Times 0 -Exactly
            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Get-PSResource -Times 0 -Exactly
        }

        It 'Warns in Windows PowerShell and still installs the missing dependency' {
            $savedIsPowerShellCore = & $Script:ModuleMgmtModule { $Script:IsPowerShellCore }
            & $Script:ModuleMgmtModule {
                $Script:IsPowerShellCore = $false
                $Script:IsPsResourceGetAvailable = $true
            }
            Mock -ModuleName M365DSCModuleMgmt -CommandName Install-PSResource -MockWith {}
            Mock -ModuleName M365DSCModuleMgmt -CommandName Remove-Module -MockWith {}
            Mock -ModuleName M365DSCModuleMgmt -CommandName Get-PSResource -MockWith { $null }
            Mock -ModuleName M365DSCModuleMgmt -CommandName Get-Module -ParameterFilter { $ListAvailable } -MockWith { $null }
            Mock -ModuleName M365DSCModuleMgmt -CommandName Test-M365DSCDependencyManifestPath -MockWith { $ModuleName -eq 'Test.Present' }
            Mock -ModuleName M365DSCModuleMgmt -CommandName Test-M365DSCCurrentUserIsAdministrator -MockWith { $true }

            try
            {
                Update-M365DSCDependencies -WarningVariable dependencyWarnings -WarningAction SilentlyContinue -InformationAction SilentlyContinue
            }
            finally
            {
                & $Script:ModuleMgmtModule { param ($Value) $Script:IsPowerShellCore = $Value } $savedIsPowerShellCore
            }

            $dependencyWarnings | Should -HaveCount 1
            $dependencyWarnings[0].Message | Should -BeLike 'The dependencies are only needed in PowerShell 7.*'
            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Install-PSResource -Times 1 -Exactly -ParameterFilter { $Name -eq 'Test.Missing' }
        }
    }

    Context 'Remove-M365DSCInstalledModuleVersion' {
        BeforeAll {
            $moduleFolder = Join-Path -Path $TestDrive -ChildPath 'Test.Fake/1.0.0'
            New-Item -Path $moduleFolder -ItemType Directory -Force | Out-Null
            New-ModuleManifest -Path (Join-Path -Path $moduleFolder -ChildPath 'Test.Fake.psd1') -ModuleVersion '1.0.0'
            $Script:FakeModule = Test-ModuleManifest -Path (Join-Path -Path $moduleFolder -ChildPath 'Test.Fake.psd1')
        }

        It 'Reports the module and adds the administrator hint for an access-denied error under Program Files' -Skip:(-not $IsWindows) {
            Mock -ModuleName M365DSCModuleMgmt -CommandName Remove-Item -MockWith { throw [System.UnauthorizedAccessException]::new('Access to the path is denied.') }
            Mock -ModuleName M365DSCModuleMgmt -CommandName New-M365DSCLogEntry -MockWith {}
            Mock -ModuleName M365DSCModuleMgmt -CommandName Test-M365DSCCurrentUserIsAdministrator -MockWith { $false }
            $originalProgramFiles = $env:ProgramFiles
            try
            {
                $env:ProgramFiles = $TestDrive
                $errors = & $Script:ModuleMgmtModule { param ($Module) Remove-M365DSCInstalledModuleVersion -Module $Module -InformationAction SilentlyContinue 2>&1 } $Script:FakeModule
            }
            finally
            {
                $env:ProgramFiles = $originalProgramFiles
            }

            @($errors)[0].Exception.Message | Should -Be 'Could not uninstall Test.Fake Version 1.0.0. You need to run this command as a local administrator.'
            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName New-M365DSCLogEntry -Times 1 -Exactly
        }

        It 'Omits the administrator hint for a module outside Program Files' {
            Mock -ModuleName M365DSCModuleMgmt -CommandName Remove-Item -MockWith { throw [System.UnauthorizedAccessException]::new('Access to the path is denied.') }
            Mock -ModuleName M365DSCModuleMgmt -CommandName New-M365DSCLogEntry -MockWith {}

            $errors = & $Script:ModuleMgmtModule { param ($Module) Remove-M365DSCInstalledModuleVersion -Module $Module -InformationAction SilentlyContinue 2>&1 } $Script:FakeModule

            @($errors)[0].Exception.Message | Should -Be 'Could not uninstall Test.Fake Version 1.0.0'
        }

        It 'Warns and keeps the target of a linked module folder' {
            $targetFolder = Join-Path -Path $TestDrive -ChildPath 'WorkingCopy/Test.Linked'
            New-Item -Path $targetFolder -ItemType Directory -Force | Out-Null
            New-ModuleManifest -Path (Join-Path -Path $targetFolder -ChildPath 'Test.Linked.psd1') -ModuleVersion '1.0.0'
            $linkFolder = Join-Path -Path $TestDrive -ChildPath 'Test.Linked/1.0.0'
            New-Item -Path (Split-Path -Path $linkFolder -Parent) -ItemType Directory -Force | Out-Null
            $linkType = if ($IsWindows) { 'Junction' } else { 'SymbolicLink' }
            New-Item -Path $linkFolder -ItemType $linkType -Value $targetFolder | Out-Null
            $linkedModule = Test-ModuleManifest -Path (Join-Path -Path $linkFolder -ChildPath 'Test.Linked.psd1')

            $removeWarnings = & $Script:ModuleMgmtModule {
                param ($Module)
                Remove-M365DSCInstalledModuleVersion -Module $Module -InformationAction SilentlyContinue 3>&1
            } $linkedModule

            $removeWarnings | Should -HaveCount 1
            $removeWarnings[0].Message | Should -BeLike '*is a link to another folder and is not uninstalled.'
            Join-Path -Path $targetFolder -ChildPath 'Test.Linked.psd1' | Should -Exist
            $linkFolder | Should -Exist
        }
    }

    Context 'Confirm-M365DSCLoadedModule' {
        It 'Warns and imports a module that is missing from the manifest, or keeps it when it is already loaded' {
            Mock -ModuleName M365DSCModuleMgmt -CommandName Import-M365DSCDependencyModule -MockWith {}
            Mock -ModuleName M365DSCModuleMgmt -CommandName Get-Module -MockWith { $null }

            try
            {
                Confirm-M365DSCLoadedModule -ModuleName 'Test.NotInManifest' -WarningVariable warnings -WarningAction SilentlyContinue
                & $Script:ModuleMgmtModule { [void]$Script:M365DSCValidatedDependencies.Remove('Test.NotInManifest') }

                Mock -ModuleName M365DSCModuleMgmt -CommandName Get-Module -MockWith { [PSCustomObject]@{ Name = 'Test.NotInManifest'; Version = [System.Version]'1.0.0' } }
                Confirm-M365DSCLoadedModule -ModuleName 'Test.NotInManifest' -WarningAction SilentlyContinue
            }
            finally
            {
                & $Script:ModuleMgmtModule { [void]$Script:M365DSCValidatedDependencies.Remove('Test.NotInManifest') }
            }

            $warnings | Should -HaveCount 1
            $warnings[0].Message | Should -BeLike "Module 'Test.NotInManifest' is not declared in Dependencies/Manifest.psd1*"
            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Import-M365DSCDependencyModule -Times 1 -Exactly -ParameterFilter {
                $Parameters.Name -eq 'Test.NotInManifest' -and -not $Parameters.ContainsKey('RequiredVersion')
            }
        }
    }

    Context 'Confirm-M365DSCWorkloadModule' {
        BeforeAll {
            $Script:Saved = Set-TestDependencies -Dependencies @(
                @{ ModuleName = 'ExchangeOnlineManagement'; RequiredVersion = '3.11.1' }
            )
            $Script:SavedModulePath = $env:PSModulePath

            function New-TestModuleFolder
            {
                param ($Root, $Version)

                $folder = Join-Path -Path $TestDrive -ChildPath "$Root/ExchangeOnlineManagement/$Version"
                New-Item -Path $folder -ItemType Directory -Force | Out-Null
                New-Item -Path (Join-Path -Path $folder -ChildPath 'ExchangeOnlineManagement.psd1') -ItemType File -Force | Out-Null
                return Join-Path -Path $TestDrive -ChildPath $Root
            }
        }

        AfterAll {
            Restore-TestDependencies -Saved $Script:Saved
            $env:PSModulePath = $Script:SavedModulePath
        }

        BeforeEach {
            & $Script:ModuleMgmtModule { [void]$Script:M365DSCValidatedDependencies.Remove('ExchangeOnlineManagement') }
            Mock -ModuleName M365DSCModuleMgmt -CommandName Import-M365DSCDependencyModule -MockWith {}
            Mock -ModuleName M365DSCModuleMgmt -CommandName Get-Module -MockWith { $null }
        }

        AfterEach {
            & $Script:ModuleMgmtModule { [void]$Script:M365DSCValidatedDependencies.Remove('ExchangeOnlineManagement') }
        }

        It 'Leaves the module to auto-load and validates it once when the first module path contains the required version as the highest one' {
            $first = New-TestModuleFolder -Root 'onlyRequired' -Version '3.11.1'
            New-TestModuleFolder -Root 'onlyRequired' -Version '3.9.2' | Out-Null
            $second = New-TestModuleFolder -Root 'laterHigher' -Version '3.12.0'
            $env:PSModulePath = $first, $second -join [System.IO.Path]::PathSeparator

            Confirm-M365DSCWorkloadModule -Workload 'SecurityComplianceCenter' -WarningVariable warnings -WarningAction SilentlyContinue
            Confirm-M365DSCWorkloadModule -Workload 'ExchangeOnline'

            $warnings | Should -HaveCount 0
            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Import-M365DSCDependencyModule -Times 0 -Exactly
            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Get-Module -Times 1 -Exactly
        }

        It 'Warns and imports the required version by path when a higher version would auto-load' {
            $first = New-TestModuleFolder -Root 'firstHigher' -Version '3.12.0'
            $second = New-TestModuleFolder -Root 'secondRequired' -Version '3.11.1'
            $env:PSModulePath = $first, $second -join [System.IO.Path]::PathSeparator

            Confirm-M365DSCWorkloadModule -Workload 'ExchangeOnline' -WarningVariable warnings -WarningAction SilentlyContinue

            $warnings | Should -HaveCount 1
            $warnings[0].Message | Should -BeLike "Module 'ExchangeOnlineManagement' would auto-load with version '3.12.0' instead of the required version '3.11.1'*Uninstall-M365DSCOutdatedDependencies*"
            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Import-M365DSCDependencyModule -Times 1 -Exactly -ParameterFilter {
                $Parameters.Name -like '*secondRequired*3.11.1*ExchangeOnlineManagement.psd1' -and
                -not $Parameters.ContainsKey('Cmdlet') -and
                -not $Parameters.ContainsKey('Function')
            }
        }

        It 'Warns and does not import anything when another version is already loaded' {
            Mock -ModuleName M365DSCModuleMgmt -CommandName Get-Module -MockWith {
                [PSCustomObject]@{ Name = 'ExchangeOnlineManagement'; Version = [System.Version]'3.12.0' }
            }

            Confirm-M365DSCWorkloadModule -Workload 'ExchangeOnline' -WarningVariable warnings -WarningAction SilentlyContinue

            $warnings | Should -HaveCount 1
            $warnings[0].Message | Should -BeLike "Module 'ExchangeOnlineManagement' is already loaded with version '3.12.0'*"
            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Import-M365DSCDependencyModule -Times 0 -Exactly
        }

        It 'Throws when the required version is not installed' {
            $env:PSModulePath = New-TestModuleFolder -Root 'notInstalled' -Version '3.9.2'

            { Confirm-M365DSCWorkloadModule -Workload 'ExchangeOnline' } | Should -Throw -ExpectedMessage "*'ExchangeOnlineManagement' with the required version '3.11.1' is not installed*"
        }

        It 'Does not do anything for a workload without a dedicated module' {
            Confirm-M365DSCWorkloadModule -Workload 'MicrosoftGraph'

            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Get-Module -Times 0 -Exactly
            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Import-M365DSCDependencyModule -Times 0 -Exactly
        }
    }

    Context 'Update-M365DSCModule' {
        BeforeAll {
            $Script:SavedIsPowerShellCore = & $Script:ModuleMgmtModule { $Script:IsPowerShellCore }
        }

        AfterAll {
            & $Script:ModuleMgmtModule { param ($Value) $Script:IsPowerShellCore = $Value } $Script:SavedIsPowerShellCore
        }

        BeforeEach {
            Mock -ModuleName M365DSCModuleMgmt -CommandName Update-Module -MockWith {}
            Mock -ModuleName M365DSCModuleMgmt -CommandName Remove-Module -MockWith {}
            Mock -ModuleName M365DSCModuleMgmt -CommandName Get-Module -ParameterFilter { $ListAvailable } -MockWith {}
            Mock -ModuleName M365DSCModuleMgmt -CommandName Update-M365DSCDependencies -MockWith {}
            Mock -ModuleName M365DSCModuleMgmt -CommandName Get-M365DSCRepositoryModuleVersion -MockWith {}
        }

        It 'Updates only the module and warns about the dependencies in Windows PowerShell' {
            & $Script:ModuleMgmtModule { $Script:IsPowerShellCore = $false }

            Update-M365DSCModule -NoUninstall -WarningVariable updateWarnings -WarningAction SilentlyContinue

            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Update-Module -Times 1 -Exactly
            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Update-M365DSCDependencies -Times 0 -Exactly
            $updateWarnings | Should -HaveCount 1
            $updateWarnings[0].Message | Should -BeLike 'The dependencies are only needed in PowerShell 7.*'
        }

        It 'Does not update a linked module in Windows PowerShell' {
            & $Script:ModuleMgmtModule { $Script:IsPowerShellCore = $false }
            Mock -ModuleName M365DSCModuleMgmt -CommandName Import-Module -MockWith {}
            Mock -ModuleName M365DSCModuleMgmt -CommandName Test-M365DSCLinkedModulePath -MockWith { $true }
            Mock -ModuleName M365DSCModuleMgmt -CommandName Get-Module -ParameterFilter { $ListAvailable -and $Name -contains 'Microsoft365DSC' } -MockWith {
                [PSCustomObject]@{ Name = 'Microsoft365DSC'; Version = [System.Version]'1.0.0'; ModuleBase = 'C:\Program Files\WindowsPowerShell\Modules\Microsoft365DSC\1.0.0' }
            }

            Update-M365DSCModule -NoUninstall -WarningVariable updateWarnings -WarningAction SilentlyContinue

            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Update-Module -Times 0 -Exactly
            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Remove-Module -Times 0 -Exactly
            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Get-M365DSCRepositoryModuleVersion -Times 0 -Exactly
            $updateWarnings | Should -HaveCount 2
            $updateWarnings[0].Message | Should -Be 'Microsoft365DSC is not updated, because C:\Program Files\WindowsPowerShell\Modules\Microsoft365DSC\1.0.0 is a link to another folder.'
        }

        It 'Updates the module only when the repository has a newer version' {
            & $Script:ModuleMgmtModule { $Script:IsPowerShellCore = $true }
            Mock -ModuleName M365DSCModuleMgmt -CommandName Import-Module -MockWith {}
            Mock -ModuleName M365DSCModuleMgmt -CommandName Test-M365DSCWindowsPowerShellModuleInstalled -MockWith { $false }
            Mock -ModuleName M365DSCModuleMgmt -CommandName Test-M365DSCLinkedModulePath -MockWith { $false }
            Mock -ModuleName M365DSCModuleMgmt -CommandName Get-Module -ParameterFilter { $ListAvailable -and $Name -contains 'Microsoft365DSC' } -MockWith {
                [PSCustomObject]@{ Name = 'Microsoft365DSC'; Version = [System.Version]'2.0.0'; ModuleBase = 'C:\Program Files\PowerShell\Modules\Microsoft365DSC\2.0.0' }
            }
            Mock -ModuleName M365DSCModuleMgmt -CommandName Get-M365DSCRepositoryModuleVersion -MockWith { [System.Version]'2.0.0' }

            Update-M365DSCModule -NoUninstall

            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Update-Module -Times 0 -Exactly
            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Update-M365DSCDependencies -Times 1 -Exactly
            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Get-M365DSCRepositoryModuleVersion -Times 1 -Exactly -ParameterFilter { $Repository -eq 'PSGallery' }

            Mock -ModuleName M365DSCModuleMgmt -CommandName Get-M365DSCRepositoryModuleVersion -MockWith { [System.Version]'2.1.0' }

            Update-M365DSCModule -NoUninstall

            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Update-Module -Times 1 -Exactly
        }

        It 'Updates only the dependencies in PowerShell 7 when the module is installed in Windows PowerShell and warns about other dependency versions' {
            & $Script:ModuleMgmtModule { $Script:IsPowerShellCore = $true }
            Mock -ModuleName M365DSCModuleMgmt -CommandName Test-M365DSCWindowsPowerShellModuleInstalled -MockWith { $true }
            Mock -ModuleName M365DSCModuleMgmt -CommandName Get-Module -ParameterFilter { $ListAvailable -and $Name -contains 'Test.Dependency' } -MockWith {
                [PSCustomObject]@{ Name = 'Test.Dependency'; Version = [System.Version]'2.0.0'; ModuleBase = 'C:\Program Files\PowerShell\Modules\Test.Dependency\2.0.0' }
                [PSCustomObject]@{ Name = 'Test.Dependency'; Version = [System.Version]'1.0.0'; ModuleBase = 'C:\Program Files\WindowsPowerShell\Modules\Test.Dependency\1.0.0' }
            }
            $saved = Set-TestDependencies -Dependencies @(
                @{ ModuleName = 'Test.Dependency'; RequiredVersion = '2.0.0' }
            )

            try
            {
                Update-M365DSCModule -NoUninstall -WarningVariable updateWarnings -WarningAction SilentlyContinue
            }
            finally
            {
                Restore-TestDependencies -Saved $saved
            }

            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Update-Module -Times 0 -Exactly
            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Remove-Module -Times 0 -Exactly
            Should -Invoke -ModuleName M365DSCModuleMgmt -CommandName Update-M365DSCDependencies -Times 1 -Exactly
            $updateWarnings | Should -HaveCount 2
            $updateWarnings[0].Message | Should -BeLike 'Microsoft365DSC is installed in Windows PowerShell*'
            $updateWarnings[1].Message | Should -BeLike '*Test.Dependency 1.0.0 in C:\Program Files\WindowsPowerShell\Modules\Test.Dependency\1.0.0*'
            $updateWarnings[1].Message | Should -Not -BeLike '*Test.Dependency 2.0.0*'
        }
    }

    Context 'Initialize-M365DSCModuleMgmt' {
        It 'Warns about a settings.json commands module that is missing from the manifest instead of failing, except for custom Graph shim cmdlets' {
            Mock -ModuleName M365DSCModuleMgmt -CommandName Import-M365DSCResourceSettings -MockWith {
                $settings = [System.Collections.Generic.Dictionary[System.String, System.Object]]::new([System.StringComparer]::OrdinalIgnoreCase)
                $settings.Add('TestResource', [PSCustomObject]@{
                    commands        = @([PSCustomObject]@{ module = 'Test.NotInManifest'; cmdlets = @('Get-TestItem') })
                    requiredModules = @()
                    mode            = $null
                })
                $settings.Add('TestShimResource', [PSCustomObject]@{
                    commands        = @([PSCustomObject]@{ module = 'Microsoft.Graph.Beta.Copilot'; cmdlets = @('Update-MgBetaCopilotAdminPolicySetting') })
                    requiredModules = @('Microsoft.Graph.Beta.Copilot')
                    mode            = $null
                })
                return , $settings
            }

            $warnings = & $Script:ModuleMgmtModule {
                $saved = @{}
                foreach ($name in 'M365DSCDependencies', 'M365DSCDevDependencies', 'M365DSCResourceSettings', 'M365DSCValidatedDependencies', 'CurrentConfiguration', 'M365DSCRequiredModules', 'M365DSCRequiredModulesLoaded')
                {
                    $saved[$name] = Get-Variable -Name $name -Scope Script -ValueOnly
                }
                try
                {
                    $Script:M365DSCDependencies = $null
                    Initialize-M365DSCModuleMgmt -WarningVariable initWarnings -WarningAction SilentlyContinue
                    $initWarnings
                }
                finally
                {
                    foreach ($name in $saved.Keys)
                    {
                        Set-Variable -Name $name -Scope Script -Value $saved[$name]
                    }
                }
            }

            $warnings | Should -HaveCount 1
            $warnings[0].Message | Should -BeLike "Module 'Test.NotInManifest' is referenced*{TestResource}*missing from Dependencies/Manifest.psd1."
        }
    }
}
