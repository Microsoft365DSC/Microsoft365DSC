using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADCrossTenantAccessPolicyConfigurationDefault : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Only valid value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('Defines your default configuration for inbound app service connect settings that control which applications can connect across tenant boundaries.')]
    [MSFT_AADCrossTenantAccessPolicyAppServiceConnectSetting] $AppServiceConnectInbound

    [DscProperty()]
    [System.ComponentModel.Description('Determines the default configuration for automatically redeeming invitations for users from other organizations.')]
    [MSFT_AADCrossTenantAccessPolicyAutomaticUserConsentSettings] $AutomaticUserConsentSettings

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
    [System.ComponentModel.Description('Determines the partner-specific configuration for trusting other Conditional Access claims from external Azure AD organizations.')]
    [MSFT_AADCrossTenantAccessPolicyInboundTrust] $InboundTrust

    [DscProperty()]
    [System.ComponentModel.Description('Defines the priority order based on which an identity provider is selected during invitation redemption for a guest user.')]
    [MSFT_AADDefaultInvitationRedemptionIdentityProviderConfiguration] $InvitationRedemptionIdentityProviderConfiguration

    [DscProperty()]
    [System.ComponentModel.Description('Defines your default configuration for inbound Microsoft 365 collaboration settings that determine which users from other organizations can collaborate with your organization using Microsoft 365 apps.')]
    [MSFT_AADCrossTenantAccessPolicyM365CollaborationInboundSetting] $M365CollaborationInbound

    [DscProperty()]
    [System.ComponentModel.Description('Defines your default configuration for outbound Microsoft 365 collaboration settings that determine which users in your organization can collaborate with other organizations using Microsoft 365 apps.')]
    [MSFT_AADCrossTenantAccessPolicyM365CollaborationOutboundSetting] $M365CollaborationOutbound

    [DscProperty()]
    [System.ComponentModel.Description('Defines the default tenant restrictions configuration for users in your organization who access an external organization on your network or devices.')]
    [MSFT_AADCrossTenantAccessPolicyTenantRestrictions] $TenantRestrictions

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the instance should exist or not. This resource cannot be removed and the value must be set to ''Ensure''.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the Admin')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory tenant used for authentication.')]
    [System.String] $TenantId

    [DscProperty()]
    [System.ComponentModel.Description('Secret of the Azure Active Directory tenant used for authentication.')]
    [System.Management.Automation.PSCredential] $ApplicationSecret

    [DscProperty()]
    [System.ComponentModel.Description('Thumbprint of the Azure Active Directory application''s authentication certificate to use for authentication.')]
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

    [AADCrossTenantAccessPolicyConfigurationDefault] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADCrossTenantAccessPolicyConfigurationDefault]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Entra ID Cross Tenant Access Policy Configuration Default'

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            #Ensure the proper dependencies are installed in the current environment.
            Confirm-M365DSCDependencies

            #region Telemetry
            $this.AddTelemetry('Get')
            #endregion

            $nullResult = $this.GetBoundParameters()
            $nullResult.Ensure = 'Absent'

            $getValue = Get-MgBetaPolicyCrossTenantAccessPolicyDefault -ErrorAction SilentlyContinue

            if ($null -eq $getValue)
            {
                Write-Verbose -Message 'Could not find the Entra ID Cross Tenant Access Policy Configuration Default'
                return $this.AsResult($nullResult)
            }

            Write-Verbose -Message 'Found the Entra ID Cross Tenant Access Policy Configuration Default'
            $results = @{
                IsSingleInstance                   = 'Yes'
                BlockServiceProviderOutboundAccess = $getValue.BlockServiceProviderOutboundAccess
                Ensure                             = 'Present'
            }
            foreach ($settingName in @(
                    'AppServiceConnectInbound'
                    'AutomaticUserConsentSettings'
                    'B2BCollaborationInbound'
                    'B2BCollaborationOutbound'
                    'B2BDirectConnectInbound'
                    'B2BDirectConnectOutbound'
                    'InboundTrust'
                    'InvitationRedemptionIdentityProviderConfiguration'
                    'M365CollaborationInbound'
                    'M365CollaborationOutbound'
                    'TenantRestrictions'
                ))
            {
                $results.Add($settingName, $this.GetComplexValue($getValue, $settingName))
            }

            # Replace the Ids of users and groups with their names
            foreach ($settingName in @('B2BCollaborationInbound', 'B2BCollaborationOutbound', 'B2BDirectConnectOutbound', 'M365CollaborationOutbound'))
            {
                foreach ($target in $results.$settingName.UsersAndGroups.Targets)
                {
                    if ($target.TargetType -ne 'user')
                    {
                        $group = [System.Array](Get-MgGroup -GroupId $target.Target -ErrorAction SilentlyContinue)
                        if ($null -ne $group -and $group.Length -eq 1)
                        {
                            $target.Target = $group.DisplayName
                        }
                    }
                    elseif ($target.Target -ne 'AllUsers')
                    {
                        $user = Get-MgUser -UserId $target.Target -ErrorAction SilentlyContinue
                        if ($null -ne $user)
                        {
                            $target.Target = $user.UserPrincipalName
                        }
                    }
                }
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
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message 'Setting configuration of the Entra ID Cross Tenant Access Policy Configuration Default'

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()

        $OperationParams = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
        $OperationParams.Remove('IsSingleInstance') | Out-Null

        foreach ($settingName in @(
                'appServiceConnectInbound'
                'automaticUserConsentSettings'
                'b2bCollaborationInbound'
                'b2bCollaborationOutbound'
                'b2bDirectConnectInbound'
                'b2bDirectConnectOutbound'
                'inboundTrust'
                'invitationRedemptionIdentityProviderConfiguration'
                'm365CollaborationInbound'
                'm365CollaborationOutbound'
                'tenantRestrictions'
            ))
        {
            if ($null -ne $OperationParams.$settingName)
            {
                $settingValue = $null
                switch ($settingName)
                {
                    'appServiceConnectInbound'
                    {
                        $settingValue = $this.GetAppServiceConnectSetting($OperationParams.$settingName)
                    }
                    'automaticUserConsentSettings'
                    {
                        $settingValue = $this.GetAutomaticUserConsentSettings($OperationParams.$settingName)
                    }
                    'inboundTrust'
                    {
                        $settingValue = $this.GetInboundTrust($OperationParams.$settingName)
                    }
                    'invitationRedemptionIdentityProviderConfiguration'
                    {
                        $settingValue = $this.GetDefaultInvitationRedemptionIdentityProviderConfiguration($OperationParams.$settingName)
                    }
                    'm365CollaborationInbound'
                    {
                        $settingValue = $this.GetM365CollaborationInboundSetting($OperationParams.$settingName)
                    }
                    'm365CollaborationOutbound'
                    {
                        $settingValue = $this.UpdateSettingUserIdFromUPN($this.GetM365CollaborationOutboundSetting($OperationParams.$settingName))
                    }
                    'tenantRestrictions'
                    {
                        $settingValue = $this.UpdateSettingUserIdFromUPN($this.GetTenantRestrictions($OperationParams.$settingName))
                    }
                    default
                    {
                        $settingValue = $this.UpdateSettingUserIdFromUPN($this.GetB2BSetting($OperationParams.$settingName))
                    }
                }
                $OperationParams.Remove($settingName)
                $OperationParams.Add($settingName, $settingValue)
            }
        }

        $OperationParams = Rename-M365DSCCimInstanceParameter -Properties $OperationParams

        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message 'Updating the Entra ID Cross Tenant Access Policy Configuration Default'
            Write-Verbose -Message "Updating Cross Tenant Access Policy Configuration Default with:`r`n$(ConvertTo-Json $OperationParams -Depth 10)"
            Update-MgBetaPolicyCrossTenantAccessPolicyDefault -BodyParameter $OperationParams
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message 'Removing the Entra ID Cross Tenant Access Policy Configuration Default'
            throw 'Removing Cross Tenant Access Policy Configuration Default is not supported'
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
            if ($null -ne $Global:M365DSCExportResourceInstancesCount)
            {
                $Global:M365DSCExportResourceInstancesCount++
            }

            $dscContent = [System.Text.StringBuilder]::new()
            $Params = @{
                IsSingleInstance = 'Yes'
            }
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

            return $dscContent.ToString()
        }
        catch
        {
            $this.LogError($_, 'Error during Export:')

            throw
        }
    }

    hidden [System.Collections.Hashtable] GetAutomaticUserConsentSettings([System.Object] $Setting)
    {
        $result = @{
            inboundAllowed  = $Setting.InboundAllowed
            outboundAllowed = $Setting.OutboundAllowed
        }

        return $result
    }

    hidden [System.Collections.Hashtable] GetB2BSetting([System.Object] $Setting)
    {
        #region Applications
        $applications = @{
            accessType = $Setting.applications.accessType
        }

        if ($null -ne $Setting.applications.targets)
        {
            $targets = @()
            foreach ($currentTarget in $Setting.applications.targets)
            {
                $targets += @{
                    target     = $currentTarget.target
                    targetType = $currentTarget.targetType
                }
            }
            $applications.Add('targets', $targets)
        }
        #endregion

        #region UsersAndGroups
        $usersAndGroups = @{
            accessType = $Setting.usersAndGroups.accessType
        }

        if ($null -ne $Setting.usersAndGroups.targets)
        {
            $targets = @()
            foreach ($currentTarget in $Setting.usersAndGroups.targets)
            {
                $user = $null
                $group = $null
                if ($currentTarget.targetType -eq 'User')
                {
                    $user = Get-MgUser -UserId $currentTarget.target -ErrorAction SilentlyContinue
                }
                elseif ($currentTarget.targetType -eq 'Group')
                {
                    $group = Get-MgGroup -GroupId $currentTarget.target -ErrorAction SilentlyContinue
                }

                $targetValue = $currentTarget.target
                if ($null -ne $user)
                {
                    $targetValue = $user.UserPrincipalName
                }
                elseif ($null -ne $group)
                {
                    $targetValue = $group.DisplayName
                }
                $targets += @{
                    target     = $targetValue
                    targetType = $currentTarget.targetType
                }
            }
            $usersAndGroups.Add('targets', $targets)
        }
        #endregion
        $results = @{
            applications   = $applications
            usersAndGroups = $usersAndGroups
        }

        return $results
    }

    hidden [System.Collections.Hashtable] GetAppServiceConnectSetting([System.Object] $Setting)
    {
        $body = $this.GetB2BSetting($Setting)
        $body.Remove('usersAndGroups')

        return $body
    }

    hidden [System.Collections.Hashtable] GetM365CollaborationInboundSetting([System.Object] $Setting)
    {
        # Targets are external principals that do not exist in the local tenant.
        $users = @{
            accessType = $Setting.Users.AccessType
        }

        if ($null -ne $Setting.Users.Targets)
        {
            $targets = @()
            foreach ($currentTarget in $Setting.Users.Targets)
            {
                $targets += @{
                    target     = $currentTarget.Target
                    targetType = $currentTarget.TargetType
                }
            }
            $users.Add('targets', $targets)
        }

        return @{
            users = $users
        }
    }

    hidden [System.Collections.Hashtable] GetM365CollaborationOutboundSetting([System.Object] $Setting)
    {
        $body = $this.GetB2BSetting($Setting)
        $body.Remove('applications')

        return $body
    }

    hidden [System.Collections.Hashtable] GetDefaultInvitationRedemptionIdentityProviderConfiguration([System.Object] $Setting)
    {
        return @{
            fallbackIdentityProvider               = $Setting.FallbackIdentityProvider
            primaryIdentityProviderPrecedenceOrder = $Setting.PrimaryIdentityProviderPrecedenceOrder
        }
    }

    hidden [System.Collections.Hashtable] GetTenantRestrictions([System.Object] $Setting)
    {
        $body = $this.GetB2BSetting($Setting)
        <#
        $body.Add('devices', @{
            mode = $Setting.Devices.Mode
            rule = $Setting.Devices.Rule
        })
        #>

        return $body
    }

    hidden [System.Collections.Hashtable] UpdateSettingUserIdFromUPN([System.Collections.Hashtable] $Setting)
    {
        if ($null -ne $Setting.UsersAndGroups -and $null -ne $Setting.UsersAndGroups.Targets)
        {
            for ($i = 0; $i -lt $Setting.UsersAndGroups.Targets.Length; $i++)
            {
                $user = $Setting.UsersAndGroups.Targets[$i]
                $userValue = $user.Target
                if ($null -ne $userValue)
                {
                    if ($user.TargetType -eq 'user')
                    {
                        Write-Verbose -Message "Detected User type with UPN {$($user.Target)}"
                        $user = Get-MgUser -UserId $user.Target -ErrorAction SilentlyContinue
                        if ($null -ne $user)
                        {
                            $userValue = $user.Id
                        }
                    }
                    elseif ($user.TargetType -eq 'group')
                    {
                        Write-Verbose -Message "Detected Group type with Name {$($user.Target)}"
                        $group = Get-MgGroup -Filter "DisplayName eq '$($user.Target -replace "'", "''")'" -ErrorAction SilentlyContinue
                        if ($null -ne $group)
                        {
                            $userValue = $group.Id
                        }
                    }
                }
                if ($null -ne $userValue)
                {
                    Write-Verbose -Message "Updating principal to Id {$userValue}"
                }
                if ($null -ne $Setting.UsersAndGroups.Targets[$i].Target)
                {
                    $Setting.UsersAndGroups.Targets[$i].Target = $userValue
                }
            }
        }
        return $Setting
    }

    hidden [System.Collections.Hashtable] GetInboundTrust([System.Object] $Setting)
    {
        $result = @{
            isCompliantDeviceAccepted           = $Setting.isCompliantDeviceAccepted
            isHybridAzureADJoinedDeviceAccepted = $Setting.isHybridAzureADJoinedDeviceAccepted
            isMfaAccepted                       = $Setting.isMfaAccepted
        }

        return $result
    }
}

