using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADCrossTenantAccessPolicyConfigurationPartner : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The tenant identifier for the partner Azure Active Directory (Azure AD) organization.')]
    [System.String] $PartnerTenantId

    [DscProperty()]
    [System.ComponentModel.Description('Defines your partner-specific configuration for inbound app service connect settings that control which applications can connect across tenant boundaries with the partner organization.')]
    [MSFT_AADCrossTenantAccessPolicyAppServiceConnectSetting] $AppServiceConnectInbound

    [DscProperty()]
    [System.ComponentModel.Description('Defines your partner-specific configuration for users from other organizations accessing your resources via Azure AD B2B collaboration.')]
    [MSFT_AADCrossTenantAccessPolicyB2BSetting] $B2BCollaborationInbound

    [DscProperty()]
    [System.ComponentModel.Description('Defines your partner-specific configuration for users in your organization going outbound to access resources in another organization via Azure AD B2B collaboration.')]
    [MSFT_AADCrossTenantAccessPolicyB2BSetting] $B2BCollaborationOutbound

    [DscProperty()]
    [System.ComponentModel.Description('Defines your partner-specific configuration for users from other organizations accessing your resources via Azure AD B2B direct connect.')]
    [MSFT_AADCrossTenantAccessPolicyB2BSetting] $B2BDirectConnectInbound

    [DscProperty()]
    [System.ComponentModel.Description('Defines your partner-specific configuration for users in your organization going outbound to access resources in another organization via Azure AD B2B direct connect.')]
    [MSFT_AADCrossTenantAccessPolicyB2BSetting] $B2BDirectConnectOutbound

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether users can use granular delegated admin privileges (GDAP) to sign-in and access resources in other organizations. Default value is false.')]
    [System.Nullable[System.Boolean]] $BlockServiceProviderOutboundAccess

    [DscProperty()]
    [System.ComponentModel.Description('Determines the partner-specific configuration for accepting trust claims from other tenant invitations.')]
    [MSFT_AADCrossTenantAccessPolicyAutomaticUserConsentSettings] $AutomaticUserConsentSettings

    [DscProperty()]
    [System.ComponentModel.Description('Defines the identity synchronization settings.')]
    [MSFT_AADCrossTenantIdentitySyncPolicyPartnerInbound] $IdentitySynchronization

    [DscProperty()]
    [System.ComponentModel.Description('Determines the partner-specific configuration for trusting other Conditional Access claims from external Azure AD organizations.')]
    [MSFT_AADCrossTenantAccessPolicyInboundTrust] $InboundTrust

    [DscProperty()]
    [System.ComponentModel.Description('Defines your partner-specific configuration for inbound Microsoft 365 collaboration settings that determine which users from the partner organization can collaborate with your organization using Microsoft 365 apps.')]
    [MSFT_AADCrossTenantAccessPolicyM365CollaborationInboundSetting] $M365CollaborationInbound

    [DscProperty()]
    [System.ComponentModel.Description('Defines your partner-specific configuration for outbound Microsoft 365 collaboration settings that determine which users in your organization can collaborate with the partner organization using Microsoft 365 apps.')]
    [MSFT_AADCrossTenantAccessPolicyM365CollaborationOutboundSetting] $M365CollaborationOutbound

    [DscProperty()]
    [System.ComponentModel.Description('Defines the partner-specific Microsoft 365 cross-tenant capabilities for inbound access from the partner organization.')]
    [MSFT_M365CapabilityBase[]] $M365Capabilities

    [DscProperty()]
    [System.ComponentModel.Description('Defines the partner-specific tenant restrictions configuration for users in your organization who access an external organization on your network or devices.')]
    [MSFT_AADCrossTenantAccessPolicyTenantRestrictions] $TenantRestrictions

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the policy should exist or not.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the account to authenticate with.')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Entra ID tenant used for authentication. Format contoso.onmicrosoft.com')]
    [System.String] $TenantId

    [DscProperty()]
    [System.ComponentModel.Description('Secret of the Entra ID application to authenticate with.')]
    [System.Management.Automation.PSCredential] $ApplicationSecret

    [DscProperty()]
    [System.ComponentModel.Description('Thumbprint of the Entra ID application''s authentication certificate to use for authentication.')]
    [System.String] $CertificateThumbprint

    [DscProperty()]
    [System.ComponentModel.Description('Username can be made up to anything but password will be used for CertificatePassword')]
    [System.Management.Automation.PSCredential] $CertificatePassword

    [DscProperty()]
    [System.ComponentModel.Description('Path to certificate used in service principal usually a PFX file.')]
    [System.String] $CertificatePath

    [DscProperty()]
    [System.ComponentModel.Description('Managed ID being used for authentication.')]
    [System.Nullable[System.Boolean]] $ManagedIdentity

    [DscProperty()]
    [System.ComponentModel.Description('Access token used for authentication.')]
    [System.String[]] $AccessTokens

    [System.String] $Filter

    [AADCrossTenantAccessPolicyConfigurationPartner] Get()
    {
        $AutomaticUserConsentSettingsValue = $null
        $B2BDirectConnectInboundValue = $null
        $B2BCollaborationOutboundValue = $null
        $IdentitySynchronizationValue = $null
        $B2BDirectConnectOutboundValue = $null
        $InboundTrustValue = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADCrossTenantAccessPolicyConfigurationPartner]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Entra ID Cross Tenant Access Policy Configuration Partner with PartnerTenantId {$($this.PartnerTenantId)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.TenantId -ne $this.PartnerTenantId)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $getValue = Get-MgBetaPolicyCrossTenantAccessPolicyPartner -CrossTenantAccessPolicyConfigurationPartnerTenantId $this.PartnerTenantId `
                    -ExpandProperty "IdentitySynchronization" `
                    -ErrorAction SilentlyContinue

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Entra ID Cross Tenant Access Policy Configuration Partner with PartnerTenantId {$($this.PartnerTenantId)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            $AppServiceConnectInboundValue = $null
            if ($null -ne $getValue.AppServiceConnectInbound.Applications.AccessType -or `
                $null -ne $getValue.AppServiceConnectInbound.Applications.Targets)
            {
                $AppServiceConnectInboundValue = [ordered]@{
                    Applications = [ordered]@{
                        AccessType = $getValue.AppServiceConnectInbound.Applications.AccessType
                        Targets    = Get-M365DSCArrayFromProperty -PropertyValue ($getValue.AppServiceConnectInbound.Applications.Targets | ForEach-Object {
                                [ordered]@{
                                    Target     = $_.target
                                    TargetType = $_.targetType
                                }
                            }) -ElementType ([System.Object])
                    }
                }
            }
            $M365CollaborationInboundValue = $null
            if ($null -ne $getValue.M365CollaborationInbound.Users.AccessType -or `
                $null -ne $getValue.M365CollaborationInbound.Users.Targets)
            {
                $M365CollaborationInboundValue = [ordered]@{
                    Users = [ordered]@{
                        AccessType = $getValue.M365CollaborationInbound.Users.AccessType
                        Targets    = Get-M365DSCArrayFromProperty -PropertyValue ($getValue.M365CollaborationInbound.Users.Targets | ForEach-Object {
                                [ordered]@{
                                    Target     = $_.target
                                    TargetType = $_.targetType
                                }
                            }) -ElementType ([System.Object])
                    }
                }
            }
            $M365CollaborationOutboundValue = $null
            if ($null -ne $getValue.M365CollaborationOutbound.UsersAndGroups.AccessType -or `
                $null -ne $getValue.M365CollaborationOutbound.UsersAndGroups.Targets)
            {
                $M365CollaborationOutboundValue = [ordered]@{
                    UsersAndGroups = [ordered]@{
                        AccessType = $getValue.M365CollaborationOutbound.UsersAndGroups.AccessType
                        Targets    = Get-M365DSCArrayFromProperty -PropertyValue ($getValue.M365CollaborationOutbound.UsersAndGroups.Targets | ForEach-Object {
                                [ordered]@{
                                    Target     = $_.target
                                    TargetType = $_.targetType
                                }
                            }) -ElementType ([System.Object])
                    }
                }

                # The outbound targets are local principals, so report them the way the configuration declares them.
                $M365CollaborationOutboundValue.UsersAndGroups.Targets = Get-M365DSCArrayFromProperty -PropertyValue (
                    $M365CollaborationOutboundValue.UsersAndGroups.Targets | ForEach-Object {
                        $targetValue = $null
                        if ($_.TargetType -eq 'user' -and $_.Target -ne 'AllUsers')
                        {
                            $targetValue = Get-M365DSCUserPrincipalNameById -UserId $_.Target
                        }
                        elseif ($_.TargetType -eq 'group')
                        {
                            $targetValue = Get-M365DSCGroupDisplayNameById -GroupId $_.Target
                        }
                        if ($null -eq $targetValue)
                        {
                            $targetValue = $_.Target
                        }
                        [ordered]@{
                            Target     = $targetValue
                            TargetType = $_.TargetType
                        }
                    }) -ElementType ([System.Object])
            }

            $B2BCollaborationInboundValue = $null
            if ($null -ne $getValue.B2BCollaborationInbound -and $this.TestB2BIsDefault($getValue.B2BCollaborationInbound) -eq $false)
            {
                $B2BCollaborationInboundValue = $getValue.B2BCollaborationInbound
            }
            if ($null -ne $getValue.B2BCollaborationOutbound -and $this.TestB2BIsDefault($getValue.B2BCollaborationOutbound) -eq $false)
            {
                $B2BCollaborationOutboundValue = $this.ReplaceTargetIdsWithNames((Get-M365DSCCrossTenantSetting -Setting $getValue.B2BCollaborationOutbound))
            }
            if ($null -ne $getValue.B2BDirectConnectInbound -and $this.TestB2BIsDefault($getValue.B2BDirectConnectInbound) -eq $false)
            {
                $B2BDirectConnectInboundValue = $getValue.B2BDirectConnectInbound
            }
            if ($null -ne $getValue.B2BDirectConnectOutbound -and $this.TestB2BIsDefault($getValue.B2BDirectConnectOutbound) -eq $false)
            {
                $B2BDirectConnectOutboundValue = $this.ReplaceTargetIdsWithNames((Get-M365DSCCrossTenantSetting -Setting $getValue.B2BDirectConnectOutbound))
            }
            if ($null -ne $getValue.AutomaticUserConsentSettings)
            {
                $AutomaticUserConsentSettingsValue = $getValue.AutomaticUserConsentSettings
            }
            if ($null -ne $getValue.InboundTrust)
            {
                $InboundTrustValue = $getValue.InboundTrust
            }
            if ($null -ne $getValue.IdentitySynchronization)
            {
                $IdentitySynchronizationValue = [ordered]@{
                    GroupSyncInbound = @{
                        IsSyncAllowed = $getValue.IdentitySynchronization.GroupSyncInbound.IsSyncAllowed
                    }
                    UserSyncInbound = @{
                        IsSyncAllowed = $getValue.IdentitySynchronization.UserSyncInbound.IsSyncAllowed
                    }
                    RoleEnabledGroupSyncInbound = @{
                        IsSyncAllowed = $getValue.IdentitySynchronization.RoleEnabledGroupSyncInbound.IsSyncAllowed
                    }
                }
                if ($null -eq $getValue.IdentitySynchronization.GroupSyncInbound.IsSyncAllowed)
                {
                    $IdentitySynchronizationValue.Remove('GroupSyncInbound') | Out-Null
                }
                if ($null -eq $getValue.IdentitySynchronization.RoleEnabledGroupSyncInbound.IsSyncAllowed)
                {
                    $IdentitySynchronizationValue.Remove('RoleEnabledGroupSyncInbound') | Out-Null
                }
                if ($null -eq $getValue.IdentitySynchronization.UserSyncInbound.IsSyncAllowed)
                {
                    $IdentitySynchronizationValue.Remove('UserSyncInbound') | Out-Null
                }
            }
            $TenantRestrictionsValue = $null
            if ($null -ne $getValue.TenantRestrictions)
            {
                $TenantRestrictionsValue = [ordered]@{
                    Applications   = [ordered]@{
                        AccessType = $getValue.TenantRestrictions.Applications.AccessType
                        Targets    = Get-M365DSCArrayFromProperty -PropertyValue ($getValue.TenantRestrictions.Applications.Targets | ForEach-Object {
                                [ordered]@{
                                    Target     = $_.Target
                                    TargetType = $_.TargetType
                                }
                            }) -ElementType ([System.Object])
                    }
                    UsersAndGroups = [ordered]@{
                        AccessType = $getValue.TenantRestrictions.UsersAndGroups.AccessType
                        Targets    = Get-M365DSCArrayFromProperty -PropertyValue ($getValue.TenantRestrictions.UsersAndGroups.Targets | ForEach-Object {
                                [ordered]@{
                                    Target     = $_.Target
                                    TargetType = $_.TargetType
                                }
                            }) -ElementType ([System.Object])
                    }
                }
                if ($null -ne $getValue.TenantRestrictions.Devices.Mode -or $null -ne $getValue.TenantRestrictions.Devices.Rule)
                {
                    $TenantRestrictionsValue.Add('Devices', [ordered]@{
                            Mode = $getValue.TenantRestrictions.Devices.Mode
                            Rule = $getValue.TenantRestrictions.Devices.Rule
                        })
                }
            }
            $M365CapabilitiesValue = $null
            if ($this.GetBoundParameters().ContainsKey('M365Capabilities') -or $this.ExportedInstance)
            {
                $M365CapabilitiesValue = Get-M365DSCCrossTenantCapability -Uri "/beta/policies/crossTenantAccessPolicy/partners/$($getValue.TenantId)/m365Capabilities"
            }
            Write-Verbose -Message "Found the Entra ID Cross Tenant Access Policy Configuration Partner with PartnerTenantId {$($this.PartnerTenantId)}"
            $results = @{
                PartnerTenantId                    = $getValue.TenantId
                AppServiceConnectInbound           = $AppServiceConnectInboundValue
                B2BCollaborationInbound            = $B2BCollaborationInboundValue
                B2BCollaborationOutbound           = $B2BCollaborationOutboundValue
                B2BDirectConnectInbound            = $B2BDirectConnectInboundValue
                B2BDirectConnectOutbound           = $B2BDirectConnectOutboundValue
                BlockServiceProviderOutboundAccess = $getValue.BlockServiceProviderOutboundAccess
                AutomaticUserConsentSettings       = $AutomaticUserConsentSettingsValue
                IdentitySynchronization            = $IdentitySynchronizationValue
                InboundTrust                       = $InboundTrustValue
                M365CollaborationInbound           = $M365CollaborationInboundValue
                M365CollaborationOutbound          = $M365CollaborationOutboundValue
                M365Capabilities                   = $M365CapabilitiesValue
                TenantRestrictions                 = $TenantRestrictionsValue
                Ensure                             = 'Present'
            }

            return $this.AsResult($results)
        }
        catch
        {
            $this.LogError($_, 'Error retrieving data:')

            throw
        }
    }

    [void] Set()
    {
        $identitySynchronizationValue = $null
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message "Setting configuration of the Entra ID Cross Tenant Access Policy Configuration Partner with PartnerTenantId {$($this.PartnerTenantId)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()
        $OperationParams = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
        $allowMissingTargets = $this.Ensure -ne 'Present'

        if ($null -ne $OperationParams.AppServiceConnectInbound)
        {
            $OperationParams.AppServiceConnectInbound = Get-M365DSCCrossTenantSetting -Setting $OperationParams.AppServiceConnectInbound -Property 'applications'
        }
        if ($null -ne $OperationParams.B2BCollaborationInbound)
        {
            $OperationParams.B2BCollaborationInbound = Get-M365DSCCrossTenantSetting -Setting $OperationParams.B2BCollaborationInbound
            $OperationParams.B2BCollaborationInbound = Resolve-M365DSCCrossTenantTarget -Setting $OperationParams.B2BCollaborationInbound -AllowMissing:$allowMissingTargets
        }
        if ($null -ne $OperationParams.B2BCollaborationOutbound)
        {
            $OperationParams.B2BCollaborationOutbound = Get-M365DSCCrossTenantSetting -Setting $OperationParams.B2BCollaborationOutbound
            $OperationParams.B2BCollaborationOutbound = Resolve-M365DSCCrossTenantTarget -Setting $OperationParams.B2BCollaborationOutbound -AllowMissing:$allowMissingTargets
        }
        if ($null -ne $OperationParams.B2BDirectConnectInbound)
        {
            $OperationParams.B2BDirectConnectInbound = Get-M365DSCCrossTenantSetting -Setting $OperationParams.B2BDirectConnectInbound
            $OperationParams.B2BDirectConnectInbound = Resolve-M365DSCCrossTenantTarget -Setting $OperationParams.B2BDirectConnectInbound -AllowMissing:$allowMissingTargets
        }
        if ($null -ne $OperationParams.B2BDirectConnectOutbound)
        {
            $OperationParams.B2BDirectConnectOutbound = Get-M365DSCCrossTenantSetting -Setting $OperationParams.B2BDirectConnectOutbound
            $OperationParams.B2BDirectConnectOutbound = Resolve-M365DSCCrossTenantTarget -Setting $OperationParams.B2BDirectConnectOutbound -AllowMissing:$allowMissingTargets
        }
        if ($null -ne $OperationParams.AutomaticUserConsentSettings)
        {
            $OperationParams.AutomaticUserConsentSettings = @{
                InboundAllowed  = $OperationParams.AutomaticUserConsentSettings.InboundAllowed
                OutboundAllowed = $OperationParams.AutomaticUserConsentSettings.OutboundAllowed
            }
        }
        if ($null -ne $OperationParams.InboundTrust)
        {
            $OperationParams.InboundTrust = @{
                IsCompliantDeviceAccepted           = $OperationParams.InboundTrust.isCompliantDeviceAccepted
                IsHybridAzureADJoinedDeviceAccepted = $OperationParams.InboundTrust.isHybridAzureADJoinedDeviceAccepted
                IsMfaAccepted                       = $OperationParams.InboundTrust.isMfaAccepted
            }
        }
        if ($null -ne $OperationParams.M365CollaborationInbound)
        {
            $OperationParams.M365CollaborationInbound = Get-M365DSCCrossTenantSetting -Setting $OperationParams.M365CollaborationInbound -Property 'users'
        }
        if ($null -ne $OperationParams.M365CollaborationOutbound)
        {
            $OperationParams.M365CollaborationOutbound = Get-M365DSCCrossTenantSetting -Setting $OperationParams.M365CollaborationOutbound -Property 'usersAndGroups'
            $OperationParams.M365CollaborationOutbound = Resolve-M365DSCCrossTenantTarget -Setting $OperationParams.M365CollaborationOutbound -AllowMissing:$allowMissingTargets
        }
        if ($null -ne $OperationParams.TenantRestrictions)
        {
            $devices = $OperationParams.TenantRestrictions.Devices
            $OperationParams.TenantRestrictions = Get-M365DSCCrossTenantSetting -Setting $OperationParams.TenantRestrictions
            if ($null -ne $devices.Mode -or $null -ne $devices.Rule)
            {
                $OperationParams.TenantRestrictions.Devices = @{
                    Mode = $devices.Mode
                    Rule = $devices.Rule
                }
            }
            $OperationParams.TenantRestrictions = Resolve-M365DSCCrossTenantTarget -Setting $OperationParams.TenantRestrictions -AllowMissing:$allowMissingTargets
        }
        if ($null -ne $OperationParams.IdentitySynchronization)
        {
            $identitySynchronizationValue = @{
                groupSyncInbound = @{
                    isSyncAllowed = $OperationParams.IdentitySynchronization.GroupSyncInbound.IsSyncAllowed
                }
                userSyncInbound  = @{
                    isSyncAllowed = $OperationParams.IdentitySynchronization.UserSyncInbound.IsSyncAllowed
                }
            }
            if ($null -ne $OperationParams.IdentitySynchronization.RoleEnabledGroupSyncInbound.IsSyncAllowed)
            {
                $identitySynchronizationValue.roleEnabledGroupSyncInbound = @{
                    isSyncAllowed = $OperationParams.IdentitySynchronization.RoleEnabledGroupSyncInbound.IsSyncAllowed
                }
            }
            $OperationParams.Remove('IdentitySynchronization') | Out-Null
        }
        $OperationParams.Remove('M365Capabilities') | Out-Null

        $OperationParams = Rename-M365DSCCimInstanceParameter -Properties $OperationParams -KeyMapping @{
            B2BCollaborationInbound  = 'b2bCollaborationInbound'
            B2BCollaborationOutbound = 'b2bCollaborationOutbound'
            B2BDirectConnectInbound  = 'b2bDirectConnectInbound'
            B2BDirectConnectOutbound = 'b2bDirectConnectOutbound'
        }

        $capabilitiesUri = "/beta/policies/crossTenantAccessPolicy/partners/$($this.PartnerTenantId)/m365Capabilities"
        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Entra ID Cross Tenant Access Policy Configuration Partner with PartnerTenantId {$($this.PartnerTenantId)}"
            $OperationParams.Add('tenantId', $this.PartnerTenantId)
            $OperationParams.Remove('PartnerTenantId') | Out-Null
            $newPartner = New-MgBetaPolicyCrossTenantAccessPolicyPartner -BodyParameter $OperationParams
            Start-Sleep -Seconds 2
            if ($newPartner.TenantId -and $null -ne $identitySynchronizationValue)
            {
                $this.SetIdentitySynchronization($newPartner.TenantId, $identitySynchronizationValue, $false)
            }
            if ($this.GetBoundParameters().ContainsKey('M365Capabilities'))
            {
                Set-M365DSCCrossTenantCapability -Uri $capabilitiesUri -Capabilities $this.M365Capabilities
            }
        }
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Entra ID Cross Tenant Access Policy Configuration Partner with PartnerTenantId {$($this.PartnerTenantId)}"
            $OperationParams.Remove('PartnerTenantId') | Out-Null
            if ($OperationParams.Count -gt 0)
            {
                Update-MgBetaPolicyCrossTenantAccessPolicyPartner -CrossTenantAccessPolicyConfigurationPartnerTenantId $this.PartnerTenantId -BodyParameter $OperationParams
            }
            if ($null -ne $identitySynchronizationValue)
            {
                $this.SetIdentitySynchronization($this.PartnerTenantId, $identitySynchronizationValue, $true)
            }
            if ($this.GetBoundParameters().ContainsKey('M365Capabilities'))
            {
                Set-M365DSCCrossTenantCapability -Uri $capabilitiesUri -Capabilities $this.M365Capabilities -CurrentCapabilities $currentInstance.M365Capabilities
            }
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Entra ID Cross Tenant Access Policy Configuration Partner with PartnerTenantId {$($this.PartnerTenantId)}"
            Remove-MgBetaPolicyCrossTenantAccessPolicyPartner -CrossTenantAccessPolicyConfigurationPartnerTenantId $this.PartnerTenantId
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [string] Export()
    {
        if ($this.RequiresPowerShellCore())
        {
            return [string] $this.InvokeInPowerShellCore('Export')
        }

        $ConnectionMode = $this.Connect('MicrosoftGraph')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            [array]$getValue = Get-MgBetaPolicyCrossTenantAccessPolicyPartner `
                -All `
                -Filter $this.Filter `
                -ExpandProperty "IdentitySynchronization" `
                -ErrorAction Stop

            $i = 1
            $dscContent = [System.Text.StringBuilder]::new()
            Write-M365DSCHost -Message "`r`n" -DeferWrite
            foreach ($entry in $getValue)
            {
                Write-M365DSCHost -Message "    |---[$i/$($getValue.Count)] $($entry.TenantId)" -DeferWrite
                $Params = @{
                    PartnerTenantId = $entry.TenantId
                }

                $this.ExportedInstance = $entry
                $Results = $this.GetForExport($Params)

                $complexProperties = $this.ConvertComplexProperties($Results)

                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -NoEscape $complexProperties

                # Fix OrganizationName variable in CIMInstance
                $currentDSCBlock = $currentDSCBlock.Replace('@$OrganizationName''', "@' + `$OrganizationName")

                [void]$dscContent.Append($currentDSCBlock)
                Save-M365DSCPartialExport -Content $currentDSCBlock `
                    -FileName $Global:PartialExportFileName

                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                $i++
            }
            return $dscContent.ToString()
        }
        catch
        {
            $this.LogError($_, 'Error during Export:')

            throw
        }
    }

    hidden [System.Boolean] TestB2BIsDefault([System.Object] $B2BSetting)
    {
        if ($null -eq $B2BSetting.Applications.AccessType -and `
            $null -eq $B2BSetting.Applications.Target -and `
            $null -eq $B2BSetting.UsersAndGroups.AccessType -and `
            $null -eq $B2BSetting.UsersAndGroups.Target)
        {
            return $true
        }

        return $false
    }

    hidden [System.Collections.Hashtable] ReplaceTargetIdsWithNames([System.Collections.Hashtable] $Setting)
    {
        foreach ($currentTarget in $Setting.UsersAndGroups.Targets)
        {
            $targetName = $null
            if ($currentTarget.TargetType -eq 'User' -and $currentTarget.Target -ne 'AllUsers')
            {
                $targetName = Get-M365DSCUserPrincipalNameById -UserId $currentTarget.Target
            }
            elseif ($currentTarget.TargetType -eq 'Group')
            {
                $targetName = Get-M365DSCGroupDisplayNameById -GroupId $currentTarget.Target
            }
            if ($null -ne $targetName)
            {
                $currentTarget.Target = $targetName
            }
        }

        return $Setting
    }

    hidden [void] SetIdentitySynchronization([System.String] $PartnerTenantId, [System.Collections.Hashtable] $Value, [System.Boolean] $UsePatch)
    {
        for ($attempt = 1; $attempt -le 6; $attempt++)
        {
            try
            {
                if ($UsePatch)
                {
                    $null = Invoke-M365DSCGraphRequest -Uri "/beta/policies/crossTenantAccessPolicy/partners/$PartnerTenantId/identitySynchronization" `
                        -Method PATCH `
                        -Body $Value `
                        -ErrorAction Stop
                }
                else
                {
                    Set-MgBetaPolicyCrossTenantAccessPolicyPartnerIdentitySynchronization `
                        -CrossTenantAccessPolicyConfigurationPartnerTenantId $PartnerTenantId `
                        -BodyParameter $Value `
                        -ErrorAction Stop
                }
                return
            }
            catch
            {
                $message = "$($_.ErrorDetails.Message) $($_.Exception.Message)"
                if ($attempt -ge 6)
                {
                    throw
                }

                if (-not $UsePatch -and ($message -like '*Conflict*' -or $message -like '*MultipleObjectsWithSameKeyValue*'))
                {
                    $UsePatch = $true
                    continue
                }

                if ($message -notlike '*Directory_ObjectNotFound*' -and $message -notlike '*Not Found*')
                {
                    throw
                }

                $UsePatch = -not $UsePatch
                Start-Sleep -Seconds 5
            }
        }
    }
}

