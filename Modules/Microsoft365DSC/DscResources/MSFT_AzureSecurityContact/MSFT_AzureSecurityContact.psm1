using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AzureSecurityContact : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The ID of the target subscription.')]
    [System.String] $SubscriptionId

    [DscProperty()]
    [System.ComponentModel.Description('List of email addresses which will get notifications from Microsoft Defender for Cloud by the configurations defined in this security contact.')]
    [System.String[]] $Emails

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the security contact is enabled.')]
    [System.Nullable[System.Boolean]] $IsEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Defines whether to send email notifications from Microsoft Defender for Cloud to persons with specific RBAC roles on the subscription.')]
    [MSFT_AzureSecurityContactNotificationsByRole] $NotificationsByRole

    [DscProperty()]
    [System.ComponentModel.Description('A collection of sources types which evaluate the email notification.')]
    [MSFT_AzureSecurityContactNotificationsSource[]] $NotificationsSources

    [DscProperty()]
    [System.ComponentModel.Description('The security contact''s phone number')]
    [System.String] $Phone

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

    [AzureSecurityContact] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AzureSecurityContact]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Azure Security Contact with SubscriptionId {$($this.SubscriptionId)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.id -ne $this.GetSecurityContactId())
            {
                $null = $this.Connect('Azure')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $response = Invoke-AzRestMethod -Path "$($this.GetSecurityContactId())?api-version=2023-12-01-preview" -Method GET
                Assert-M365DSCAzureResponse -Response $response -Operation "Reading the security contact of the subscription {$($this.SubscriptionId)}" -AllowNotFound
                if ($response.StatusCode -eq 404)
                {
                    Write-Verbose -Message "Could not find the Azure Security Contact with SubscriptionId {$($this.SubscriptionId)}"
                    return $this.AsResult($nullResult)
                }

                $instance = ConvertFrom-Json $response.Content
                $this.ResourceCache['CurrentInstance'] = $instance
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Azure Security Contact with SubscriptionId {$($this.SubscriptionId)}"

            $result = @{
                SubscriptionId       = $this.SubscriptionId
                Emails               = "$($instance.properties.emails)".Split(';', [System.StringSplitOptions]::RemoveEmptyEntries)
                IsEnabled            = $instance.properties.isEnabled
                NotificationsByRole  = $this.GetComplexValue($instance.properties, 'NotificationsByRole')
                NotificationsSources = $this.GetComplexValue($instance.properties, 'NotificationsSources')
                Phone                = $instance.properties.phone
                Ensure               = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Azure Security Contact with SubscriptionId {$($this.SubscriptionId)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()
        $boundParameters = $this.GetBoundParameters()
        $path = "$($this.GetSecurityContactId())?api-version=2023-12-01-preview"

        # CREATE/UPDATE
        if ($this.Ensure -eq 'Present')
        {
            if ($currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the Azure Security Contact with SubscriptionId {$($this.SubscriptionId)}"
            }
            else
            {
                Write-Verbose -Message "Updating the Azure Security Contact with SubscriptionId {$($this.SubscriptionId)}"
            }

            # The request replaces the whole security contact
            $properties = @{}
            foreach ($propertyName in @('emails', 'isEnabled', 'notificationsByRole', 'notificationsSources', 'phone'))
            {
                if ($null -ne $this.ResourceCache['CurrentInstance'].properties.$propertyName)
                {
                    $properties[$propertyName] = $this.ResourceCache['CurrentInstance'].properties.$propertyName
                }
            }
            foreach ($propertyName in @('isEnabled', 'phone'))
            {
                if ($boundParameters.ContainsKey($propertyName))
                {
                    $properties[$propertyName] = $boundParameters[$propertyName]
                }
            }
            if ($boundParameters.ContainsKey('NotificationsSources'))
            {
                $properties.notificationsSources = Rename-M365DSCCimInstanceParameter -Properties $this.NotificationsSources
            }
            if ($boundParameters.ContainsKey('NotificationsByRole'))
            {
                $properties.notificationsByRole = @{}
                foreach ($propertyName in @('roles', 'state'))
                {
                    if ($null -ne $this.NotificationsByRole.$propertyName)
                    {
                        $properties.notificationsByRole[$propertyName] = $this.NotificationsByRole.$propertyName
                    }
                    elseif ($null -ne $currentInstance.NotificationsByRole.$propertyName)
                    {
                        $properties.notificationsByRole[$propertyName] = $currentInstance.NotificationsByRole.$propertyName
                    }
                }
            }
            if ($boundParameters.ContainsKey('Emails'))
            {
                $properties.emails = $this.Emails -join ';'
            }

            $payload = ConvertTo-Json @{ properties = $properties } -Depth 10 -Compress
            $response = Invoke-AzRestMethod -Path $path -Method PUT -Payload $payload
            Assert-M365DSCAzureResponse -Response $response -Operation "Saving the security contact of the subscription {$($this.SubscriptionId)}"
        }
        # REMOVE
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Azure Security Contact with SubscriptionId {$($this.SubscriptionId)}"
            $response = Invoke-AzRestMethod -Path $path -Method DELETE
            Assert-M365DSCAzureResponse -Response $response -Operation "Removing the security contact of the subscription {$($this.SubscriptionId)}"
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
        return Get-M365DSCAzureSubscriptionObject -Type 'Microsoft.Security/securityContacts' -ApiVersion '2023-12-01-preview'
    }

    hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)
    {
        return @{
            SubscriptionId = $Instance.id.Split('/')[2]
        }
    }

    hidden [System.String] GetSecurityContactId()
    {
        return "/subscriptions/$($this.SubscriptionId)/providers/Microsoft.Security/securityContacts/default"
    }
}

class MSFT_AzureSecurityContactNotificationsByRole
{
    [DscProperty()]
    [System.ComponentModel.Description('Defines which RBAC roles will get email notifications from Microsoft Defender for Cloud.')]
    [ValidateSet('AccountAdmin', 'ServiceAdmin', 'Owner', 'Contributor')]
    [System.String[]] $Roles

    [DscProperty()]
    [System.ComponentModel.Description('Defines whether to send email notifications from Microsoft Defender for Cloud to persons with specific RBAC roles on the subscription.')]
    [ValidateSet('On', 'Off')]
    [System.String] $State
}

class MSFT_AzureSecurityContactNotificationsSource
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The source type that will trigger the notification')]
    [ValidateSet('Alert', 'AttackPath')]
    [System.String] $SourceType

    [DscProperty()]
    [System.ComponentModel.Description('Defines the minimal attack path risk level which will be sent as email notifications')]
    [ValidateSet('Critical', 'High', 'Medium', 'Low')]
    [System.String] $MinimalRiskLevel

    [DscProperty()]
    [System.ComponentModel.Description('Defines the minimal alert severity which will be sent as email notifications')]
    [ValidateSet('High', 'Medium', 'Low')]
    [System.String] $MinimalSeverity
}
