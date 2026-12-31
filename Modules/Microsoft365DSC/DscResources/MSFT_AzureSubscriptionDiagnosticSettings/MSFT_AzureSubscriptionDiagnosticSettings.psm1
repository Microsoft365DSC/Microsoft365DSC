using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AzureSubscriptionDiagnosticSettings : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The name of the diagnostic setting.')]
    [System.String] $Name

    [DscProperty(Key)]
    [System.ComponentModel.Description('The ID of the target subscription.')]
    [System.String] $SubscriptionId

    [DscProperty()]
    [System.ComponentModel.Description('List of log categories.')]
    [MSFT_AzureDiagnosticSettingsCategory[]] $Categories

    [DscProperty()]
    [System.ComponentModel.Description('List of enabled log category groups, such as allLogs.')]
    [System.String[]] $CategoryGroups

    [DscProperty()]
    [System.ComponentModel.Description('The resource Id for the event hub authorization rule.')]
    [System.String] $EventHubAuthorizationRuleId

    [DscProperty()]
    [System.ComponentModel.Description('The name of the event hub. If none is specified, the default event hub will be selected.')]
    [System.String] $EventHubName

    [DscProperty()]
    [System.ComponentModel.Description('The resource ID of the storage account to which you would like to send Diagnostic Logs.')]
    [System.String] $StorageAccountId

    [DscProperty()]
    [System.ComponentModel.Description('The full ARM resource ID of the Log Analytics workspace to which you would like to send Diagnostic Logs.')]
    [System.String] $WorkspaceId

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the instance exists, absent ensures it is removed.')]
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

    [AzureSubscriptionDiagnosticSettings] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AzureSubscriptionDiagnosticSettings]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Azure Subscription Diagnostic Settings with Name {$($this.Name)} and SubscriptionId {$($this.SubscriptionId)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.id -ne $this.GetDiagnosticSettingId())
            {
                $null = $this.Connect('Azure')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $response = Invoke-AzRestMethod -Path "$($this.GetDiagnosticSettingId())?api-version=2021-05-01-preview" -Method GET
                Assert-M365DSCAzureResponse -Response $response -Operation "Reading the diagnostic setting {$($this.Name)}" -AllowNotFound
                if ($response.StatusCode -eq 404)
                {
                    Write-Verbose -Message "Could not find the Azure Subscription Diagnostic Settings with Name {$($this.Name)} and SubscriptionId {$($this.SubscriptionId)}"
                    return $this.AsResult($nullResult)
                }

                $instance = ConvertFrom-Json $response.Content
                $this.ResourceCache['CurrentInstance'] = $instance
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Azure Subscription Diagnostic Settings with Name {$($this.Name)} and SubscriptionId {$($this.SubscriptionId)}"

            # The service also returns each category that is not enabled
            $categoriesValue = @()
            $categoryGroupsValue = @()
            foreach ($log in $instance.properties.logs)
            {
                if (-not [System.String]::IsNullOrEmpty($log.category) -and ($log.enabled -or $log.category -in $this.Categories.Category))
                {
                    $categoriesValue += @{
                        Category = $log.category
                        Enabled  = $log.enabled
                    }
                }
                elseif (-not [System.String]::IsNullOrEmpty($log.categoryGroup) -and $log.enabled)
                {
                    $categoryGroupsValue += $log.categoryGroup
                }
            }

            $result = @{
                Name                        = $instance.name
                SubscriptionId              = $this.SubscriptionId
                Categories                  = $categoriesValue
                CategoryGroups              = $categoryGroupsValue
                EventHubAuthorizationRuleId = $instance.properties.eventHubAuthorizationRuleId
                EventHubName                = $instance.properties.eventHubName
                StorageAccountId            = $instance.properties.storageAccountId
                WorkspaceId                 = $instance.properties.workspaceId
                Ensure                      = 'Present'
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
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message "Setting configuration of the Azure Subscription Diagnostic Settings with Name {$($this.Name)} and SubscriptionId {$($this.SubscriptionId)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()
        $boundParameters = $this.GetBoundParameters()
        $path = "$($this.GetDiagnosticSettingId())?api-version=2021-05-01-preview"

        # CREATE/UPDATE
        if ($this.Ensure -eq 'Present')
        {
            if ($currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the Azure Subscription Diagnostic Settings with Name {$($this.Name)} and SubscriptionId {$($this.SubscriptionId)}"
            }
            else
            {
                Write-Verbose -Message "Updating the Azure Subscription Diagnostic Settings with Name {$($this.Name)} and SubscriptionId {$($this.SubscriptionId)}"
            }

            # The request replaces the whole diagnostic setting
            $properties = @{}
            foreach ($propertyName in @('eventHubAuthorizationRuleId', 'eventHubName', 'marketplacePartnerId', 'serviceBusRuleId', 'storageAccountId', 'workspaceId'))
            {
                if ($boundParameters.ContainsKey($propertyName))
                {
                    $properties[$propertyName] = $boundParameters[$propertyName]
                }
                else
                {
                    $properties[$propertyName] = $this.ResourceCache['CurrentInstance'].properties.$propertyName
                }

                if ([System.String]::IsNullOrEmpty($properties[$propertyName]))
                {
                    $properties.Remove($propertyName)
                }
            }

            foreach ($propertyName in @('Categories', 'CategoryGroups'))
            {
                if ($boundParameters.ContainsKey($propertyName))
                {
                    $currentInstance[$propertyName] = $boundParameters[$propertyName]
                }
            }

            # The service accepts either categories or category groups
            if ($this.CategoryGroups.Count -gt 0 -and -not $boundParameters.ContainsKey('Categories'))
            {
                $currentInstance.Categories = @()
            }
            elseif ($this.Categories.Count -gt 0 -and -not $boundParameters.ContainsKey('CategoryGroups'))
            {
                $currentInstance.CategoryGroups = @()
            }
            $properties.logs = @()
            foreach ($category in $currentInstance.Categories)
            {
                $properties.logs += @{
                    category = $category.Category
                    enabled  = $category.Enabled
                }
            }
            foreach ($categoryGroup in $currentInstance.CategoryGroups)
            {
                $properties.logs += @{
                    categoryGroup = $categoryGroup
                    enabled       = $true
                }
            }

            $payload = ConvertTo-Json @{ properties = $properties } -Depth 10 -Compress
            $response = Invoke-AzRestMethod -Path $path -Method PUT -Payload $payload
            Assert-M365DSCAzureResponse -Response $response -Operation "Saving the diagnostic setting {$($this.Name)}"
        }
        # REMOVE
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Azure Subscription Diagnostic Settings with Name {$($this.Name)} and SubscriptionId {$($this.SubscriptionId)}"
            $response = Invoke-AzRestMethod -Path $path -Method DELETE
            Assert-M365DSCAzureResponse -Response $response -Operation "Removing the diagnostic setting {$($this.Name)}"
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'Azure'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-M365DSCAzureSubscriptionObject -Type 'Microsoft.Insights/diagnosticSettings' -ApiVersion '2021-05-01-preview'
    }

    hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)
    {
        return @{
            Name           = $Instance.name
            SubscriptionId = $Instance.id.Split('/')[2]
        }
    }

    hidden [System.String] GetDiagnosticSettingId()
    {
        return "/subscriptions/$($this.SubscriptionId)/providers/Microsoft.Insights/diagnosticSettings/$($this.Name)"
    }
}

class MSFT_AzureDiagnosticSettingsCategory
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the category.')]
    [System.String] $Category

    [DscProperty()]
    [System.ComponentModel.Description('Is the log category enabled or not.')]
    [System.Nullable[System.Boolean]] $enabled
}