class MSFT_AADCrossTenantAccessPolicyAppServiceConnectSetting
{
    [DscProperty()]
    [System.ComponentModel.Description('Defines the target applications that are allowed for inbound app service connect across tenant boundaries.')]
    [MSFT_AADCrossTenantAccessPolicyTargetConfiguration] $Applications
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

class MSFT_AADCrossTenantAccessPolicyB2BSetting
{
    [DscProperty()]
    [System.ComponentModel.Description('The list of applications targeted with your cross-tenant access policy.')]
    [MSFT_AADCrossTenantAccessPolicyTargetConfiguration] $Applications

    [DscProperty()]
    [System.ComponentModel.Description('The list of users and groups targeted with your cross-tenant access policy.')]
    [MSFT_AADCrossTenantAccessPolicyTargetConfiguration] $UsersAndGroups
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

class MSFT_AADDefaultInvitationRedemptionIdentityProviderConfiguration
{
    [DscProperty()]
    [System.ComponentModel.Description('Collection of identity providers in priority order of preference to be used for guest invitation redemption. The possible values are: azureActiveDirectory, externalFederation, or socialIdentityProviders.')]
    [ValidateSet('azureActiveDirectory', 'externalFederation', 'socialIdentityProviders')]
    [System.String[]] $PrimaryIdentityProviderPrecedenceOrder

    [DscProperty()]
    [System.ComponentModel.Description('The fallback identity provider to be used in case no primary identity provider can be used for guest invitation redemption. The possible values are: defaultConfiguredIdp, emailOneTimePasscode, or microsoftAccount.')]
    [ValidateSet('defaultConfiguredIdp', 'emailOneTimePasscode', 'microsoftAccount')]
    [System.String] $FallbackIdentityProvider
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