class MSFT_AADCrossTenantAccessPolicyAppServiceConnectSetting
{
    [DscProperty()]
    [System.ComponentModel.Description('Defines the target applications that are allowed for inbound app service connect across tenant boundaries.')]
    [MSFT_AADCrossTenantAccessPolicyTargetConfiguration] $Applications
}

class MSFT_AADCrossTenantAccessPolicyB2BSetting
{
    [DscProperty()]
    [System.ComponentModel.Description('The list of applications targeted with your cross-tenant access policy.')]
    [MSFT_AADCrossTenantAccessPolicyTargetConfiguration] $Applications

    [DscProperty()]
    [System.ComponentModel.Description('The list of users and groups targeted with your cross-tenant access policy.')]
    [MSFT_AADCrossTenantAccessPolicyTargetConfiguration] $UsersAndGroups
}

class MSFT_AADCrossTenantAccessPolicyAutomaticUserConsentSettings
{
    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether you want to automatically trust Inbound invitations.')]
    [System.Nullable[System.Boolean]] $InboundAllowed

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether you want to automatically trust Outbound invitations.')]
    [System.Nullable[System.Boolean]] $OutboundAllowed
}

class MSFT_AADCrossTenantIdentitySyncPolicyPartnerInbound
{
    [DscProperty()]
    [System.ComponentModel.Description('Defines whether groups can be synchronized from a partner tenant.')]
    [MSFT_AADCrossTenantGroupSyncInbound] $GroupSyncInbound

