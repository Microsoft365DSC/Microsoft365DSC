BeforeAll {
    Import-Module "$PSScriptRoot/../../../Modules/Microsoft365DSC/Modules/M365DSCDllLoader.psm1" -Force -Global
    Initialize-M365DSCDllLoader
    Import-Module "$PSScriptRoot/../../../Modules/Microsoft365DSC/Modules/M365DSCConnection.psm1" -Force
    $Script:SchemaModule = $null
    if ($null -eq (Get-Module -Name 'Microsoft365DSC'))
    {
        $Script:SchemaModule = Import-Module "$PSScriptRoot/../../../Modules/Microsoft365DSC/Modules/M365DSCResourceSchema.psm1" -DisableNameChecking -PassThru
    }

    function global:Test-IsM365DSCRequiredModulesLoaded
    {
        return $true
    }

    function global:Get-M365DSCRequiredModules
    {
    }

    function global:Confirm-M365DSCLoadedModule
    {
        param ($ModuleName)
    }

    function global:Set-M365DSCRequiredModulesLoaded
    {
        param ($Value)
    }

    function global:Add-M365DSCTelemetryEvent
    {
        param ($Data, $Type)
    }

    function global:Set-M365DSCTelemetryConnectionParameter
    {
        param ($Parameters)
    }

    function global:Initialize-M365DSCIdentityClient
    {
    }

    function global:Confirm-M365DSCWorkloadModule
    {
        param ($Workload)
    }

    function global:Connect-M365Tenant
    {
        [CmdletBinding()]
        param ($Workload, $EnableSearchOnlySession, $ApplicationId, $TenantId, $CertificateThumbprint, $ApplicationSecret, $AccessTokens, $Url, $SubscriptionId)
    }

    $Script:SpThumbprint = @{
        ApplicationId         = '11111111-1111-1111-1111-111111111111'
        TenantId              = 'contoso.onmicrosoft.com'
        CertificateThumbprint = 'ABCDEF0123456789'
    }
    $Script:SpSecret = @{
        ApplicationId     = '11111111-1111-1111-1111-111111111111'
        TenantId          = 'contoso.onmicrosoft.com'
        ApplicationSecret = 'secret'
    }
    $Script:AzureError = 'The provided account 11111111-1111-1111-1111-111111111111 does not have access to subscription ID "22222222-2222-2222-2222-222222222222"'
}

