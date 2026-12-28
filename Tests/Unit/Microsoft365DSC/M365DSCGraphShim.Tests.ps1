BeforeAll {
    Import-Module "$PSScriptRoot/../../../Modules/Microsoft365DSC/Modules/M365DSCDllLoader.psm1" -Force -Global
    Initialize-M365DSCDllLoader
    Import-Module "$PSScriptRoot/../../../Modules/Microsoft365DSC/Microsoft365DSC.psd1" -Global
    if (-not (Get-Module -Name M365DSCGraphShim))
    {
        Import-Module "$PSScriptRoot/../../../Modules/Microsoft365DSC/Modules/M365DSCGraphShim.psd1" -Global -DisableNameChecking
    }

    if (-not (Get-Command -Name Invoke-MgxRequest -ErrorAction SilentlyContinue))
    {
        function global:Invoke-MgxRequest
        {
            [CmdletBinding()]
            param ($All, $ApiVersion, $Method, $Uri, $Skip, $Top, $PageSize, [switch] $NoPageSize, $Body, $Headers, [switch] $SkipForbidden, [switch] $SkipNotFound)
        }
    }
}

Describe 'M365DSCGraphShim' {
    Context 'Invoke-M365DSCGraphShimRequestV76 with a collection that caps the page size' {
        BeforeAll {
            $Script:TopLimitMessage = "The query specified in the URI is not valid. The limit of '50' for Top query has been exceeded. The value from the incoming request is '999'."
        }

        It 'Retries with the page size limit when the request throws' {
            Mock -ModuleName M365DSCGraphShim -CommandName Invoke-MgxRequest -MockWith {
                if ($PageSize -ne 50)
                {
                    throw $Script:TopLimitMessage
                }
                return @('first', 'second')
            }

            $result = InModuleScope -ModuleName M365DSCGraphShim {
                Invoke-M365DSCGraphShimRequestV76 -Method GET -Uri '/beta/roleManagement/cloudPC/roleDefinitions' -All -ErrorAction Stop
            }

            $result | Should -HaveCount 2
            Should -Invoke -ModuleName M365DSCGraphShim -CommandName Invoke-MgxRequest -Exactly 1 -ParameterFilter { $PageSize -eq 50 }
        }

        It 'Retries with the page size limit when errors are silenced' {
            Mock -ModuleName M365DSCGraphShim -CommandName Invoke-MgxRequest -MockWith {
                if ($PageSize -ne 50)
                {
                    throw $Script:TopLimitMessage
                }
                return @('first', 'second')
            }

            $result = InModuleScope -ModuleName M365DSCGraphShim {
                Invoke-M365DSCGraphShimRequestV76 -Method GET -Uri '/beta/roleManagement/cloudPC/roleDefinitions' -All -ErrorAction SilentlyContinue
            }

            $result | Should -HaveCount 2
            Should -Invoke -ModuleName M365DSCGraphShim -CommandName Invoke-MgxRequest -Exactly 1 -ParameterFilter { $PageSize -eq 50 }
        }

        It 'Retries without a page size when the collection allows no Top query' {
            Mock -ModuleName M365DSCGraphShim -CommandName Invoke-MgxRequest -MockWith {
                if (-not $NoPageSize)
                {
                    throw "The query specified in the URI is not valid. The limit of '0' for Top query has been exceeded. The value from the incoming request is '999'."
                }
                return @('first', 'second')
            }

            $result = InModuleScope -ModuleName M365DSCGraphShim {
                Invoke-M365DSCGraphShimRequestV76 -Method GET -Uri '/beta/deviceManagement/virtualEndpoint/userSettings' -All -ErrorAction SilentlyContinue
            }

            $result | Should -HaveCount 2
            Should -Invoke -ModuleName M365DSCGraphShim -CommandName Invoke-MgxRequest -Exactly 1 -ParameterFilter { $NoPageSize -and -not $PageSize }
        }

        It 'Does not retry a single page request' {
            Mock -ModuleName M365DSCGraphShim -CommandName Invoke-MgxRequest -MockWith {
                throw $Script:TopLimitMessage
            }

            {
                InModuleScope -ModuleName M365DSCGraphShim {
                    Invoke-M365DSCGraphShimRequestV76 -Method GET -Uri '/beta/roleManagement/cloudPC/roleDefinitions' -Top 999 -ErrorAction Stop
                }
            } | Should -Throw '*Top query has been exceeded*'
            Should -Invoke -ModuleName M365DSCGraphShim -CommandName Invoke-MgxRequest -Exactly 1
        }

        It 'Sends a page size when Top is 0' {
            Mock -ModuleName M365DSCGraphShim -CommandName Invoke-MgxRequest -MockWith {
                return @('first', 'second')
            }

            $result = InModuleScope -ModuleName M365DSCGraphShim {
                Invoke-M365DSCGraphShimRequestV76 -Method GET -Uri '/beta/teams/team/channels/channel/tabs' -All -Top 0 -ErrorAction Stop
            }

            $result | Should -HaveCount 2
            Should -Invoke -ModuleName M365DSCGraphShim -CommandName Invoke-MgxRequest -Exactly 1 -ParameterFilter { -not $NoPageSize -and -not $Top }
        }

        It 'Reports Multi Admin Approval when the exception has no status code' {
            Mock -ModuleName M365DSCGraphShim -CommandName Invoke-MgxRequest -MockWith {
                throw "Response status code does not indicate success: 400. Header 'x-msft-approval-justification' is required to request approval."
            }

            {
                InModuleScope -ModuleName M365DSCGraphShim {
                    Invoke-M365DSCGraphShimRequestV76 -Method DELETE -Uri '/beta/deviceManagement/configurationPolicies/policy' -ErrorAction Stop
                }
            } | Should -Throw '*Multi Admin Approval*'
        }
    }

    Context 'Requests that fail while errors are silenced' {
        BeforeAll {
            Mock -ModuleName M365DSCGraphShim -CommandName Start-Sleep -MockWith {
            }

            Mock -ModuleName M365DSCGraphShim -CommandName Invoke-MgxRequest -MockWith {
                if ($SkipNotFound -and $Script:FailedStatus -eq 404)
                {
                    return
                }
                $exception = [System.Exception]::new($Script:FailedMessage)
                $exception | Add-Member -MemberType NoteProperty -Name StatusCode -Value ([System.Net.HttpStatusCode] $Script:FailedStatus)
                throw $exception
            }

            Mock -ModuleName M365DSCGraphShim -CommandName Invoke-MgGraphRequest -MockWith {
                $exception = [System.Exception]::new('Response status code does not indicate success.')
                $exception | Add-Member -MemberType NoteProperty -Name Response -Value ([pscustomobject]@{ StatusCode = $Script:FailedStatus })
                $errorRecord = [System.Management.Automation.ErrorRecord]::new($exception, 'Test', 'NotSpecified', $null)
                $errorRecord.ErrorDetails = [System.Management.Automation.ErrorDetails]::new($Script:FailedMessage)
                throw $errorRecord
            }
        }

        It '<Command> doesn''t return anything for <Status> "<Message>" with SingleItem <SingleItem>' -ForEach @(
            foreach ($command in @('Invoke-M365DSCGraphShimRequestV76', 'Invoke-M365DSCGraphShimRequest'))
            {
                @{ Command = $command; Status = 404; Message = 'ResourceNotFound: gone'; SingleItem = $false }
                @{ Command = $command; Status = 400; Message = 'ResourceNotFound: An error has occurred'; SingleItem = $false }
                @{ Command = $command; Status = 400; Message = "Request_BadRequest: Invalid object identifier 'Phoenix'."; SingleItem = $true }
            }
        ) {
            $Script:FailedStatus = $Status
            $Script:FailedMessage = $Message

            $result = InModuleScope -ModuleName M365DSCGraphShim -Parameters $_ {
                & $Command -Method GET -Uri '/beta/groups/Phoenix' -SingleItem:$SingleItem -ErrorAction SilentlyContinue
            }

            $result | Should -BeNullOrEmpty
        }

        It '<Command> throws for <Status> "<Message>"' -ForEach @(
            foreach ($command in @('Invoke-M365DSCGraphShimRequestV76', 'Invoke-M365DSCGraphShimRequest'))
            {
                $retries = if ($command -eq 'Invoke-M365DSCGraphShimRequest') { 5 } else { 1 }
                @{ Command = $command; Status = 400; Message = 'BadRequest: Invalid filter clause'; Requests = 1 }
                @{ Command = $command; Status = 401; Message = 'InvalidAuthenticationToken: expired'; Requests = 1 }
                @{ Command = $command; Status = 403; Message = 'Authorization_RequestDenied: Insufficient privileges'; Requests = 1 }
                @{ Command = $command; Status = 429; Message = 'TooManyRequests: throttled'; Requests = $retries }
                @{ Command = $command; Status = 500; Message = 'InternalServerError: failed'; Requests = 1 }
                @{ Command = $command; Status = 503; Message = 'ServiceUnavailable: busy'; Requests = $retries }
            }
        ) {
            $Script:FailedStatus = $Status
            $Script:FailedMessage = $Message

            $errorText = ''
            try
            {
                InModuleScope -ModuleName M365DSCGraphShim -Parameters $_ {
                    & $Command -Method GET -Uri '/beta/groups' -ErrorAction SilentlyContinue
                }
            }
            catch
            {
                $errorText = "$($_.Exception.Message) $($_.ErrorDetails.Message)"
            }

            $errorText | Should -BeLike "*$Message*"
            $requestCommand = if ($Command -eq 'Invoke-M365DSCGraphShimRequest') { 'Invoke-MgGraphRequest' } else { 'Invoke-MgxRequest' }
            Should -Invoke -ModuleName M365DSCGraphShim -CommandName $requestCommand -Exactly $Requests
        }

        It 'Hides a malformed id only for a read by id' {
            $Script:FailedStatus = 400
            $Script:FailedMessage = 'BadRequest: An error has occurred'

            M365DSCGraphShim\Get-MgBetaDeviceManagementDeviceConfiguration -DeviceConfigurationId 'Phoenix' -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
            { M365DSCGraphShim\Get-MgBetaDeviceManagementDeviceConfiguration -Filter "unknown eq 'Phoenix'" -ErrorAction SilentlyContinue } | Should -Throw
        }

        It 'Hides only a missing object in Invoke-M365DSCGraphRequest' {
            Mock -ModuleName M365DSCGraphUtil -CommandName Get-M365DSCMgxRequestCommand -MockWith {
            }
            Mock -ModuleName M365DSCGraphUtil -CommandName Invoke-MgGraphRequest -MockWith {
                $exception = [System.Exception]::new($Script:FailedMessage)
                $exception | Add-Member -MemberType NoteProperty -Name Response -Value ([pscustomobject]@{ StatusCode = $Script:FailedStatus })
                throw $exception
            }

            $Script:FailedMessage = 'The request failed.'
            $Script:FailedStatus = 404
            Invoke-M365DSCGraphRequest -Uri '/beta/groups/1' -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
            $Script:FailedStatus = 400
            Invoke-M365DSCGraphRequest -Uri '/beta/groups/1' -SingleItem -ErrorAction SilentlyContinue | Should -BeNullOrEmpty
            { Invoke-M365DSCGraphRequest -Uri '/beta/groups/1' -ErrorAction SilentlyContinue } | Should -Throw $Script:FailedMessage
            $Script:FailedStatus = 403
            { Invoke-M365DSCGraphRequest -Uri '/beta/groups/1' -SingleItem -ErrorAction SilentlyContinue } | Should -Throw $Script:FailedMessage
        }
    }

    Context 'Write and delete wrappers' {
        BeforeAll {
            $Script:RequestCommand = InModuleScope -ModuleName M365DSCGraphShim {
                if ($Script:IsPowerShell76OrGreater)
                {
                    return 'Invoke-M365DSCGraphShimRequestV76'
                }
                return 'Invoke-M365DSCGraphShimRequest'
            }
        }

        BeforeEach {
            Mock -ModuleName M365DSCGraphShim -CommandName $Script:RequestCommand -MockWith {
            }
        }

        It 'Sends the id of the removed reference in the path of a $ref DELETE' {
            M365DSCGraphShim\Remove-MgBetaEntitlementManagementAccessPackageIncompatibleAccessPackageByRef -AccessPackageId 'package1' -Id 'package2' -IfMatch 'W/"1"' -ErrorAction Stop

            $expectedUri = '/beta/identityGovernance/entitlementManagement/accessPackages/package1/incompatibleAccessPackages/package2/$ref'
            Should -Invoke -ModuleName M365DSCGraphShim -CommandName $Script:RequestCommand -Exactly 1 -ParameterFilter {
                $Method -eq 'DELETE' -and $Uri -eq $expectedUri -and $Headers['If-Match'] -eq 'W/"1"'
            }
        }

        It 'Rejects an empty identity value before sending a DELETE' {
            {
                M365DSCGraphShim\Remove-MgBetaDeviceManagementConfigurationPolicy -DeviceManagementConfigurationPolicyId '' -ErrorAction Stop
            } | Should -Throw "*parameter 'DeviceManagementConfigurationPolicyId' because it is an empty string*"
            Should -Invoke -ModuleName M365DSCGraphShim -CommandName $Script:RequestCommand -Exactly 0
        }

        It 'Rejects every empty identity value before sending a PATCH' {
            {
                M365DSCGraphShim\Update-MgApplicationFederatedIdentityCredential -ApplicationId 'app' -FederatedIdentityCredentialId '' -BodyParameter @{ Name = 'Phoenix' } -ErrorAction Stop
            } | Should -Throw "*parameter 'FederatedIdentityCredentialId' because it is an empty string*"
            Should -Invoke -ModuleName M365DSCGraphShim -CommandName $Script:RequestCommand -Exactly 0
        }

        It 'Throws for an empty identity of a DELETE without ErrorAction' {
            {
                M365DSCGraphShim\Remove-MgBetaDeviceManagementConfigurationPolicy -DeviceManagementConfigurationPolicyId ''
            } | Should -Throw "*parameter 'DeviceManagementConfigurationPolicyId' because it is an empty string*"
            Should -Invoke -ModuleName M365DSCGraphShim -CommandName $Script:RequestCommand -Exactly 0
        }

        It 'Throws for an empty identity of a PATCH without ErrorAction' {
            {
                M365DSCGraphShim\Update-MgApplicationFederatedIdentityCredential -ApplicationId 'app' -FederatedIdentityCredentialId '' -BodyParameter @{ Name = 'Phoenix' }
            } | Should -Throw "*parameter 'FederatedIdentityCredentialId' because it is an empty string*"
            Should -Invoke -ModuleName M365DSCGraphShim -CommandName $Script:RequestCommand -Exactly 0
        }

        It 'Does not throw for an empty identity of a DELETE when errors are silenced' {
            {
                M365DSCGraphShim\Remove-MgBetaDeviceManagementConfigurationPolicy -DeviceManagementConfigurationPolicyId '' -ErrorAction SilentlyContinue
            } | Should -Not -Throw
            Should -Invoke -ModuleName M365DSCGraphShim -CommandName $Script:RequestCommand -Exactly 0
        }

        It 'Encodes # in the identity of a DELETE' {
            M365DSCGraphShim\Remove-MgBetaDeviceManagementConfigurationPolicy -DeviceManagementConfigurationPolicyId 'policy#1' -ErrorAction Stop

            Should -Invoke -ModuleName M365DSCGraphShim -CommandName $Script:RequestCommand -Exactly 1 -ParameterFilter {
                $Uri -eq '/beta/deviceManagement/configurationPolicies/policy%231'
            }
        }

        It 'Encodes # in the identity of a PATCH' {
            M365DSCGraphShim\Update-MgApplicationFederatedIdentityCredential -ApplicationId 'app#1' -FederatedIdentityCredentialId 'credential' -BodyParameter @{ Name = 'Phoenix' } -ErrorAction Stop

            Should -Invoke -ModuleName M365DSCGraphShim -CommandName $Script:RequestCommand -Exactly 1 -ParameterFilter {
                $Method -eq 'PATCH' -and $Uri -eq '/v1.0/applications/app%231/federatedIdentityCredentials/credential'
            }
        }
    }

    Context 'Shared request helpers' {
        It 'Encodes # in the path only and leaves the query unchanged' {
            $result = InModuleScope -ModuleName M365DSCGraphShim {
                ConvertTo-M365DSCGraphShimSafeUri -Uri '/beta/groups/a#b?$filter=displayName eq ''c#d'''
            }

            $result | Should -Be '/beta/groups/a%23b?$filter=displayName eq ''c#d'''
        }

        It 'Does not change the Headers dictionary of the caller' {
            $headers = @{ 'x-custom' = 'value' }
            $result = InModuleScope -ModuleName M365DSCGraphShim -Parameters @{ CallerHeaders = $headers } {
                param($CallerHeaders)

                $copy = Get-M365DSCGraphShimRequestHeaders -BoundParameters @{ Headers = $CallerHeaders }
                $copy['ConsistencyLevel'] = 'eventual'
                return $copy
            }

            $result['x-custom'] | Should -Be 'value'
            $headers.ContainsKey('ConsistencyLevel') | Should -BeFalse
        }
    }

    Context 'Get cmdlets with the NoPageSize switch' {
        BeforeAll {
            $Script:AllPagesCommand = InModuleScope -ModuleName M365DSCGraphShim {
                if ($Script:IsPowerShell76OrGreater)
                {
                    return 'Get-M365DSCGraphShimAllPagesV76'
                }
                return 'Get-M365DSCGraphShimAllPages'
            }
        }

        BeforeEach {
            Mock -ModuleName M365DSCGraphShim -CommandName $Script:AllPagesCommand -MockWith {
                return @('tab')
            }
        }

        It 'Reads the collection without a page size' {
            $result = M365DSCGraphShim\Get-MgBetaTeamChannelTab -TeamId 'team' -ChannelId 'channel' -All -NoPageSize -ErrorAction Stop
            M365DSCGraphShim\Get-MgBetaTeamChannelTab -TeamId 'team' -ChannelId 'channel' -All -PageSize 50 -NoPageSize -ErrorAction Stop | Out-Null

            $result | Should -Be 'tab'
            Should -Invoke -ModuleName M365DSCGraphShim -CommandName $Script:AllPagesCommand -Exactly 2 -ParameterFilter { $NoPageSize -and -not $PageSize }
        }

        It 'Treats Top 0 like an absent Top' {
            M365DSCGraphShim\Get-MgBetaTeamChannelTab -TeamId 'team' -ChannelId 'channel' -Filter "displayName eq 'Wiki'" -Top 0 -ErrorAction Stop | Out-Null

            Should -Invoke -ModuleName M365DSCGraphShim -CommandName $Script:AllPagesCommand -Exactly 1 -ParameterFilter { -not $NoPageSize -and -not $PageSize }
        }
    }

    Context 'ConvertTo-M365DSCGraphShimBody with a body' {
        It 'Leaves out scope tags that are null and keeps every other value' {
            $body = InModuleScope -ModuleName M365DSCGraphShim {
                ConvertTo-M365DSCGraphShimBody -BodyParameter @{ Name = 'Phoenix'; Description = $null; RoleScopeTagIds = $null }
                ConvertTo-M365DSCGraphShimBody -BodyParameter @{ RoleScopeTagIds = @() }
            }

            $body[0].ContainsKey('roleScopeTagIds') | Should -BeFalse
            $body[0].ContainsKey('description') | Should -BeTrue
            $body[0].name | Should -Be 'Phoenix'
            ConvertTo-Json $body[1] -Compress | Should -Be '{"roleScopeTagIds":[]}'
        }
    }

    Context 'ConvertTo-M365DSCGraphShimBody with switch parameters' {
        It 'Sends a switch parameter as a boolean' {
            $body = InModuleScope -ModuleName M365DSCGraphShim {
                ConvertTo-M365DSCGraphShimBody -NamedParams @{
                    Id       = 'Phoenix'
                    IsActive = [System.Management.Automation.SwitchParameter]::new($false)
                    OdataId  = 'https://graph.microsoft.com/v1.0/directoryObjects/user1'
                }
            }

            $body.isActive | Should -BeOfType [System.Boolean]
            $body.isActive | Should -BeFalse
            ConvertTo-Json $body -Compress | Should -Match '"isActive":false'
            $body['@odata.id'] | Should -Be 'https://graph.microsoft.com/v1.0/directoryObjects/user1'
            $body.ContainsKey('odataId') | Should -BeFalse
        }
    }
}
