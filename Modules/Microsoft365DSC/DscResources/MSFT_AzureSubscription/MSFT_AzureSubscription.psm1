using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AzureSubscription : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The display name of the subscription.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier of the subscription.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier of the invoice section associated with the subscription.')]
    [System.String] $InvoiceSectionId

    [DscProperty()]
    [System.ComponentModel.Description('Status of the subscription.')]
    [System.String] $Status

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the instance exists, absent ensures it is removed.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the workload''s Admin')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory tenant used for authentication.')]
    [System.String] $TenantId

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

    [System.Management.Automation.PSCredential] $ApplicationSecret

    [AzureSubscription] Get()
    {
        $instance = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AzureSubscription]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Azure Subscription with DisplayName {$($this.DisplayName)}"

        try
        {
            if ($null -eq $this.ResourceCache['exportedInstances'] -or -not $this.ResourceCache['ExportMode'])
            {
                $null = $this.Connect('Azure')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $subscriptions = (Get-M365DSCAzureBillingSubscription -ScopeId $this.InvoiceSectionId).value

                if (-not [System.String]::IsNullOrEmpty($this.Id))
                {
                    $instance = $subscriptions | Where-Object -Property name -EQ $this.Id
                }

                if ($null -eq $instance)
                {
                    $instance = $subscriptions | Where-Object -FilterScript { $_.properties.displayName -eq $this.DisplayName }
                    if ($instance.Count -gt 1)
                    {
                        throw "Multiple subscriptions with display name {$($this.DisplayName)} were found. Specify the Id of the subscription."
                    }
                }

                if ($null -eq $instance)
                {
                    Write-Verbose -Message "Could not find the Azure Subscription with DisplayName {$($this.DisplayName)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $instance = $this.ResourceCache['exportedInstances'] | Where-Object -Property name -EQ $this.Id
            }

            Write-Verbose -Message "Found the Azure Subscription with DisplayName {$($this.DisplayName)}"
            $results = @{
                DisplayName      = $instance.properties.displayName
                Id               = $instance.name
                InvoiceSectionId = $instance.properties.invoiceSectionId
                Status           = $instance.properties.status
                Ensure           = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Azure Subscription with DisplayName {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()

        # CREATE
        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Azure Subscription with DisplayName {$($this.DisplayName)}"
            $uri = "$((Get-MSCloudLoginConnectionProfile -Workload Azure).ManagementUrl)providers/Microsoft.Subscription/aliases/$((New-Guid).ToString())?api-version=2021-10-01"
            $params = @{
                properties = @{
                    billingScope = $this.InvoiceSectionId
                    DisplayName  = $this.DisplayName
                    Workload     = 'Production'
                }
            }
            $payload = ConvertTo-Json $params -Depth 10 -Compress
            Write-Verbose -Message "Creating new subscription {$($this.DisplayName)} with payload:`r`n$payload"
            $response = Invoke-AzRestMethod -Uri $uri -Method PUT -Payload $payload
            Assert-M365DSCAzureResponse -Response $response -Operation "Creating the subscription {$($this.DisplayName)}"
            Write-Verbose -Message "Result: $($response.Content)"
        }
        # UPDATE
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Azure Subscription with DisplayName {$($this.DisplayName)}"
            if ($this.Status -eq 'Active')
            {
                Write-Verbose -Message "Enabling subscription {$($this.DisplayName)}"
                Enable-AzSubscription -Id $currentInstance.Id | Out-Null
            }
            elseif (-not [System.String]::IsNullOrEmpty($this.Status))
            {
                Write-Verbose -Message "Disabling subscription {$($this.DisplayName)}"
                Disable-AzSubscription -Id $currentInstance.Id | Out-Null
            }
        }
        # REMOVE
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Azure Subscription with DisplayName {$($this.DisplayName)}"
            $uri = "$((Get-MSCloudLoginConnectionProfile -Workload Azure).ManagementUrl)subscriptions/$($currentInstance.Id)/providers/Microsoft.Subscription/cancel?api-version=2019-03-01-preview&ImmediateDelete=true"
            $response = Invoke-AzRestMethod -Uri $uri -Method POST
            Assert-M365DSCAzureResponse -Response $response -Operation "Deleting the subscription {$($this.DisplayName)}"
            Write-Verbose -Message "Response:`r`n$($response.Content)"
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

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            $this.ResourceCache['ExportMode'] = $true

            $subscriptions = @()
            # Only billing accounts with a Microsoft Customer Agreement have invoice sections
            $billingAccounts = (Get-M365DSCAzureBillingAccount).value |
                Where-Object -FilterScript { $_.properties.agreementType -eq 'MicrosoftCustomerAgreement' }
            foreach ($billingAccount in $billingAccounts)
            {
                $billingProfiles = (Get-M365DSCAzureBillingProfile -BillingAccountId $billingAccount.name).value
                foreach ($billingProfile in $billingProfiles)
                {
                    $subscriptions += (Get-M365DSCAzureBillingSubscription -ScopeId $billingProfile.id).value
                }
            }
            $this.ResourceCache['exportedInstances'] = $subscriptions

            $i = 1
            $dscContent = [System.Text.StringBuilder]::new()
            if ($subscriptions.Count -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }
            foreach ($config in $subscriptions)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }
                Write-M365DSCHost -Message "    |---[$i/$($subscriptions.Count)] $($config.properties.displayName)" -DeferWrite
                $params = @{
                    DisplayName      = $config.properties.displayName
                    Id               = $config.name
                    InvoiceSectionId = $config.properties.invoiceSectionId
                }

                $Results = $this.GetForExport($params)

                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential
                [void]$dscContent.Append($currentDSCBlock)
                Save-M365DSCPartialExport -Content $currentDSCBlock `
                    -FileName $Global:PartialExportFileName
                $i++
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            return $dscContent.ToString()
        }
        catch
        {
            $this.LogError($_, 'Error during Export:')

            throw
        }
    }
}
