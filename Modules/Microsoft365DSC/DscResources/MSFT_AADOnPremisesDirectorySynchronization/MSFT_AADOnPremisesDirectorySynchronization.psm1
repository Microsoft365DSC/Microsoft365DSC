using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADOnPremisesDirectorySynchronization : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Only valid value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('Consists of directory synchronization features that can be enabled or disabled.')]
    [MSFT_MicrosoftGraphOnPremisesDirectorySynchronizationFeature] $Features

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the account to authenticate with.')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Name of the Entra ID tenant used for authentication. Format contoso.onmicrosoft.com')]
    [System.String] $TenantId

    [DscProperty()]
    [System.ComponentModel.Description('Access token used for authentication.')]
    [System.String[]] $AccessTokens

    [AADOnPremisesDirectorySynchronization] Get()
    {
        Write-Verbose -Message 'Getting configuration of the Entra ID On-Premises Directory Synchronization'

        try
        {
            if (-not $this.ExportedInstance)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $getValue = Get-MgBetaDirectoryOnPremiseSynchronization -ErrorAction Stop

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message 'Could not find the Entra ID On-Premises Directory Synchronization'

                    return $this.AsResult(@{ IsSingleInstance = 'Yes' })
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            Write-Verbose -Message 'Found the Entra ID On-Premises Directory Synchronization'

            $result = @{
                IsSingleInstance = 'Yes'
                Features         = $this.GetComplexValue($getValue, 'Features')
            }

            return $this.AsResult($result)
        }
        catch
        {
            $this.LogError($_, 'Error retrieving data:')

            throw
        }
    }

    [void] Set()
    {
        Write-Verbose -Message 'Setting configuration of the Entra ID On-Premises Directory Synchronization'

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $currentInstance = Get-MgBetaDirectoryOnPremiseSynchronization -ErrorAction Stop

            if ($null -eq $currentInstance)
            {
                throw 'The tenant has no Entra ID On-Premises Directory Synchronization to update.'
            }

            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

            $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters
            $boundParameters.Remove('IsSingleInstance') | Out-Null

            Write-Verbose -Message 'Updating the Entra ID On-Premises Directory Synchronization'

            Update-MgBetaDirectoryOnPremiseSynchronization -OnPremisesDirectorySynchronizationId $currentInstance.Id -BodyParameter $boundParameters | Out-Null
        }
        catch
        {
            $this.LogError($_, 'Error updating data:')

            throw
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'MicrosoftGraph'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-MgBetaDirectoryOnPremiseSynchronization -ErrorAction Stop
    }
}

class MSFT_MicrosoftGraphOnPremisesDirectorySynchronizationFeature
{
    [DscProperty()]
    [System.ComponentModel.Description('When true, allows clients to update the onPremisesObjectIdentifier property for on-premises Active Directory synced objects.')]
    [System.Nullable[System.Boolean]] $AllowOnPremUpdateOfOnPremisesObjectIdentifierEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Used to block cloud object takeover via source anchor hard match if enabled.')]
    [System.Nullable[System.Boolean]] $BlockCloudObjectTakeoverThroughHardMatchEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Use to block soft match for all objects if enabled for the tenant. Customers are encouraged to enable this feature and keep it enabled until soft matching is required again for their tenancy. This flag should be enabled again after any soft matching has been completed and is no longer needed.')]
    [System.Nullable[System.Boolean]] $BlockSoftMatchEnabled

    [DscProperty()]
    [System.ComponentModel.Description('When true, persists the values of Mobile and OtherMobile in on-premises AD during sync cycles instead of values of MobilePhone or AlternateMobilePhones in Microsoft Entra ID.')]
    [System.Nullable[System.Boolean]] $BypassDirSyncOverridesEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Used to indicate that cloud password policy applies to users whose passwords are synchronized from on-premises.')]
    [System.Nullable[System.Boolean]] $CloudPasswordPolicyForPasswordSyncedUsersEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Used to enable object-level group writeback feature for additional group types.')]
    [System.Nullable[System.Boolean]] $GroupWriteBackEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Used to indicate on-premise password synchronization is enabled.')]
    [System.Nullable[System.Boolean]] $PasswordSyncEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Used to indicate that we should quarantine objects with conflicting proxy address.')]
    [System.Nullable[System.Boolean]] $QuarantineUponProxyAddressesConflictEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Used to indicate that we should quarantine objects conflicting with duplicate userPrincipalName.')]
    [System.Nullable[System.Boolean]] $QuarantineUponUpnConflictEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Used to indicate that we should soft match objects based on userPrincipalName.')]
    [System.Nullable[System.Boolean]] $SoftMatchOnUpnEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Used to indicate that we should synchronize userPrincipalName objects for managed users with licenses.')]
    [System.Nullable[System.Boolean]] $SynchronizeUpnForManagedUsersEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Used to indicate that Microsoft 365 Group write-back is enabled.')]
    [System.Nullable[System.Boolean]] $UnifiedGroupWritebackEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Used to indicate that feature to force password change for a user on logon is enabled while synchronizing on-premise credentials.')]
    [System.Nullable[System.Boolean]] $UserForcePasswordChangeOnLogonEnabled
}