    [DscProperty()]
    [System.ComponentModel.Description('Defines whether users can be synchronized from the partner tenant.')]
    [MSFT_AADCrossTenantUserSyncInbound] $UserSyncInbound

    [DscProperty()]
    [System.ComponentModel.Description('Defines whether role-assignable groups can be synchronized from the partner tenant.')]
    [MSFT_AADCrossTenantRoleEnabledGroupSyncInbound] $RoleEnabledGroupSyncInbound
}

class MSFT_AADCrossTenantAccessPolicyInboundTrust
{
    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether compliant devices from external Azure AD organizations are trusted.')]
    [System.Nullable[System.Boolean]] $IsCompliantDeviceAccepted

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether hybrid Azure AD joined devices from external Azure AD organizations are trusted.')]
    [System.Nullable[System.Boolean]] $IsHybridAzureADJoinedDeviceAccepted

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether MFA from external Azure AD organizations is trusted.')]
    [System.Nullable[System.Boolean]] $IsMfaAccepted
}

class MSFT_AADCrossTenantAccessPolicyM365CollaborationInboundSetting
{
    [DscProperty()]
    [System.ComponentModel.Description('Defines the target users from other organizations who are allowed inbound Microsoft 365 collaboration with your organization.')]
    [MSFT_AADCrossTenantAccessPolicyTargetConfiguration] $Users
}

