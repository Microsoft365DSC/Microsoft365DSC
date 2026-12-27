using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADDeviceRegistrationPolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Only valid value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('Determines whether or not administrators can configure Azure AD Join.')]
    [System.Nullable[System.Boolean]] $AzureADJoinIsAdminConfigurable

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the maximum number of devices that a user can have within your organization before blocking new device registrations. The default value is set to 50. If this property isn''t specified, the current value is kept.')]
    [System.Nullable[System.UInt32]] $UserDeviceQuota

    [DscProperty()]
    [System.ComponentModel.Description('Scope that a device registration policy applies to.')]
    [ValidateSet('All', 'Selected', 'None')]
    [System.String] $AzureADAllowedToJoin

    [DscProperty()]
    [System.ComponentModel.Description('List of users that this policy applies to.')]
    [System.String[]] $AzureADAllowedToJoinUsers

    [DscProperty()]
    [System.ComponentModel.Description('List of groups that this policy applies to.')]
    [System.String[]] $AzureADAllowedToJoinGroups

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the authorization policy for controlling registration of new devices using Microsoft Entra registered.')]
    [MSFT_AzureADRegistrationPolicy] $AzureADRegistration

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the authentication policy for a user to complete registration using Microsoft Entra join or Microsoft Entra registered within your organization. The possible values are: notRequired, required, unknownFutureValue. The default value is notRequired.')]
    [ValidateSet('notRequired', 'required')]
    [System.String] $MultiFactorAuthConfiguration

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether global administrators are local administrators on all Microsoft Entra-joined devices. This setting only applies to future registrations. Default is true.')]
    [System.Nullable[System.Boolean]] $LocalAdminsEnableGlobalAdmins

    [DscProperty()]
    [System.ComponentModel.Description('Scope that a device registration policy applies to for local admins.')]
    [ValidateSet('All', 'Selected', 'None')]
    [System.String] $AzureAdJoinLocalAdminsRegisteringMode

    [DscProperty()]
    [System.ComponentModel.Description('List of groups that this policy applies to.')]
    [System.String[]] $AzureAdJoinLocalAdminsRegisteringGroups

    [DscProperty()]
    [System.ComponentModel.Description('List of users that this policy applies to.')]
    [System.String[]] $AzureAdJoinLocalAdminsRegisteringUsers

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether this policy scope is configurable by the admin. The default value is false. An admin can set it to true to enable Local Admin Password Solution (LAPS) within their organzation.')]
    [System.Nullable[System.Boolean]] $LocalAdminPasswordIsEnabled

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

    [AADDeviceRegistrationPolicy] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADDeviceRegistrationPolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Entra ID Device Registration Policy'

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            #Ensure the proper dependencies are installed in the current environment.
            Confirm-M365DSCDependencies

            #region Telemetry
            $this.AddTelemetry('Get')
            #endregion

            $getValue = Get-MgBetaPolicyDeviceRegistrationPolicy -ErrorAction Stop

            $azureADAllowedToJoinValue = 'None'
            $azureADAllowedToJoinUsersValue = @()
            $azureADAllowedToJoinGroupsValue = @()
            if ($getValue.AzureADJoin.AllowedToJoin.'@odata.type' -eq '#microsoft.graph.allDeviceRegistrationMembership')
            {
                $azureADAllowedToJoinValue = 'All'
            }
            elseif ($getValue.AzureADJoin.AllowedToJoin.'@odata.type' -eq '#microsoft.graph.enumeratedDeviceRegistrationMembership')
            {
                $azureADAllowedToJoinValue = 'Selected'

                $azureADAllowedToJoinUsersValue = $this.GetUserNames($getValue.AzureAdJoin.AllowedToJoin.users, 'AllowedToJoin')
                $azureADAllowedToJoinGroupsValue = $this.GetGroupNames($getValue.AzureAdJoin.AllowedToJoin.groups, 'AllowedToJoin')
            }

            $localAdminsRegisteringUsersValue = @()
            $localAdminsRegisteringGroupsValue = @()
            $localAdminsRegisteringModeValue = 'All'

            if ($getValue.AzureAdJoin.LocalAdmins.RegisteringUsers.'@odata.type' -eq '#microsoft.graph.noDeviceRegistrationMembership')
            {
                $localAdminsRegisteringModeValue = 'None'
            }
            elseif ($getValue.AzureAdJoin.LocalAdmins.RegisteringUsers.'@odata.type' -eq '#microsoft.graph.enumeratedDeviceRegistrationMembership')
            {
                $localAdminsRegisteringModeValue = 'Selected'
                $localAdminsRegisteringUsersValue = $this.GetUserNames($getValue.AzureAdJoin.LocalAdmins.RegisteringUsers.users, 'the local administrators')
                $localAdminsRegisteringGroupsValue = $this.GetGroupNames($getValue.AzureAdJoin.LocalAdmins.RegisteringUsers.groups, 'the local administrators')
            }

            $azureADRegistrationUsersValue = @()
            $azureADRegistrationGroupsValue = @()
            if ($getValue.AzureADRegistration.AllowedToRegister.'@odata.type' -eq '#microsoft.graph.enumeratedDeviceRegistrationMembership')
            {
                $azureADRegistrationUsersValue = $this.GetUserNames($getValue.AzureADRegistration.AllowedToRegister.users, 'AllowedToRegister')
                $azureADRegistrationGroupsValue = $this.GetGroupNames($getValue.AzureADRegistration.AllowedToRegister.groups, 'AllowedToRegister')
            }

            $azureADRegistrationValue = @{
                AllowedToRegister   = @{
                    Groups    = $azureADRegistrationGroupsValue
                    Users     = $azureADRegistrationUsersValue
                    odataType = $getValue.AzureADRegistration.AllowedToRegister.'@odata.type'
                }
                IsAdminConfigurable = [Boolean]$getValue.AzureADRegistration.IsAdminConfigurable
            }

            $localAdminsEnableGlobalAdminsValue = $true
            if (-not $getValue.AzureAdJoin.LocalAdmins.EnableGlobalAdmins)
            {
                $localAdminsEnableGlobalAdminsValue = $false
            }
            Write-Verbose -Message 'Found the Entra ID Device Registration Policy'
            $results = @{
                IsSingleInstance                        = 'Yes'
                AzureADJoinIsAdminConfigurable          = [Boolean]$getValue.AzureAdJoin.IsAdminConfigurable
                AzureADAllowedToJoin                    = $azureADAllowedToJoinValue
                AzureADAllowedToJoinGroups              = $azureADAllowedToJoinGroupsValue
                AzureADAllowedToJoinUsers               = $azureADAllowedToJoinUsersValue
                AzureADRegistration                     = $azureADRegistrationValue
                UserDeviceQuota                         = $getValue.UserDeviceQuota
                MultiFactorAuthConfiguration            = $getValue.MultiFactorAuthConfiguration
                LocalAdminsEnableGlobalAdmins           = $localAdminsEnableGlobalAdminsValue
                LocalAdminPasswordIsEnabled             = [Boolean]$getValue.LocalAdminPassword.IsEnabled
                AzureAdJoinLocalAdminsRegisteringMode   = $localAdminsRegisteringModeValue
                AzureAdJoinLocalAdminsRegisteringGroups = $localAdminsRegisteringGroupsValue
                AzureAdJoinLocalAdminsRegisteringUsers  = $localAdminsRegisteringUsersValue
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

        Write-Verbose -Message 'Setting configuration of the Entra ID Device Registration Policy'

        $null = $this.Connect('MicrosoftGraph')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()
        $boundParameters = $this.GetBoundParameters()
        foreach ($propertyName in @(
                'AzureADAllowedToJoin',
                'AzureADAllowedToJoinGroups',
                'AzureADAllowedToJoinUsers',
                'AzureADJoinIsAdminConfigurable',
                'AzureAdJoinLocalAdminsRegisteringGroups',
                'AzureAdJoinLocalAdminsRegisteringMode',
                'AzureAdJoinLocalAdminsRegisteringUsers',
                'AzureADRegistration',
                'LocalAdminPasswordIsEnabled',
                'LocalAdminsEnableGlobalAdmins',
                'MultiFactorAuthConfiguration',
                'UserDeviceQuota'))
        {
            if (-not $boundParameters.ContainsKey($propertyName))
            {
                $this.$propertyName = $currentInstance[$propertyName]
            }
        }

        $allowedToJoin = $this.GetMembership($this.GetMembershipType($this.AzureADAllowedToJoin), $this.AzureADAllowedToJoinUsers, $this.AzureADAllowedToJoinGroups)

        $azureADRegistrationIsAdminConfigurable = $false
        $azureADRegistrationAllowedToRegisterType = '#microsoft.graph.allDeviceRegistrationMembership'
        if ($null -ne $this.AzureADRegistration)
        {
            if ($null -ne $this.AzureADRegistration.IsAdminConfigurable)
            {
                $azureADRegistrationIsAdminConfigurable = $this.AzureADRegistration.IsAdminConfigurable
            }

            if (-not [System.String]::IsNullOrEmpty($this.AzureADRegistration.AllowedToRegister.odataType))
            {
                $azureADRegistrationAllowedToRegisterType = $this.AzureADRegistration.AllowedToRegister.odataType
            }
        }
        $allowedToRegister = $this.GetMembership($azureADRegistrationAllowedToRegisterType, $this.AzureADRegistration.AllowedToRegister.Users, $this.AzureADRegistration.AllowedToRegister.Groups)
        $registeringUsers = $this.GetMembership($this.GetMembershipType($this.AzureAdJoinLocalAdminsRegisteringMode), $this.AzureAdJoinLocalAdminsRegisteringUsers, $this.AzureAdJoinLocalAdminsRegisteringGroups)

        $multiFactorAuthConfigurationValue = $this.MultiFactorAuthConfiguration
        if ([System.String]::IsNullOrEmpty($multiFactorAuthConfigurationValue))
        {
            $multiFactorAuthConfigurationValue = 'notRequired'
        }

        $updateParameters = @{
            userDeviceQuota              = $this.UserDeviceQuota
            multiFactorAuthConfiguration = $multiFactorAuthConfigurationValue
            azureADJoin                  = @{
                isAdminConfigurable = $this.AzureADJoinIsAdminConfigurable
                allowedToJoin       = $allowedToJoin
                localAdmins         = @{
                    enableGlobalAdmins = $this.LocalAdminsEnableGlobalAdmins
                    registeringUsers   = $registeringUsers
                }
            }
            localAdminPassword           = @{
                isEnabled = $this.LocalAdminPasswordIsEnabled
            }
            azureADRegistration          = @{
                isAdminConfigurable = $azureADRegistrationIsAdminConfigurable
                allowedToRegister   = $allowedToRegister
            }
        }
        $uri = '/beta/policies/deviceRegistrationPolicy'
        Write-Verbose -Message "Updating Device Registration Policy with payload:`r`n$(ConvertTo-Json $updateParameters -Depth 10)"
        Invoke-M365DSCGraphRequest -Method PUT -Uri $uri -Body $updateParameters
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [string] Export()
    {
        $i = $null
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
            $params = @{
                IsSingleInstance = 'Yes'
            }

            $Results = $this.GetForExport($Params)

            $complexProperties = $this.ConvertComplexProperties($Results)

            $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                -ConnectionMode $ConnectionMode `
                -ModulePath $this.GetModulePath() `
                -Results $Results `
                -Credential $this.Credential `
                -RawResults $this.RawExportResults `
                -NoEscape $complexProperties

            [void]$dscContent.Append($currentDSCBlock)
            Save-M365DSCPartialExport -Content $currentDSCBlock `
                -FileName $Global:PartialExportFileName
            $i++
            Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            return $dscContent.ToString()
        }
        catch
        {
            if ("$($_.Exception.Message) $($_.ErrorDetails.Message)" -like '*Insufficient privileges*')
            {
                Write-M365DSCHost -Message "`r`n    $($Global:M365DSCEmojiYellowCircle) Insufficient permissions or license to export Attribute Sets."
                $this.SkipExport($_)
                return ''
            }
            else
            {
                $this.LogError($_, 'Error during Export:')

                throw
            }
        }
    }

    hidden [System.String[]] GetUserNames([System.String[]] $UserIds, [System.String] $Location)
    {
        $names = @()
        foreach ($userId in $UserIds)
        {
            try
            {
                $names += (Get-MgUser -UserId $userId -ErrorAction Stop).UserPrincipalName
            }
            catch
            {
                if (-not (Test-M365DSCNotFoundError -ErrorRecord $_))
                {
                    throw
                }
                $this.LogError($_, "Could not find a user with id $userId specified in $Location. Skipping user!")
            }
        }

        return $names
    }

    hidden [System.String[]] GetGroupNames([System.String[]] $GroupIds, [System.String] $Location)
    {
        $names = @()
        foreach ($groupId in $GroupIds)
        {
            try
            {
                $names += (Get-MgGroup -GroupId $groupId -ErrorAction Stop).DisplayName
            }
            catch
            {
                if (-not (Test-M365DSCNotFoundError -ErrorRecord $_))
                {
                    throw
                }
                $this.LogError($_, "Could not find a group with id $groupId specified in $Location. Skipping group!")
            }
        }

        return $names
    }

    hidden [System.String] GetMembershipType([System.String] $Mode)
    {
        if ($Mode -eq 'All')
        {
            return '#microsoft.graph.allDeviceRegistrationMembership'
        }
        if ($Mode -eq 'Selected')
        {
            return '#microsoft.graph.enumeratedDeviceRegistrationMembership'
        }

        return '#microsoft.graph.noDeviceRegistrationMembership'
    }

    # Returns the membership for the request body. Users and groups only apply to the enumerated type.
    hidden [System.Collections.Hashtable] GetMembership([System.String] $MembershipType, [System.String[]] $Users, [System.String[]] $Groups)
    {
        $membership = @{
            '@odata.type' = $MembershipType
            users         = $null
            groups        = $null
        }
        if ($MembershipType -eq '#microsoft.graph.enumeratedDeviceRegistrationMembership')
        {
            $membership.users = @()
            foreach ($user in $Users)
            {
                $userId = Get-M365DSCUserIdByPrincipalName -UserPrincipalName $user
                if ($null -ne $userId)
                {
                    $membership.users += $userId
                }
            }
            $membership.groups = @()
            foreach ($group in $Groups)
            {
                $groupId = Get-M365DSCGroupIdByDisplayName -GroupDisplayName $group
                if ($null -ne $groupId)
                {
                    $membership.groups += $groupId
                }
            }
        }

        return $membership
    }
}

class MSFT_AzureADRegistrationPolicy
{
    [DscProperty()]
    [System.ComponentModel.Description('Determines if Microsoft Entra registered is allowed.')]
    [MSFT_DeviceRegistrationMembership] $AllowedToRegister

    [DscProperty()]
    [System.ComponentModel.Description('Determines if administrators can modify this policy.')]
    [System.Nullable[System.Boolean]] $IsAdminConfigurable
}

class MSFT_DeviceRegistrationMembership
{
    [DscProperty()]
    [System.ComponentModel.Description('List of groups that this policy applies to.')]
    [System.String[]] $Groups

    [DscProperty()]
    [System.ComponentModel.Description('List of users that this policy applies to.')]
    [System.String[]] $Users

    [DscProperty()]
    [System.ComponentModel.Description('The type of the entity.')]
    [ValidateSet('#microsoft.graph.allDeviceRegistrationMembership', '#microsoft.graph.enumeratedDeviceRegistrationMembership', '#microsoft.graph.noDeviceRegistrationMembership')]
    [System.String] $odataType
}