Describe 'New-M365DSCConnection' {
    BeforeEach {
        $Global:M365DSCExportInProgress = $true
        Reset-M365DSCConnectionFailureCache
        Mock -ModuleName M365DSCConnection -CommandName Test-IsM365DSCRequiredModulesLoaded -MockWith { $true }
        Mock -ModuleName M365DSCConnection -CommandName Add-M365DSCTelemetryEvent
        Mock -ModuleName M365DSCConnection -CommandName Set-M365DSCTelemetryConnectionParameter
        Mock -ModuleName M365DSCConnection -CommandName Connect-M365Tenant
        Mock -ModuleName M365DSCConnection -CommandName Initialize-M365DSCIdentityClient
        Mock -ModuleName M365DSCConnection -CommandName Confirm-M365DSCWorkloadModule
    }

    AfterAll {
        $Global:M365DSCExportInProgress = $false
        Reset-M365DSCConnectionFailureCache
        Remove-Module -Name M365DSCConnection -Force -ErrorAction SilentlyContinue
        if ($null -ne $Script:SchemaModule)
        {
            Remove-Module -ModuleInfo $Script:SchemaModule -Force -ErrorAction SilentlyContinue
        }
    }

    Context 'Verbose output' {
        It 'masks the application secret' {
            $parameters = $Script:SpSecret.Clone()
            $parameters.ApplicationSecret = 'plain-secret-value'
            $verboseRecords = New-M365DSCConnection -Workload 'MicrosoftGraph' -InboundParameters $parameters -Verbose 4>&1 |
                Where-Object -FilterScript { $_ -is [System.Management.Automation.VerboseRecord] }
            ($verboseRecords.Message -join "`n") | Should -Not -BeLike '*plain-secret-value*'
            ($verboseRecords.Message -join "`n") | Should -BeLike '*ApplicationSecret*`*`*`**'
        }

        It 'masks access tokens' {
            $parameters = @{
                TenantId     = 'contoso.onmicrosoft.com'
                AccessTokens = @('plain-token-value')
            }
            $verboseRecords = New-M365DSCConnection -Workload 'MicrosoftGraph' -InboundParameters $parameters -Verbose 4>&1 |
                Where-Object -FilterScript { $_ -is [System.Management.Automation.VerboseRecord] }
            ($verboseRecords.Message -join "`n") | Should -Not -BeLike '*plain-token-value*'
        }
    }

    Context 'Module loading' {
        BeforeAll {
            # A mutex can be entered again by the thread that owns it
            $Script:TestLockIsFree = {
                $powerShell = [System.Management.Automation.PowerShell]::Create()
                try
                {
                    $powerShell.AddScript({
                        $mutex = [System.Threading.Mutex]::new($false, 'Local\MSCloudLoginAssistant.Connect')
                        $isFree = $mutex.WaitOne(0)
                        if ($isFree)
                        {
                            $mutex.ReleaseMutex()
                        }
                        $mutex.Dispose()
                        $isFree
                    }).Invoke()[0]
                }
                finally
                {
                    $powerShell.Dispose()
                }
            }
        }

        BeforeEach {
            $Script:LockWasFree = @()
            Mock -ModuleName M365DSCConnection -CommandName Test-IsM365DSCRequiredModulesLoaded -MockWith { $false }
            Mock -ModuleName M365DSCConnection -CommandName Get-M365DSCRequiredModules -MockWith { 'Microsoft.Graph.Authentication' }
            Mock -ModuleName M365DSCConnection -CommandName Set-M365DSCRequiredModulesLoaded
            Mock -ModuleName M365DSCConnection -CommandName Confirm-M365DSCLoadedModule -MockWith { $Script:LockWasFree += & $Script:TestLockIsFree }
            Mock -ModuleName M365DSCConnection -CommandName Confirm-M365DSCWorkloadModule -MockWith { $Script:LockWasFree += & $Script:TestLockIsFree }
        }

        It 'holds the sign-in lock while modules are loaded' {
            New-M365DSCConnection -Workload 'ExchangeOnline' -InboundParameters $Script:SpThumbprint.Clone() | Should -Be 'ServicePrincipalWithThumbprint'
            $Script:LockWasFree | Should -Be @($false, $false)
            & $Script:TestLockIsFree | Should -BeTrue
        }

        It 'releases the lock when a module fails to load' {
            Mock -ModuleName M365DSCConnection -CommandName Confirm-M365DSCLoadedModule -MockWith { throw 'Module not found' }
            { New-M365DSCConnection -Workload 'ExchangeOnline' -InboundParameters $Script:SpThumbprint.Clone() } | Should -Throw -ExpectedMessage 'Module not found'
            & $Script:TestLockIsFree | Should -BeTrue
        }
    }

    Context 'Successful connections' {
        It 'returns the connection mode for MicrosoftGraph' {
            New-M365DSCConnection -Workload 'MicrosoftGraph' -InboundParameters $Script:SpThumbprint.Clone() | Should -Be 'ServicePrincipalWithThumbprint'
            Should -Invoke -ModuleName M365DSCConnection -CommandName Connect-M365Tenant -Exactly -Times 1
        }

        It 'returns the connection mode for Azure' {
            New-M365DSCConnection -Workload 'Azure' -InboundParameters $Script:SpThumbprint.Clone() | Should -Be 'ServicePrincipalWithThumbprint'
        }
    }

    Context 'Connect-M365Tenant throws' {
        BeforeEach {
            Mock -ModuleName M365DSCConnection -CommandName Connect-M365Tenant -MockWith { throw $Script:AzureError } -ParameterFilter { $Workload -eq 'Azure' }
        }

        It 'rethrows the original message' {
            { New-M365DSCConnection -Workload 'Azure' -InboundParameters $Script:SpThumbprint.Clone() } |
                Should -Throw -ExpectedMessage '*does not have access to subscription ID*'
        }

        It 'short-circuits the second attempt without calling Connect-M365Tenant' {
            { New-M365DSCConnection -Workload 'Azure' -InboundParameters $Script:SpThumbprint.Clone() } | Should -Throw
            { New-M365DSCConnection -Workload 'Azure' -InboundParameters $Script:SpThumbprint.Clone() } |
                Should -Throw -ExpectedMessage '*failed earlier in this session: The provided account*'
            Should -Invoke -ModuleName M365DSCConnection -CommandName Connect-M365Tenant -Exactly -Times 1
        }

        It 'keys the failure per workload and connection mode' {
            { New-M365DSCConnection -Workload 'Azure' -InboundParameters $Script:SpThumbprint.Clone() } | Should -Throw
            New-M365DSCConnection -Workload 'MicrosoftGraph' -InboundParameters $Script:SpThumbprint.Clone() | Should -Be 'ServicePrincipalWithThumbprint'
            { New-M365DSCConnection -Workload 'Azure' -InboundParameters $Script:SpSecret.Clone() } |
                Should -Throw -ExpectedMessage '*does not have access to subscription ID*'
            Should -Invoke -ModuleName M365DSCConnection -CommandName Connect-M365Tenant -Exactly -Times 3
        }

        It 'keys the failure per url' {
            Mock -ModuleName M365DSCConnection -CommandName Connect-M365Tenant -MockWith { throw 'Access denied' } -ParameterFilter { $Url -eq 'https://contoso.sharepoint.com/sites/locked' }
            { New-M365DSCConnection -Workload 'PnP' -Url 'https://contoso.sharepoint.com/sites/locked' -InboundParameters $Script:SpThumbprint.Clone() } | Should -Throw -ExpectedMessage 'Access denied'
            New-M365DSCConnection -Workload 'PnP' -Url 'https://contoso.sharepoint.com/sites/open' -InboundParameters $Script:SpThumbprint.Clone() | Should -Be 'ServicePrincipalWithThumbprint'
            { New-M365DSCConnection -Workload 'PnP' -Url 'https://contoso.sharepoint.com/sites/locked' -InboundParameters $Script:SpThumbprint.Clone() } |
                Should -Throw -ExpectedMessage '*failed earlier in this session: Access denied*'
            Should -Invoke -ModuleName M365DSCConnection -CommandName Connect-M365Tenant -Exactly -Times 2
        }

        It 'attempts again after Reset-M365DSCConnectionFailureCache' {
            { New-M365DSCConnection -Workload 'Azure' -InboundParameters $Script:SpThumbprint.Clone() } | Should -Throw
            Reset-M365DSCConnectionFailureCache
            { New-M365DSCConnection -Workload 'Azure' -InboundParameters $Script:SpThumbprint.Clone() } |
                Should -Throw -ExpectedMessage '*does not have access to subscription ID*'
            Should -Invoke -ModuleName M365DSCConnection -CommandName Connect-M365Tenant -Exactly -Times 2
        }

        It 'does not memoize outside of an export' {
            $Global:M365DSCExportInProgress = $false
            { New-M365DSCConnection -Workload 'Azure' -InboundParameters $Script:SpThumbprint.Clone() } | Should -Throw
            { New-M365DSCConnection -Workload 'Azure' -InboundParameters $Script:SpThumbprint.Clone() } |
                Should -Throw -ExpectedMessage '*does not have access to subscription ID*'
            Should -Invoke -ModuleName M365DSCConnection -CommandName Connect-M365Tenant -Exactly -Times 2
        }

        It 'memoizes any workload' {
            Mock -ModuleName M365DSCConnection -CommandName Connect-M365Tenant -MockWith { throw 'AADSTS700016' } -ParameterFilter { $Workload -eq 'ExchangeOnline' }
            { New-M365DSCConnection -Workload 'ExchangeOnline' -InboundParameters $Script:SpThumbprint.Clone() } | Should -Throw -ExpectedMessage '*AADSTS700016*'
            { New-M365DSCConnection -Workload 'ExchangeOnline' -InboundParameters $Script:SpThumbprint.Clone() } |
                Should -Throw -ExpectedMessage '*failed earlier in this session: AADSTS700016*'
            Should -Invoke -ModuleName M365DSCConnection -CommandName Connect-M365Tenant -Exactly -Times 1

            Mock -ModuleName M365DSCConnection -CommandName Start-Sleep
            Mock -ModuleName M365DSCConnection -CommandName Connect-M365Tenant -MockWith { throw 'The request timed out.' } -ParameterFilter { $Workload -eq 'MicrosoftTeams' }
            { New-M365DSCConnection -Workload 'MicrosoftTeams' -InboundParameters $Script:SpThumbprint.Clone() } | Should -Throw -ExpectedMessage '*timed out*'
            Should -Invoke -ModuleName M365DSCConnection -CommandName Connect-M365Tenant -Exactly -Times 2 -ParameterFilter { $Workload -eq 'MicrosoftTeams' }
        }
    }
}