class MSFT_AADCrossTenantAccessPolicyM365CollaborationOutboundSetting
{
    [DscProperty()]
    [System.ComponentModel.Description('Defines the target users and groups in your organization who are allowed outbound Microsoft 365 collaboration with external organizations.')]
    [MSFT_AADCrossTenantAccessPolicyTargetConfiguration] $UsersAndGroups
}

class MSFT_M365CapabilityBase
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The name or identifier of the capability. Key.')]
    [ValidateSet('anonymousCalendarSharingFreeBusyDetail', 'anonymousCalendarSharingFreeBusyReviewer', 'anonymousCalendarSharingFreeBusySimple', 'crossTenantCalendarAvailabilityBasic', 'crossTenantCalendarAvailabilityLimitedDetails', 'crossTenantCalendarSharingFreeBusyDetail', 'crossTenantCalendarSharingFreeBusyReviewer', 'crossTenantCalendarSharingFreeBusySimple', 'crossTenantMailTipsAll', 'crossTenantMailTipsLimited', 'crossTenantMigration', 'crossTenantOpenProfileCard', 'crossTenantPlacesDeskBooking', 'crossTenantPlacesRoomBooking')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('The inbound access settings for the capability.')]
    [MSFT_M365CapabilityInboundAccess] $InboundAccess
}

