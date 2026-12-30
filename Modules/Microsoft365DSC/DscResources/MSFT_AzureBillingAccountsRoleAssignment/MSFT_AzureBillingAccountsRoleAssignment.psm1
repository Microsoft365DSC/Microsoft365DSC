using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AzureBillingAccountsRoleAssignment : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Name of the principal associated to the role assignment.')]
    [System.String] $PrincipalName

    [DscProperty(Key)]
    [System.ComponentModel.Description('Name of the role assigned to the principal.')]
    [System.String] $RoleDefinition

    [DscProperty()]
    [System.ComponentModel.Description('Principal type. Can be User, Group or ServicePrincipal.')]
    [System.String] $PrincipalType

    [DscProperty()]
    [System.ComponentModel.Description('Name of the billing account.')]
    [System.String] $BillingAccount

    [DscProperty()]
    [System.ComponentModel.Description('The principal tenant id of the user to whom the role was assigned.')]
    [System.String] $PrincipalTenantId

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the instance exists, absent ensures it is removed.')]
    [ValidateSet('Absent', 'Present')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('The Azure subscription to connect to if the access is restricted on subscription level.')]
    [System.String] $SubscriptionId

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

    [System.Management.Automation.PSCredential] $ApplicationSecret

    [AzureBillingAccountsRoleAssignment] Get()
    {
        $RoleDefinitionValue = $null
        $instance = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AzureBillingAccountsRoleAssignment]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Azure Billing Accounts Role Assignment with PrincipalName {$($this.PrincipalName)} and RoleDefinition {$($this.RoleDefinition)}"

        try
        {
            $billingAccountId = $null
            if (-not $this.ExportedInstance)
            {
                $null = $this.Connect('Azure')

                $null = $this.Connect('MicrosoftGraph')

                #Ensure the proper dependencies are installed in the current environment.
                Confirm-M365DSCDependencies

                #region Telemetry
                $this.AddTelemetry('Get')
                #endregion

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $accounts = Get-M365DSCAzureBillingAccount
                $currentAccount = $accounts.value | Where-Object -FilterScript { $_.properties.displayName -eq $this.BillingAccount }

                if ($null -ne $currentAccount)
                {
                    $billingAccountId = $currentAccount.Name
                    $instances = Get-M365DSCAzureBillingAccountsRoleAssignment -BillingAccountId $billingAccountId -ErrorAction Stop
                    $PrincipalIdValue = $this.GetPrincipalId()
                    $instance = $instances.value | Where-Object -FilterScript { $_.properties.principalId -eq $PrincipalIdValue }
                }
                if ($null -eq $instance)
                {
                    Write-Verbose -Message "Could not find the Azure Billing Accounts Role Assignment with PrincipalName {$($this.PrincipalName)} and RoleDefinition {$($this.RoleDefinition)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $instance = $this.ExportedInstance
                $billingAccountId = $this.ResourceCache['ExportedBillingAccountId']
            }

            $roleDefinitionId = $instance.properties.roleDefinitionId.Split('/')
            $roleDefinitionId = $roleDefinitionId[$roleDefinitionId.Length - 1]
            $RoleDefinitionValue = Get-M365DSCAzureBillingAccountsRoleDefinition -BillingAccountId $billingAccountId `
                -RoleDefinitionId $roleDefinitionId

            Write-Verbose -Message "Found the Azure Billing Accounts Role Assignment with PrincipalName {$($this.PrincipalName)} and RoleDefinition {$($this.RoleDefinition)}"
            $results = @{
                BillingAccount    = $this.BillingAccount
                PrincipalName     = $this.PrincipalName
                PrincipalType     = $this.PrincipalType
                PrincipalTenantId = $instance.properties.principalTenantId
                RoleDefinition    = $RoleDefinitionValue.properties.roleName
                Ensure            = 'Present'
                SubscriptionId    = $this.SubscriptionId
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
        $roleDefinitionId = $null
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message "Setting configuration of the Azure Billing Accounts Role Assignment with PrincipalName {$($this.PrincipalName)} and RoleDefinition {$($this.RoleDefinition)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()

        $billingAccounts = Get-M365DSCAzureBillingAccount
        $account = $billingAccounts.value | Where-Object -FilterScript { $_.properties.displayName -eq $this.BillingAccount }
        $PrincipalIdValue = $this.GetPrincipalId()
        if ([System.String]::IsNullOrEmpty($PrincipalIdValue))
        {
            throw "Could not resolve the principal {$($this.PrincipalName)}."
        }
        $RoleDefinitionValues = Get-M365DSCAzureBillingAccountsRoleDefinition -BillingAccountId $account.Name
        $roleDefinitionInstance = $RoleDefinitionValues.value | Where-Object -FilterScript { $_.properties.roleName -eq $currentInstance.RoleDefinition }
        $instanceParams = @{
            principalId       = $PrincipalIdValue
            principalTenantId = $currentInstance.PrincipalTenantId
            roleDefinitionId  = $roleDefinitionInstance.id
        }
        # CREATE
        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Azure Billing Accounts Role Assignment with PrincipalName {$($this.PrincipalName)} and RoleDefinition {$($this.RoleDefinition)}"
            New-M365DSCAzureBillingAccountsRoleAssignment -BillingAccountId $account.Name `
                -Body $instanceParams
        }
        # UPDATE
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Azure Billing Accounts Role Assignment with PrincipalName {$($this.PrincipalName)} and RoleDefinition {$($this.RoleDefinition)}"
            New-M365DSCAzureBillingAccountsRoleAssignment -BillingAccountId $account.Name `
                -Body $instanceParams
        }
        # REMOVE
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            $instances = Get-M365DSCAzureBillingAccountsRoleAssignment -BillingAccountId $account.Name -ErrorAction Stop
            $instance = $instances.value | Where-Object -FilterScript { $_.properties.principalId -eq $PrincipalIdValue }
            $AssignmentId = $instance.Id.Split('/')
            $AssignmentId = $AssignmentId[$AssignmentId.Length - 1]
            Write-Verbose -Message "Removing the Azure Billing Accounts Role Assignment with PrincipalName {$($this.PrincipalName)} and RoleDefinition {$($this.RoleDefinition)}"
            Remove-M365DSCAzureBillingAccountsRoleAssignment -BillingAccountId $account.Name `
                -AssignmentId $AssignmentId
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

        $ConnectionMode = $this.Connect('Azure')

        $ConnectionMode = $this.Connect('MicrosoftGraph')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            #Get all billing account
            [array]$accounts = Get-M365DSCAzureBillingAccount

            $i = 1
            $dscContent = [System.Text.StringBuilder]::new()
            if ($accounts.Count -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }
            foreach ($config in $accounts.value)
            {
                $displayedKey = $config.properties.displayName
                Write-M365DSCHost -Message "    |---[$i/$($accounts.Count)] $displayedKey"

                try
                {
                    $assignments = Get-M365DSCAzureBillingAccountsRoleAssignment -BillingAccountId $config.name
                }
                catch
                {
                    if (Test-M365DSCTransientError -ErrorRecord $_)
                    {
                        throw
                    }
                    $this.AddExportInstanceError($displayedKey, $_.Exception.Message)
                    $this.LogError($_, "Error retrieving role assignments for billing account {$displayedKey}:")
                    Write-M365DSCHost -Message $Global:M365DSCEmojiRedX -CommitWrite
                    $i++
                    continue
                }

                $j = 1
                foreach ($assignment in $assignments.value)
                {
                    $PrincipalNameValue = $null
                    if ($assignment.properties.principalType -in @('User', 'Group', 'ServicePrincipal'))
                    {
                        $PrincipalNameValue = Get-M365DSCPrincipalNameById -PrincipalId $assignment.properties.principalId -Type $assignment.properties.principalType
                    }

                    Write-M365DSCHost -Message "        |---[$j/$($assignments.value.Length)] $($assignment.properties.principalId)" -DeferWrite
                    if ($null -eq $PrincipalNameValue)
                    {
                        $j++
                        Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                        continue
                    }
                    $params = @{
                        BillingAccount    = $config.properties.displayName
                        PrincipalName     = $PrincipalNameValue
                        PrincipalType     = $assignment.properties.principalType
                        PrincipalTenantId = $assignment.properties.principalTenantId
                        RoleDefinition    = 'AnyRole'
                        SubscriptionId    = $this.SubscriptionId
                    }

                    $this.ExportedInstance = $assignment
                    $this.ResourceCache['ExportedBillingAccountId'] = $config.name
                    $Results = $this.GetForExport($Params)

                    $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                        -ConnectionMode $ConnectionMode `
                        -ModulePath $this.GetModulePath() `
                        -Results $Results `
                        -Credential $this.Credential
                    [void]$dscContent.Append($currentDSCBlock)
                    Save-M365DSCPartialExport -Content $currentDSCBlock `
                        -FileName $Global:PartialExportFileName
                    $j++
                    Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                }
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

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            ExcludedProperties = @('SubscriptionId')
        }
    }

    hidden [System.String] GetPrincipalId()
    {
        $principalTypes = @('User', 'Group', 'ServicePrincipal')
        if (-not [System.String]::IsNullOrEmpty($this.PrincipalType))
        {
            $principalTypes = @($this.PrincipalType)
        }

        return (Get-M365DSCPrincipalByName -Name $this.PrincipalName -Type $principalTypes).Id
    }
}
