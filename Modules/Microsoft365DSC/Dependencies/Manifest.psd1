@{
    Dependencies = @(
        @{
            ModuleName      = 'Az.Accounts'
            RequiredVersion = '5.5.5'
        },
        @{
            ModuleName      = 'Az.ResourceGraph'
            RequiredVersion = '1.3.0'
        },
        @{
            ModuleName      = 'Az.Resources'
            RequiredVersion = '10.2.3'
        },
        @{
            ModuleName      = 'Az.Subscription'
            RequiredVersion = '0.12.0'
        },
        @{
            ModuleName      = 'Az.Security'
            RequiredVersion = '1.10.0'
        },
        @{
            ModuleName      = 'Az.SecurityInsights'
            RequiredVersion = '4.0.0'
        },
        @{
            ModuleName      = 'DSCParser'
            RequiredVersion = '3.1.0.10'
        },
        @{
            ModuleName      = 'ExchangeOnlineManagement'
            RequiredVersion = '3.11.1'
        },
        @{
            ModuleName      = 'M365DSC.mgx'
            RequiredVersion = '2.1.12'
            PowerShellCore  = $true
        },
        @{
            ModuleName      = 'M365DSC.PSDesiredStateConfiguration'
            RequiredVersion = '3.1.18'
        },
        @{
            ModuleName      = 'Microsoft.Graph.Authentication'
            RequiredVersion = '2.42.0'
        },
        @{
            ModuleName      = 'MicrosoftPlaces'
            RequiredVersion = '2.1.19'
            PowerShellCore  = $true
        },
        @{
            ModuleName      = 'MicrosoftTeams'
            RequiredVersion = '8.1.0'
        },
        @{
            ModuleName      = "MSCloudLoginAssistant"
            RequiredVersion = "1.2.16"
        },
        @{
            ModuleName      = 'PnP.PowerShell'
            RequiredVersion = '3.5.0'
            PowerShellCore  = $true
        },
        @{
            ModuleName      = 'ReverseDSC'
            RequiredVersion = '3.0.0.1'
        },
        @{
            ModuleName      = 'PSParallelPipeline'
            RequiredVersion = '1.3.0'
        }
    )
}