class MSFT_M365CapabilityInboundAccess
{
    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether this capability should be allowed or blocked for inbound access.')]
    [System.Nullable[System.Boolean]] $IsAllowed

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the included and excluded resource scopes for the capability.')]
    [MSFT_M365CapabilityResourceScopes] $ResourceScopes
}

class MSFT_M365CapabilityResourceScopes
{
    [DscProperty()]
    [System.ComponentModel.Description('Resources to include in the scope.')]
    [MSFT_M365CapabilityResourceScope[]] $Included

    [DscProperty()]
    [System.ComponentModel.Description('Resources to exclude from the scope. If a resource appears in both included and excluded, the excluded property takes precedence.')]
    [MSFT_M365CapabilityResourceScope[]] $Excluded
}

class MSFT_M365CapabilityResourceScope
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The ID of the resource to modify. The value is either All, to apply the capability to all resources of the type specified by resourceType (all users or all groups), or the name or GUID of a specific user or group.')]
    [System.String] $ResourceIdentifier

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The type of resource. The possible values are: none, group, user.')]
    [ValidateSet('none', 'group', 'user')]
    [System.String] $ResourceType
}

class MSFT_AADCrossTenantAccessPolicyTenantRestrictions
{
    [DscProperty()]
    [System.ComponentModel.Description('The list of applications targeted with your cross-tenant access policy.')]
    [MSFT_AADCrossTenantAccessPolicyTargetConfiguration] $Applications

