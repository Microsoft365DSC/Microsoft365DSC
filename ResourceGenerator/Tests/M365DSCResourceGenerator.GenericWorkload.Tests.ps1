<#
    Offline unit tests for the non-Graph acquisition and the pieces that depend on it: key
    selection, parameter filtering, description cleanup, filter and paging detection, workload
    defaults and stub file placement. Fake global functions stand in for the workload cmdlets.
#>

Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath '..\M365DSCResourceGenerator.psd1') -Force

InModuleScope -ModuleName 'M365DSCResourceGenerator' {

    BeforeAll {
        function global:New-M365DSCFakeWidget
        {
            [CmdletBinding()]
            param
            (
                [Parameter(Mandatory = $true)]
                [System.String]
                $Name,

                [Parameter(Mandatory = $true)]
                [System.String]
                $LanguageId,

                [Parameter()]
                [System.String]
                $Description,

                [Parameter()]
                [System.Object[]]
                $HttpPipelinePrepend,

                [Parameter()]
                [System.Management.Automation.SwitchParameter]
                $Break,

                [Parameter()]
                [System.Management.Automation.PSObject]
                $Menu,

                [Parameter()]
                [System.Nullable[System.Boolean]]
                $Enabled,

                [Parameter()]
                [System.Management.Automation.PSListModifier[System.String]]
                $Members,

                [Parameter()]
                [System.Management.Automation.SwitchParameter]
                $Force
            )
        }

        function global:Get-M365DSCFakeWidget
        {
            [CmdletBinding()]
            param
            (
                [Parameter()]
                [System.String]
                $Identity,

                [Parameter()]
                [System.String]
                $NameFilter,

                [Parameter()]
                [System.Int32]
                $First,

                [Parameter()]
                [System.Int32]
                $Skip
            )
        }

        function global:Remove-M365DSCFakeWidget
        {
            [CmdletBinding()]
            param
            (
                [Parameter(Mandatory = $true)]
                [System.String]
                $Id
            )
        }

        function global:New-M365DSCFakeScope
        {
            [CmdletBinding()]
            param
            (
                [Parameter(Mandatory = $true, ParameterSetName = 'Default')]
                [System.Object]
                $FilterConditions,

                [Parameter(Mandatory = $true, ParameterSetName = 'RawQuery')]
                [System.String]
                $RawQuery,

                [Parameter(Mandatory = $true)]
                [System.Object]
                $LocationType,

                [Parameter(Mandatory = $true)]
                [System.String]
                $Name,

                [Parameter()]
                [System.String]
                $Comment
            )
        }

        function global:Get-M365DSCFakeGadget
        {
            [CmdletBinding()]
            param
            (
                [Parameter()]
                [System.String]
                $Id
            )
        }

        # Created from unbound script blocks, so they resolve like workload cmdlets and not like generator functions.
        Set-Item -Path 'Function:\global:Get-ContosoGadget' -Value ([System.Management.Automation.ScriptBlock]::Create('[CmdletBinding()] param([System.String] $Id)'))
        Set-Item -Path 'Function:\global:New-ContosoWidget' -Value ([System.Management.Automation.ScriptBlock]::Create('[CmdletBinding()] param([System.String] $Name)'))

        function Get-ParseError
        {
            param([System.String] $Content)

            $errors = $null
            $null = [System.Management.Automation.Language.Parser]::ParseInput($Content, [ref] $null, [ref] $errors)
            return $errors
        }
    }

    AfterAll {
        Remove-Item -Path 'Function:\New-M365DSCFakeWidget', 'Function:\Get-M365DSCFakeWidget', 'Function:\Remove-M365DSCFakeWidget', 'Function:\New-M365DSCFakeScope', 'Function:\Get-M365DSCFakeGadget', 'Function:\Get-ContosoGadget', 'Function:\New-ContosoWidget' -ErrorAction SilentlyContinue
    }

    Describe 'Get-M365DSCGenericCmdletInfo' {
        BeforeAll {
            $script:info = Get-M365DSCGenericCmdletInfo -CmdLetNoun 'M365DSCFakeWidget' -Workload 'MicrosoftTeams' -WarningAction SilentlyContinue
        }

        It 'Marks only the primary key as key and as mandatory when several parameters are mandatory' {
            $script:info.PrimaryKey | Should -Be 'Name'
            @($script:info.Properties | Where-Object -FilterScript { $_.IsKey }).Name | Should -Be @('Name')
            ($script:info.Properties | Where-Object -FilterScript { $_.Name -eq 'Name' }).IsMandatory | Should -BeTrue
            ($script:info.Properties | Where-Object -FilterScript { $_.Name -eq 'LanguageId' }).IsMandatory | Should -BeFalse
        }

        It 'Leaves out the pipeline and proxy plumbing parameters' {
            $script:info.Properties.Name | Should -Not -Contain 'HttpPipelinePrepend'
            $script:info.Properties.Name | Should -Not -Contain 'Break'
            $script:info.Properties.Name | Should -Not -Contain 'Force'
        }

        It 'Unwraps Nullable and PSListModifier parameters of a Teams cmdlet' {
            ($script:info.Properties | Where-Object -FilterScript { $_.Name -eq 'Enabled' }).ClrType | Should -Be 'System.Nullable[System.Boolean]'
            ($script:info.Properties | Where-Object -FilterScript { $_.Name -eq 'Members' }).ClrType | Should -Be 'System.String[]'
        }

        It 'Leaves out Force for a cmdlet of another workload too' {
            $exchangeInfo = Get-M365DSCGenericCmdletInfo -CmdLetNoun 'M365DSCFakeWidget' -Workload 'ExchangeOnline' -WarningAction SilentlyContinue

            $exchangeInfo.Properties.Name | Should -Not -Contain 'Force'
        }

        It 'Detects NameFilter as the filter parameter and -First/-Skip as paging' {
            $script:info.FilterParameterName | Should -Be 'NameFilter'
            $script:info.SupportsFilter | Should -BeTrue
            $script:info.SupportsPaging | Should -BeTrue
        }

        It 'Looks the instance up through NameFilter when the Get cmdlet has no parameter named after the key' {
            $script:info.GetLookup.Mode | Should -Be 'NameFilter'
        }

        It 'Records the key parameters of the Remove cmdlet and whether it supports Confirm' {
            $script:info.RemoveKeyParameters | Should -Be @('Id')
            $script:info.RemoveSupportsConfirm | Should -BeFalse
        }
    }

    Describe 'Get-M365DSCGenericCmdletInfo for a cmdlet without a default parameter set' {
        BeforeAll {
            $script:scopeInfo = Get-M365DSCGenericCmdletInfo -CmdLetNoun 'M365DSCFakeScope' -Workload 'SecurityComplianceCenter' -WarningAction SilentlyContinue
        }

        It 'Takes the parameters of every parameter set' {
            $script:scopeInfo.Properties.Name | Should -Contain 'FilterConditions'
            $script:scopeInfo.Properties.Name | Should -Contain 'RawQuery'
        }

        It 'Marks the key mandatory only when every parameter set requires it, and no other property' {
            ($script:scopeInfo.Properties | Where-Object -FilterScript { $_.Name -eq 'Name' }).IsMandatory | Should -BeTrue
            ($script:scopeInfo.Properties | Where-Object -FilterScript { $_.Name -eq 'LocationType' }).IsMandatory | Should -BeFalse
            ($script:scopeInfo.Properties | Where-Object -FilterScript { $_.Name -eq 'FilterConditions' }).IsMandatory | Should -BeFalse
            ($script:scopeInfo.Properties | Where-Object -FilterScript { $_.Name -eq 'RawQuery' }).IsMandatory | Should -BeFalse
        }

        It 'Prefers a mandatory Name over an earlier mandatory parameter as primary key' {
            $script:scopeInfo.PrimaryKey | Should -Be 'Name'
        }
    }

    Describe 'A Security & Compliance resource generated from implicit remoting proxy cmdlets' {
        BeforeAll {
            New-Module -Name 'tmpEXO_m365dscfake' -ScriptBlock {
                function Get-M365DSCFakeProxyScope
                {
                    [CmdletBinding()]
                    param([System.Object] $Identity)
                }

                function New-M365DSCFakeProxyScope
                {
                    [CmdletBinding()]
                    param(
                        [Parameter(Mandatory = $true)] [System.String] $Name,
                        [Parameter(Mandatory = $true)] [System.Object] $LocationType,
                        [System.String] $Comment
                    )
                }

                function Set-M365DSCFakeProxyScope
                {
                    [CmdletBinding()]
                    param(
                        [Parameter(Mandatory = $true)] [System.Object] $Identity,
                        [System.String] $Comment
                    )
                }

                function Remove-M365DSCFakeProxyScope
                {
                    [CmdletBinding(SupportsShouldProcess = $true)]
                    param([Parameter(Mandatory = $true)] [System.Object] $Identity)
                }
            } | Import-Module -Global

            $cmdletInfo = Get-M365DSCGenericCmdletInfo -CmdLetNoun 'M365DSCFakeProxyScope' -Workload 'SecurityComplianceCenter' -WarningAction SilentlyContinue
            $script:proxyModel = New-M365DSCResourceModel -ResourceName 'SCFakeProxyScope' `
                -Workload 'SecurityComplianceCenter' `
                -CmdletInfo $cmdletInfo `
                -Properties $cmdletInfo.Properties `
                -CmdLetNoun 'M365DSCFakeProxyScope' `
                -CmdLetVerb 'New'
        }

        AfterAll {
            Remove-Module -Name 'tmpEXO_m365dscfake' -Force -ErrorAction SilentlyContinue
        }

        It 'Records the real module instead of the temporary proxy module in settings.json' {
            $settings = (New-M365DSCSettingsFile -ResourceModel $script:proxyModel -WarningAction SilentlyContinue) | ConvertFrom-Json

            @($settings.commands.module) | Should -Be @('ExchangeOnlineManagement')
        }

        It 'Declares Exchange.ManageAsApp as the application permission in settings.json' {
            $settings = (New-M365DSCSettingsFile -ResourceModel $script:proxyModel -WarningAction SilentlyContinue) | ConvertFrom-Json

            $settings.permissions.'Office 365 Exchange Online'.application.read.name | Should -Be 'Exchange.ManageAsApp'
            $settings.permissions.'Office 365 Exchange Online'.application.update.name | Should -Be 'Exchange.ManageAsApp'
        }

        It 'Removes what the Set cmdlet does not accept and passes the key as Identity on update' {
            $block = New-M365DSCSetInvocationBlock -ResourceModel $script:proxyModel -Operation 'Update'

            $block | Should -Match ([System.Text.RegularExpressions.Regex]::Escape("`$updateParameters.Remove('Name') | Out-Null"))
            $block | Should -Match ([System.Text.RegularExpressions.Regex]::Escape("`$updateParameters.Remove('LocationType') | Out-Null"))
            $block | Should -Match ([System.Text.RegularExpressions.Regex]::Escape('$updateParameters.Identity = $this.Name'))
            $block | Should -Not -Match "Remove\('Comment'\)"
            Get-ParseError -Content $block | Should -BeNullOrEmpty
        }

        It 'Never passes IsSingleInstance as the Identity of a singleton' {
            $cmdletInfo = Get-M365DSCGenericCmdletInfo -CmdLetNoun 'M365DSCFakeProxyScope' -CmdLetVerb 'Set' -Workload 'SecurityComplianceCenter' -WarningAction SilentlyContinue
            $singletonModel = New-M365DSCResourceModel -ResourceName 'SCFakeProxySetting' `
                -Workload 'SecurityComplianceCenter' `
                -CmdletInfo $cmdletInfo `
                -Properties $cmdletInfo.Properties `
                -IsSingleInstance $true `
                -CmdLetNoun 'M365DSCFakeProxyScope' `
                -CmdLetVerb 'Set'

            @($singletonModel.SchemaProperties | Where-Object -Property IsKey -EQ $true).Name | Should -Be @('IsSingleInstance')
            New-M365DSCGetInstanceBlock -ResourceModel $singletonModel | Should -Not -Match 'IsSingleInstance'
            New-M365DSCSetInvocationBlock -ResourceModel $singletonModel -Operation 'Update' | Should -Not -Match 'Identity ='
        }

        It 'Keeps Confirm in the stub of a cmdlet that supports it' {
            $stub = Get-M365DSCCommandStub -Command (Get-Command -Name 'Remove-M365DSCFakeProxyScope')

            $stub | Should -Match '\$Confirm'
            $stub | Should -Not -Match '\$WhatIf'
            Get-ParseError -Content $stub | Should -BeNullOrEmpty
        }
    }

    Describe 'Parameters without a System type' {
        It 'Warns about a parameter that is generated as a string' {
            $info = Get-M365DSCGenericCmdletInfo -CmdLetNoun 'M365DSCFakeWidget' -Workload 'MicrosoftTeams' -WarningAction SilentlyContinue
            @($info.Warnings | Where-Object -FilterScript { $_ -like "Parameter 'Menu'*" }).Count | Should -Be 1
            @($info.Warnings | Where-Object -FilterScript { $_ -like "Parameter 'Name'*" }).Count | Should -Be 0
        }

        It 'Takes the type of a Teams parameter declared as System.Object from its help' {
            Mock -CommandName Get-Help -ParameterFilter { $Parameter -eq 'AppIds' } -MockWith {
                return [PSCustomObject] @{ type = [PSCustomObject] @{ name = 'PSListModifier' } }
            }
            Mock -CommandName Get-Help -ParameterFilter { $Parameter -eq 'Pattern' } -MockWith {
                return [PSCustomObject] @{ type = [PSCustomObject] @{ name = 'String' } }
            }

            Resolve-M365DSCParameterType -ParameterType ([System.Object]) -CmdletName 'New-CsFake' -ParameterName 'AppIds' |
                Should -Be ([System.String[]])
            Resolve-M365DSCParameterType -ParameterType ([System.Object]) -CmdletName 'New-CsFake' -ParameterName 'Pattern' |
                Should -Be ([System.String])
        }
    }

    Describe 'New-M365DSCResourceModel for an entity read through a path parameter' {
        BeforeAll {
            $script:cmdletInfo = @{
                APIVersion          = 'v1.0'
                ActualType          = 'crossTenantIdentitySyncPolicyPartner'
                GetCmdlet           = 'Get-MgFakePartnerSync'
                NewCmdlet           = 'Set-MgFakePartnerSync'
                UpdateCmdlet        = 'Set-MgFakePartnerSync'
                UpdateVerb          = 'Set'
                RemoveCmdlet        = 'Remove-MgFakePartnerSync'
                GetKeyParameters    = @('CrossTenantAccessPolicyConfigurationPartnerTenantId')
                NewKeyParameters    = @('CrossTenantAccessPolicyConfigurationPartnerTenantId')
                UpdateKeyParameters = @('CrossTenantAccessPolicyConfigurationPartnerTenantId')
                RemoveKeyParameters = @('CrossTenantAccessPolicyConfigurationPartnerTenantId')
                SupportsAll         = $false
                SupportsFilter      = $false
                SupportsNew         = $false
                HasAssignments      = $false
                Warnings            = @("Cmdlet 'New-MgFakePartnerSync' does not exist.")
            }
            $properties = @(
                New-M365DSCPropertyModel -Name 'DisplayName' -GraphName 'displayName'
                New-M365DSCPropertyModel -Name 'TenantId' -GraphName 'tenantId'
                New-M365DSCPropertyModel -Name 'IsSyncAllowed' -GraphName 'isSyncAllowed' -Type 'Edm.Boolean'
            )
            $script:model = New-M365DSCResourceModel -ResourceName 'AADFakePartnerSync' -Workload 'MicrosoftGraph' `
                -CmdletInfo $script:cmdletInfo -Properties $properties -CmdLetNoun 'MgFakePartnerSync' -WarningAction SilentlyContinue
        }

        It 'Leaves out an entity property that collides with an authentication property' {
            $script:model.SchemaProperties.Name | Should -Not -Contain 'TenantId'
            $script:model.ExcludedPropertyReasons['TenantId'] | Should -Be 'CollidesWithAuthenticationProperty'
            @($script:model.Properties | Where-Object -FilterScript { $_.Name -eq 'TenantId' }).Count | Should -Be 1
        }

        It 'Uses the Get path parameter as the key instead of DisplayName' {
            $script:model.PrimaryKey | Should -Be 'CrossTenantAccessPolicyConfigurationPartnerTenantId'
            $script:model.AlternativeKey | Should -BeNullOrEmpty
            @($script:model.SchemaProperties | Where-Object -FilterScript { $_.IsKey }).Name | Should -Be @('CrossTenantAccessPolicyConfigurationPartnerTenantId')
        }

        It 'Carries the acquisition and collision warnings for the summary' {
            @($script:model.Warnings | Where-Object -FilterScript { $_ -like "Cmdlet 'New-MgFakePartnerSync'*" }).Count | Should -Be 1
            @($script:model.Warnings | Where-Object -FilterScript { $_ -like "Property 'TenantId'*" }).Count | Should -Be 1
        }

        It 'Records the collision reason in settings.json' {
            $settings = New-M365DSCSettingsFile -ResourceModel $script:model -WarningAction SilentlyContinue | ConvertFrom-Json
            ($settings.excludedProperties | Where-Object -FilterScript { $_.name -eq 'TenantId' }).reason | Should -Be 'CollidesWithAuthenticationProperty'
        }

        It 'Generates a module that reads the key from the instance and has no duplicate hashtable keys' {
            $module = New-M365DSCClassModuleFile -ResourceModel $script:model
            $module | Should -Match ([System.Text.RegularExpressions.Regex]::Escape('= $this.CrossTenantAccessPolicyConfigurationPartnerTenantId'))
            $module | Should -Match ([System.Text.RegularExpressions.Regex]::Escape('Set-MgFakePartnerSync -CrossTenantAccessPolicyConfigurationPartnerTenantId $this.CrossTenantAccessPolicyConfigurationPartnerTenantId -BodyParameter $createParameters'))
            $errors = Get-ParseError -Content $module
            @($errors | Where-Object -FilterScript { $_.Message -notlike '*M365DSCResourceBase*' }) | Should -BeNullOrEmpty
        }
    }

    Describe 'Get-M365DSCGraphCmdletInfo without a New cmdlet' {
        BeforeAll {
            if ($null -eq (Get-Command -Name 'Find-MgGraphCommand' -ErrorAction SilentlyContinue))
            {
                Set-Item -Path 'Function:\global:Find-MgGraphCommand' -Value ([System.Management.Automation.ScriptBlock]::Create('param($Command, $ApiVersion)'))
            }
            $fakeGraphModule = [System.Management.Automation.ScriptBlock]::Create(@'
function Get-MgFakePartnerSync
{
    [CmdletBinding(DefaultParameterSetName = 'Get')]
    param([Parameter(Mandatory = $true, ParameterSetName = 'Get')] [System.String] $CrossTenantAccessPolicyConfigurationPartnerTenantId)
}

function Set-MgFakePartnerSync
{
    [CmdletBinding(DefaultParameterSetName = 'Set')]
    param([Parameter(Mandatory = $true, ParameterSetName = 'Set')] [System.String] $CrossTenantAccessPolicyConfigurationPartnerTenantId, [Parameter(ParameterSetName = 'Set')] [System.Collections.Hashtable] $BodyParameter)
}
'@)
            New-Module -Name 'M365DSCFakeGraphModule' -ScriptBlock $fakeGraphModule | Import-Module -Global

            Mock -CommandName Find-MgGraphCommand -MockWith {
                if ($Command -like 'Get-*')
                {
                    return [PSCustomObject] @{ OutputType = 'IMicrosoftGraphCrossTenantIdentitySyncPolicyPartner'; URI = '/policies/fake'; Variants = @('Get') }
                }
                return $null
            }
            Mock -CommandName Import-Module -MockWith {
            }
        }

        AfterAll {
            Remove-Module -Name 'M365DSCFakeGraphModule' -ErrorAction SilentlyContinue
        }

        It 'Creates through the Set cmdlet and its key parameters' {
            $info = Get-M365DSCGraphCmdletInfo -CmdLetNoun 'MgFakePartnerSync' -AllowPrompt $false -WarningAction SilentlyContinue
            $info.SupportsNew | Should -BeFalse
            $info.SupportsRemove | Should -BeFalse
            $info.NewCmdlet | Should -Be 'Set-MgFakePartnerSync'
            $info.NewKeyParameters | Should -Be @('CrossTenantAccessPolicyConfigurationPartnerTenantId')
            @($info.Warnings | Where-Object -FilterScript { $_ -like "Cmdlet 'New-MgFakePartnerSync'*" }).Count | Should -Be 1
        }

        It 'Warns that GetExportInstances() must enumerate the parent collection when the Get cmdlet cannot list' {
            $info = Get-M365DSCGraphCmdletInfo -CmdLetNoun 'MgFakePartnerSync' -AllowPrompt $false -WarningAction SilentlyContinue
            @($info.Warnings | Where-Object -FilterScript { $_ -like "Cmdlet 'Get-MgFakePartnerSync' cannot list instances*" }).Count | Should -Be 1
        }
    }

    Describe 'Get-M365DSCGenericLookup' {
        It 'Passes the key directly when the Get cmdlet has a parameter of the same name' {
            $lookup = Get-M365DSCGenericLookup -GetCommand (Get-Command -Name 'Get-M365DSCFakeWidget') -PrimaryKey 'Identity'
            $lookup.Mode | Should -Be 'Direct'
            $lookup.Parameter | Should -Be 'Identity'
        }

        It 'Passes a name to Identity when the workload accepts it' {
            $lookup = Get-M365DSCGenericLookup -GetCommand (Get-Command -Name 'Get-M365DSCFakeWidget') -PrimaryKey 'Name' -IdentityTakesName
            $lookup.Mode | Should -Be 'Direct'
            $lookup.Parameter | Should -Be 'Identity'
        }

        It 'Does not pass a name to Identity otherwise' {
            $lookup = Get-M365DSCGenericLookup -GetCommand (Get-Command -Name 'Get-M365DSCFakeGadget') -PrimaryKey 'Name'
            $lookup.Mode | Should -Be 'List'
        }
    }

    Describe 'New-M365DSCGetInstanceBlock for a non-Graph resource' {
        BeforeAll {
            function New-FakeModel
            {
                param([System.String] $Mode, [System.String] $Parameter)

                return [PSCustomObject] @{
                    Workload   = 'MicrosoftTeams'
                    PrimaryKey = 'Name'
                    Cmdlets    = @{
                        GetCmdlet             = 'Get-M365DSCFakeGadget'
                        RemoveCmdlet          = 'Remove-M365DSCFakeWidget'
                        GetLookup             = @{ Mode = $Mode; Parameter = $Parameter }
                        RemoveKeyParameters   = @('Id')
                        RemoveSupportsConfirm = $false
                        SingletonIdentity     = 'Global'
                    }
                }
            }
        }

        It 'Lists and matches the key through a local, never through $this inside the script block' {
            $block = New-M365DSCGetInstanceBlock -ResourceModel (New-FakeModel -Mode 'List')

            $block | Should -Match ([System.Text.RegularExpressions.Regex]::Escape('$lookupKey = $this.Name'))
            $block | Should -Match ([System.Text.RegularExpressions.Regex]::Escape('$getValue = Get-M365DSCFakeGadget -ErrorAction Stop |'))
            $block | Should -Match ([System.Text.RegularExpressions.Regex]::Escape('Where-Object -FilterScript { $_.Name -eq $lookupKey }'))
            $block | Should -Not -Match 'FilterScript \{[^}]*\$this'
            Get-ParseError -Content $block | Should -BeNullOrEmpty
        }

        It 'Reads the key directly and hides only that the object does not exist' {
            $block = New-M365DSCGetInstanceBlock -ResourceModel (New-FakeModel -Mode 'Direct' -Parameter 'Identity')

            $block | Should -Match ([System.Text.RegularExpressions.Regex]::Escape('$getValue = Invoke-M365DSCCommand -ScriptBlock { Get-M365DSCFakeGadget -Identity $this.Name -ErrorAction Stop } -SuppressNotFoundError'))
            Get-ParseError -Content $block | Should -BeNullOrEmpty
        }

        It 'Narrows the list with NameFilter' {
            New-M365DSCGetInstanceBlock -ResourceModel (New-FakeModel -Mode 'NameFilter' -Parameter 'NameFilter') |
                Should -Match ([System.Text.RegularExpressions.Regex]::Escape('Get-M365DSCFakeGadget -NameFilter $lookupKey -ErrorAction Stop |'))
        }

        It 'Removes the instance with the Id of the service object instead of the key' {
            $block = New-M365DSCSetInvocationBlock -ResourceModel (New-FakeModel -Mode 'List') -Operation 'Remove'

            $block | Should -Match ([System.Text.RegularExpressions.Regex]::Escape('$instanceToRemove = $null'))
            $block | Should -Match ([System.Text.RegularExpressions.Regex]::Escape('Remove-M365DSCFakeWidget -Id $instanceToRemove.Id | Out-Null'))
            $block | Should -Not -Match 'Confirm'
            Get-ParseError -Content $block | Should -BeNullOrEmpty
        }

        It 'Reads the only instance of a singleton without a key, and the Global one for Teams' {
            $block = New-M365DSCGetInstanceBlock -ResourceModel (New-FakeModel -Mode 'Singleton')
            $block.Trim() | Should -Be '$getValue = Get-M365DSCFakeGadget -ErrorAction Stop'

            $block = New-M365DSCGetInstanceBlock -ResourceModel (New-FakeModel -Mode 'Singleton' -Parameter 'Identity')
            $block.Trim() | Should -Be "`$getValue = Get-M365DSCFakeGadget -Identity 'Global' -ErrorAction Stop"
        }
    }

    Describe 'A Teams policy and a Teams singleton' {
        BeforeAll {
            New-Module -Name 'M365DSCFakeTeams' -ScriptBlock {
                function Get-CsM365DSCFakePolicy
                {
                    [CmdletBinding()]
                    param([System.String] $Identity, [System.String] $Filter)
                }

                function New-CsM365DSCFakePolicy
                {
                    [CmdletBinding()]
                    param(
                        [Parameter(Mandatory = $true)] [System.String] $Identity,
                        [System.String] $Name,
                        [System.String] $Description,
                        [System.Nullable[System.Boolean]] $Enabled,
                        [System.Management.Automation.SwitchParameter] $Force
                    )
                }

                function Set-CsM365DSCFakePolicy
                {
                    [CmdletBinding()]
                    param(
                        [Parameter(Mandatory = $true)] [System.String] $Identity,
                        [System.String] $Name,
                        [System.String] $Description,
                        [System.Nullable[System.Boolean]] $Enabled,
                        [System.Management.Automation.SwitchParameter] $Force
                    )
                }

                function Remove-CsM365DSCFakePolicy
                {
                    [CmdletBinding(SupportsShouldProcess = $true)]
                    param([Parameter(Mandatory = $true)] [System.String] $Identity)
                }

                function Get-CsM365DSCFakeConfiguration
                {
                    [CmdletBinding()]
                    param([System.String] $Identity, [System.String] $Filter)
                }

                function Set-CsM365DSCFakeConfiguration
                {
                    [CmdletBinding()]
                    param(
                        [Parameter(Mandatory = $true)] [System.String] $Identity,
                        [System.Management.Automation.PSListModifier[System.String]] $BlockedUsers,
                        [System.Nullable[System.Boolean]] $Enabled,
                        [System.Management.Automation.SwitchParameter] $Force
                    )
                }
            } | Import-Module -Global

            $policyInfo = Get-M365DSCGenericCmdletInfo -CmdLetNoun 'CsM365DSCFakePolicy' -Workload 'MicrosoftTeams' -WarningAction SilentlyContinue
            $script:policyModel = New-M365DSCResourceModel -ResourceName 'TeamsFakePolicy' `
                -Workload 'MicrosoftTeams' `
                -CmdletInfo $policyInfo `
                -Properties $policyInfo.Properties `
                -CmdLetNoun 'CsM365DSCFakePolicy' `
                -CmdLetVerb 'New'
            $script:policyModule = New-M365DSCClassModuleFile -ResourceModel $script:policyModel

            $configurationInfo = Get-M365DSCGenericCmdletInfo -CmdLetNoun 'CsM365DSCFakeConfiguration' -CmdLetVerb 'Set' -Workload 'MicrosoftTeams' -WarningAction SilentlyContinue
            $script:configurationModel = New-M365DSCResourceModel -ResourceName 'TeamsFakeConfiguration' `
                -Workload 'MicrosoftTeams' `
                -CmdletInfo $configurationInfo `
                -Properties $configurationInfo.Properties `
                -IsSingleInstance $true `
                -CmdLetNoun 'CsM365DSCFakeConfiguration' `
                -CmdLetVerb 'Set'
            $script:configurationModule = New-M365DSCClassModuleFile -ResourceModel $script:configurationModel
        }

        AfterAll {
            Remove-Module -Name 'M365DSCFakeTeams' -Force -ErrorAction SilentlyContinue
        }

        It 'Keys a policy on Identity alone, also when it has a Name' {
            @($script:policyModel.SchemaProperties | Where-Object -FilterScript { $_.IsKey }).Name | Should -Be @('Identity')
            $script:policyModel.AlternativeKey | Should -BeNullOrEmpty
        }

        It 'Reports the desired Identity and compares the exported one without its Tag prefix' {
            $script:policyModule | Should -Match ([System.Text.RegularExpressions.Regex]::Escape('Identity    = $this.Identity'))
            $script:policyModule | Should -Match ([System.Text.RegularExpressions.Regex]::Escape("if (-not `$this.ExportedInstance -or `$this.ExportedInstance.Identity.Replace('Tag:', '') -ne `$this.Identity)"))
            $script:policyModule | Should -Match ([System.Text.RegularExpressions.Regex]::Escape("Identity = `$Instance.Identity.Replace('Tag:', '')"))
            $script:policyModule | Should -Match ([System.Text.RegularExpressions.Regex]::Escape('return $this.AsResult($result)'))
        }

        It 'Removes a policy by its Identity and exports every policy by default' {
            $script:policyModule | Should -Match ([System.Text.RegularExpressions.Regex]::Escape('Remove-CsM365DSCFakePolicy -Identity $this.Identity -Confirm:$false | Out-Null'))
            $script:policyModule | Should -Not -Match 'instanceToRemove'
            $script:policyModule | Should -Match ([System.Text.RegularExpressions.Regex]::Escape("[System.String] `$Filter = '*'"))
            @(Get-ParseError -Content $script:policyModule | Where-Object -FilterScript { $_.Message -notlike '*M365DSCResourceBase*' }) | Should -BeNullOrEmpty
        }

        It 'Gives a singleton the IsSingleInstance key and no Identity' {
            @($script:configurationModel.SchemaProperties | Where-Object -FilterScript { $_.IsKey }).Name | Should -Be @('IsSingleInstance')
            $script:configurationModel.SchemaProperties.Name | Should -Not -Contain 'Identity'
            ($script:configurationModel.SchemaProperties | Where-Object -FilterScript { $_.Name -eq 'BlockedUsers' }).ClrType | Should -Be 'System.String[]'
        }

        It 'Reads, updates and exports the Global instance of a singleton' {
            $script:configurationModule | Should -Match ([System.Text.RegularExpressions.Regex]::Escape("`$getValue = Get-CsM365DSCFakeConfiguration -Identity 'Global' -ErrorAction Stop"))
            $script:configurationModule | Should -Match ([System.Text.RegularExpressions.Regex]::Escape("`r`n            `$updateParameters.Identity = 'Global'`r`n"))
            $script:configurationModule | Should -Match ([System.Text.RegularExpressions.Regex]::Escape("return Get-CsM365DSCFakeConfiguration -Identity 'Global' -ErrorAction Stop"))
            $script:configurationModule | Should -Not -Match '\$Filter|enumIsSingleInstance'
            @(Get-ParseError -Content $script:configurationModule | Where-Object -FilterScript { $_.Message -notlike '*M365DSCResourceBase*' }) | Should -BeNullOrEmpty
        }

        It 'Writes only the update example and mocks only existing cmdlets for a singleton' {
            $exampleFolder = Join-Path -Path $TestDrive -ChildPath 'TeamsFakeConfiguration'
            New-M365DSCExampleFile -ResourceModel $script:configurationModel -DestinationFolder $exampleFolder

            @(Get-ChildItem -Path $exampleFolder).Name | Should -Be @('2-Update.ps1')

            $unitTest = New-M365DSCUnitTestFile -ResourceModel $script:configurationModel
            $unitTest | Should -Not -Match 'New-CsM365DSCFakeConfiguration|Remove-CsM365DSCFakeConfiguration'
            $unitTest | Should -Match 'Mock -CommandName Set-CsM365DSCFakeConfiguration'
            Get-ParseError -Content $unitTest | Should -BeNullOrEmpty
        }

        It 'Records the reason and note of a skipped property in settings.json' {
            $policyInfo = Get-M365DSCGenericCmdletInfo -CmdLetNoun 'CsM365DSCFakePolicy' -Workload 'MicrosoftTeams' -WarningAction SilentlyContinue
            $model = New-M365DSCResourceModel -ResourceName 'TeamsFakePolicy' `
                -Workload 'MicrosoftTeams' `
                -CmdletInfo $policyInfo `
                -Properties $policyInfo.Properties `
                -ParametersToSkip @('Name', @{ Name = 'Description'; Reason = 'OwnedByOtherResource'; Note = 'TeamsFakeDescription manages the description.' }) `
                -CmdLetNoun 'CsM365DSCFakePolicy' `
                -CmdLetVerb 'New'

            $model.SchemaProperties.Name | Should -Not -Contain 'Description'
            $settings = New-M365DSCSettingsFile -ResourceModel $model | ConvertFrom-Json
            $description = $settings.excludedProperties | Where-Object -FilterScript { $_.name -eq 'Description' }
            $description.reason | Should -Be 'OwnedByOtherResource'
            $description.note | Should -Be 'TeamsFakeDescription manages the description.'
            ($settings.excludedProperties | Where-Object -FilterScript { $_.name -eq 'Name' }).reason | Should -Be 'NotConfigurable'
        }
    }

    Describe 'Get-M365DSCPossibleValue' {
        It 'Reads the values of <Case>' -TestCases @(
            @{ Case = 'a sentence with a colon'; Description = 'The label. Possible values are: Unverified, External. When set to Unverified, nothing.'; Expected = @('Unverified', 'External') }
            @{ Case = 'a list joined with and'; Description = "Indicates the mode. Possible values are Enabled and ' Disabled ."; Expected = @('Enabled', 'Disabled') }
            @{ Case = 'a pipe separated list'; Description = 'Supported values: Disabled | Monitor | Whisper When set to Disabled, nothing.'; Expected = @('Disabled', 'Monitor', 'Whisper') }
            @{ Case = 'a value label'; Description = 'Rooms can place calls. Value: Enabled, Disabled'; Expected = @('Enabled', 'Disabled') }
        ) {
            Get-M365DSCPossibleValue -Description $Description | Should -Be $Expected
        }

        It 'Reads nothing from <Case>' -TestCases @(
            @{ Case = 'a range'; Description = 'Possible values are any number between 1 and 10.' }
            @{ Case = 'a single value'; Description = 'Possible values are: Enabled.' }
            @{ Case = 'text without a list'; Description = 'Specifies whether the policy is enabled.' }
        ) {
            Get-M365DSCPossibleValue -Description $Description | Should -BeNullOrEmpty
        }
    }

    Describe 'Update-M365DSCResourceStub' {
        BeforeEach {
            $script:resourceRoot = Join-Path -Path $TestDrive -ChildPath 'DscResources'
            $resourceFolder = Join-Path -Path $script:resourceRoot -ChildPath 'MSFT_FakeResource'
            $null = New-Item -Path $resourceFolder -ItemType Directory -Force
            Set-Content -Path (Join-Path -Path $resourceFolder -ChildPath 'MSFT_FakeResource.psm1') -Value @(
                'function Get-FakeResourceHelper { New-ContosoWidget -Name "a" }'
                'Get-FakeResourceHelper'
                'Get-ContosoGadget -Id "x" | Write-Verbose'
                'Write-M365DSCHost -Message "x"'
            )
            Set-Content -Path (Join-Path -Path $resourceFolder -ChildPath 'settings.json') -Value '{ "generatedFrom": { "workload": "MicrosoftTeams" } }'

            $script:stubFile = Join-Path -Path $TestDrive -ChildPath 'ResourceStubs.psm1'
            Set-Content -Path $script:stubFile -Value @('#region MicrosoftTeams', '#endregion')
        }

        It 'Adds stubs for the workload cmdlets the module calls and nothing else' {
            $added = Update-M365DSCResourceStub -ResourceName 'FakeResource' -Path $script:resourceRoot -StubFilePath $script:stubFile

            $added | Should -Be @('Get-ContosoGadget', 'New-ContosoWidget')
            $functions = @(Get-Content -Path $script:stubFile | Where-Object -FilterScript { $_ -like 'function *' })
            $functions | Should -Be @('function Get-ContosoGadget', 'function New-ContosoWidget')
        }

        It 'Adds the stub of a custom Graph shim cmdlet to the region of its source module' {
            $shim = New-Module -Name 'M365DSCGraphShim' -ScriptBlock { function Get-MgBetaFakeSetting { [CmdletBinding()] param([Parameter()] [System.String] $FakeSettingId) } }
            Mock -CommandName Get-M365DSCCustomShimCmdlet -MockWith {
                if ($Name -eq 'Get-MgBetaFakeSetting')
                {
                    return [PSCustomObject] @{ SourceModule = 'Microsoft.Graph.Beta.Fake' }
                }
            }
            Mock -CommandName Import-M365DSCCustomShimCmdlet -MockWith { Import-Module -ModuleInfo $shim -Global }
            Add-Content -Path (Join-Path -Path $script:resourceRoot -ChildPath 'MSFT_FakeResource/MSFT_FakeResource.psm1') -Value 'Get-MgBetaFakeSetting -FakeSettingId "x"'

            Update-M365DSCResourceStub -ResourceName 'FakeResource' -Path $script:resourceRoot -StubFilePath $script:stubFile |
                Should -Contain 'Get-MgBetaFakeSetting'
            Get-Content -Path $script:stubFile -Raw | Should -Match '(?s)#region Microsoft\.Graph\.Beta\.Fake\r?\nfunction Get-MgBetaFakeSetting'

            Remove-Module -ModuleInfo $shim
        }

        It 'Adds nothing on a second run' {
            $null = Update-M365DSCResourceStub -ResourceName 'FakeResource' -Path $script:resourceRoot -StubFilePath $script:stubFile

            Update-M365DSCResourceStub -ResourceName 'FakeResource' -Path $script:resourceRoot -StubFilePath $script:stubFile |
                Should -BeNullOrEmpty
        }
    }

    Describe 'ConvertTo-M365DSCPlainDescription' {
        It 'Removes note callouts' {
            ConvertTo-M365DSCPlainDescription -Description 'Enables the feature. > [!NOTE] > The account needs a license.' |
                Should -Be 'Enables the feature. The account needs a license.'
        }

        It 'Removes link targets in parentheses and code marks' {
            ConvertTo-M365DSCPlainDescription -Description 'Create it with `New-CsThing` (https://learn.microsoft.com/powershell/module/microsoftteams/new-csthing)cmdlet.' |
                Should -Be 'Create it with New-CsThing cmdlet.'
        }

        It 'Drops the applicability callout and starts with Specifies' {
            ConvertTo-M365DSCPlainDescription -Description 'Applicable: Microsoft Teams This property specifies whether users can send texts.' |
                Should -Be 'Specifies whether users can send texts.'
        }

        It 'Turns a numbered list into sentences' {
            ConvertTo-M365DSCPlainDescription -Description 'Enables the feature. 1. The account must have a license 1. Voice response is enabled automatically' |
                Should -Be 'Enables the feature. The account must have a license. Voice response is enabled automatically.'
        }

        It 'Turns a bulleted list into sentences' {
            ConvertTo-M365DSCPlainDescription -Description 'Possible values are: - None: No extension - Office: Adds the office' |
                Should -Be 'Possible values are: None: No extension. Office: Adds the office.'
        }

        It 'Keeps a single dash inside a sentence' {
            ConvertTo-M365DSCPlainDescription -Description 'The name - usually the display name.' |
                Should -Be 'The name - usually the display name.'
        }

        It 'Turns a PARAMVALUE list into a sentence' {
            ConvertTo-M365DSCPlainDescription -Description 'The voice to use. PARAMVALUE: Alloy | Echo | Shimmer' |
                Should -Be 'The voice to use. Possible values are: Alloy, Echo, Shimmer.'
        }

        It 'Writes the allowed values as one sentence' {
            ConvertTo-M365DSCPlainDescription -Description "Indicates the mode. Possible values are Enabled and ' Disabled ." |
                Should -Be 'Indicates the mode. Possible values are: Enabled, Disabled.'
            ConvertTo-M365DSCPlainDescription -Description 'Supported values: Disabled | Monitor When set to Disabled, nothing.' |
                Should -Be 'Possible values are: Disabled, Monitor. When set to Disabled, nothing.'
        }
    }

    Describe 'New-M365DSCExportGetAllBlock' {
        It 'Pages with -First/-Skip and passes the filter through the detected parameter' {
            $model = [PSCustomObject] @{
                Cmdlets              = @{
                    GetCmdlet           = 'Get-M365DSCFakeWidget'
                    SupportsFilter      = $true
                    FilterParameterName = 'NameFilter'
                    SupportsPaging      = $true
                }
                IsAdditionalProperty = $false
                HasAssignments       = $false
                SelectedODataType    = $null
            }

            $block = New-M365DSCExportGetAllBlock -ResourceModel $model

            $block | Should -Match ([System.Text.RegularExpressions.Regex]::Escape('$getParameters.NameFilter = $this.Filter'))
            $block | Should -Match ([System.Text.RegularExpressions.Regex]::Escape('Get-M365DSCFakeWidget @getParameters -Skip $offset'))
            Get-ParseError -Content $block | Should -BeNullOrEmpty
        }

        It 'Keeps the single call with -Filter when the cmdlet does not page' {
            $model = [PSCustomObject] @{
                Cmdlets              = @{
                    GetCmdlet      = 'Get-M365DSCFakeWidget'
                    SupportsFilter = $true
                }
                IsAdditionalProperty = $false
                HasAssignments       = $false
                SelectedODataType    = $null
            }

            New-M365DSCExportGetAllBlock -ResourceModel $model |
                Should -Match ([System.Text.RegularExpressions.Regex]::Escape('Get-M365DSCFakeWidget -Filter $this.Filter'))
        }
    }

    Describe 'Get-M365DSCWorkloadDefault' {
        It 'Returns the Teams module, roles and stub region' {
            $defaults = Get-M365DSCWorkloadDefault -Workload 'MicrosoftTeams'
            $defaults.RequiredModules | Should -Be @('MicrosoftTeams')
            $defaults.ReadRoles | Should -Be @('Teams Reader')
            $defaults.UpdateRoles | Should -Be @('Teams Administrator')
            $defaults.StubRegion | Should -Be 'MicrosoftTeams'
        }

        It 'Returns the Places module, roles and stub region' {
            $defaults = Get-M365DSCWorkloadDefault -Workload 'MicrosoftPlaces'
            $defaults.RequiredModules | Should -Be @('MicrosoftPlaces')
            $defaults.ReadRoles | Should -Be @('Places Administrator')
            $defaults.UpdateRoles | Should -Be @('Places Administrator')
            $defaults.StubRegion | Should -Be 'MicrosoftPlaces'
        }

        It 'Returns empty defaults for a Graph workload' {
            $defaults = Get-M365DSCWorkloadDefault -Workload 'MicrosoftGraph'
            $defaults.RequiredModules | Should -BeNullOrEmpty
            $defaults.StubRegion | Should -BeNullOrEmpty
        }
    }

    Describe 'Update-M365DSCStubFile' {
        BeforeEach {
            $script:stubFile = Join-Path -Path $TestDrive -ChildPath 'Microsoft365.psm1'
            Set-Content -Path $script:stubFile -Value @(
                '#region Azure'
                'function Get-AzThing'
                '{'
                '}'
                ''
                '#endregion'
                ''
                '#region MicrosoftTeams'
                'function Get-CsAlpha'
                '{'
                '}'
                ''
                'function Set-CsZulu'
                '{'
                '}'
                ''
                '#endregion'
                ''
                '#region PnP.PowerShell'
                '#endregion'
            )
        }

        It 'Inserts each missing stub into the region in alphabetical order' {
            Update-M365DSCStubFile -CmdletNoun 'M365DSCFakeWidget' -StubFilePath $script:stubFile -RegionName 'MicrosoftTeams'

            $lines = @(Get-Content -Path $script:stubFile)
            $functions = @($lines | Where-Object -FilterScript { $_ -like 'function *' })
            $functions | Should -Be @(
                'function Get-AzThing'
                'function Get-CsAlpha'
                'function Get-M365DSCFakeWidget'
                'function New-M365DSCFakeWidget'
                'function Remove-M365DSCFakeWidget'
                'function Set-CsZulu'
            )
            ($lines -join "`n") | Should -Not -Match "`n`n`n"
            ($lines -join "`n") | Should -Not -Match 'HttpPipelinePrepend'
            Get-ParseError -Content ($lines -join "`r`n") | Should -BeNullOrEmpty
        }

        It 'Skips a function that already has a stub and adds the others' {
            Add-Content -Path $script:stubFile -Value @('', '#region Other', 'function Get-M365DSCFakeWidget', '{', '}', '', '#endregion')

            Update-M365DSCStubFile -CmdletNoun 'M365DSCFakeWidget' -StubFilePath $script:stubFile -RegionName 'MicrosoftTeams'

            $lines = @(Get-Content -Path $script:stubFile)
            @($lines | Where-Object -FilterScript { $_ -eq 'function Get-M365DSCFakeWidget' }).Count | Should -Be 1
            @($lines | Where-Object -FilterScript { $_ -eq 'function New-M365DSCFakeWidget' }).Count | Should -Be 1
        }

        It 'Creates a missing region in alphabetical order among the regions' {
            Update-M365DSCStubFile -CmdletNoun 'M365DSCFakeWidget' -StubFilePath $script:stubFile -RegionName 'Microsoft.Graph.Fake'

            $regions = @(Get-Content -Path $script:stubFile | Where-Object -FilterScript { $_ -like '#region *' })
            $regions | Should -Be @('#region Azure', '#region Microsoft.Graph.Fake', '#region MicrosoftTeams', '#region PnP.PowerShell')
        }
    }
}
