BeforeAll {
    $Script:PowerShellCoreModule = Get-Module -Name 'M365DSCPowerShellCore' -All | Select-Object -First 1
    if ($null -eq $Script:PowerShellCoreModule)
    {
        $Script:PowerShellCoreModule = Import-Module "$PSScriptRoot/../../../Modules/Microsoft365DSC/Modules/M365DSCPowerShellCore.psm1" -DisableNameChecking -PassThru
    }

    $Script:ModuleMgmtModule = Get-Module -Name 'M365DSCModuleMgmt' -All | Select-Object -First 1
    if ($null -eq $Script:ModuleMgmtModule)
    {
        $Script:ModuleMgmtModule = Import-Module "$PSScriptRoot/../../../Modules/Microsoft365DSC/Modules/M365DSCModuleMgmt.psm1" -DisableNameChecking -PassThru
    }
}

Describe 'M365DSCPowerShellSession' {
    It 'Imports the manifest of the Microsoft365DSC instance that creates the relay session' {
        $manifestPath = & $Script:PowerShellCoreModule { $script:M365DSCModuleManifestPath }
        $expectedPath = Join-Path -Path (Split-Path -Path (Split-Path -Path $Script:PowerShellCoreModule.Path -Parent) -Parent) -ChildPath 'Microsoft365DSC.psd1'

        $manifestPath | Should -Be $expectedPath
        Test-Path -Path $manifestPath | Should -BeTrue
    }
}