    [DscProperty()]
    [System.ComponentModel.Description('Defines the rule for filtering devices and whether devices satisfying the rule should be allowed or blocked. This property isn''t supported on the server side yet.')]
    [MSFT_AADDevicesFilter] $Devices

    [DscProperty()]
    [System.ComponentModel.Description('The list of users and groups targeted with your cross-tenant access policy.')]
    [MSFT_AADCrossTenantAccessPolicyTargetConfiguration] $UsersAndGroups
}

class MSFT_AADCrossTenantAccessPolicyTargetConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Defines whether access is allowed or blocked. The possible values are: allowed, blocked, unknownFutureValue.')]
    [ValidateSet('allowed', 'blocked', 'unknownFutureValue')]
    [System.String] $AccessType

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether to target users, groups, or applications with this rule.')]
    [MSFT_AADCrossTenantAccessPolicyTarget[]] $Targets
}

class MSFT_AADDevicesFilter
{
    [DscProperty()]
    [System.ComponentModel.Description('Determines whether devices that satisfy the rule should be allowed or blocked. The possible values are: allowed, blocked.')]
    [ValidateSet('allowed', 'blocked')]
    [System.String] $Mode

    [DscProperty()]
    [System.ComponentModel.Description('Defines the rule to filter the devices. For example, ''device.deviceAttribute2 -eq ''PrivilegedAccessWorkstation''.')]
    [System.String] $Rule
}

class MSFT_AADCrossTenantGroupSyncInbound
{
    [DscProperty()]
    [System.ComponentModel.Description('Defines whether group objects should be synchronized from the partner tenant. false stops any current group synchronization from the source tenant to the target tenant. This property has no impact on existing groups that were synchronized.')]
    [System.Nullable[System.Boolean]] $IsSyncAllowed
}

class MSFT_AADCrossTenantRoleEnabledGroupSyncInbound
{
    [DscProperty()]
    [System.ComponentModel.Description('Defines whether role-assignable group objects should be synchronized from the partner tenant.')]
    [System.Nullable[System.Boolean]] $IsSyncAllowed
}

class MSFT_AADCrossTenantUserSyncInbound
{
    [DscProperty()]
    [System.ComponentModel.Description('Defines whether user objects should be synchronized from the partner tenant. false causes any current user synchronization from the source tenant to the target tenant to stop. This property has no impact on existing users who have already been synchronized.')]
    [System.Nullable[System.Boolean]] $IsSyncAllowed
}

class MSFT_AADCrossTenantAccessPolicyTarget
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Defines the target for cross-tenant access policy settings and can have one of the following values: The unique identifier of the user, group, or application, AllUsers, AllApplications - Refers to any Microsoft cloud application, Office365 - Includes the applications mentioned as part of the Office 365 suite.')]
    [System.String] $Target

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The type of resource that you want to target. The possible values are: user, group, application, unknownFutureValue.')]
    [ValidateSet('user', 'group', 'application', 'unknownFutureValue')]
    [System.String] $TargetType
}
