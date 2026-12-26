using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class PlacesTenantSettings : M365DSCResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('This parameter controls whether users can see buildings in Work plans, Workplace presence, Places finder, and other parts of the Microsoft Places experience. Each entry is ''Default:true'' or ''Default:false'' for the tenant, or ''OID:<object id>@<tenant id>:true'' for a mail-enabled security group.')]
    [System.String[]] $EnableBuildings

    [DscProperty()]
    [System.ComponentModel.Description('This parameter controls whether users can access the Places app, on the web or inside Outlook, Teams and in Microsoft 365 app. Each entry is ''Default:true'' or ''Default:false'' for the tenant, or ''OID:<object id>@<tenant id>:true'' for a mail-enabled security group.')]
    [System.String[]] $EnablePlacesWebApp

    [DscProperty(Key)]
    [System.ComponentModel.Description('Only valid value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('This parameter controls whether users can access Places finder and book individual desks. Each entry is ''Default:true'' or ''Default:false'' for the tenant, or ''OID:<object id>@<tenant id>:true'' for a mail-enabled security group.')]
    [System.String[]] $PlacesFinderEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Enable buildings for analytics. Use ''Default:All'' to enable all configured buildings or ''Default:'' to disable all buildings.')]
    [System.String] $SpaceAnalyticsBuildingsList

    [DscProperty()]
    [System.ComponentModel.Description('This parameter controls whether users have access to Analytics. Each entry is ''Default:true'' or ''Default:false'' for the tenant, or ''OID:<object id>@<tenant id>:true'' for a mail-enabled security group.')]
    [System.String[]] $SpaceAnalyticsEnabled

    [DscProperty()]
    [System.ComponentModel.Description('The SSIDs of the wireless networks that set the work location of connected users to ''In the office''. Use ''Default:SSID-1;SSID-2'' to specify several networks or ''Default:'' to remove all networks.')]
    [System.String] $WorkplaceWifiNetworkSSIDList

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the Places Admin')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID tenant used for authentication.')]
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
    [System.ComponentModel.Description('Access token used for authentication.')]
    [System.String[]] $AccessTokens

    [PlacesTenantSettings] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [PlacesTenantSettings]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Microsoft Places Tenant Settings'

        try
        {
            if (-not $this.ExportedInstance)
            {
                $null = $this.Connect('MicrosoftPlaces')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $settings = $this.GetPlacesSettings()
            }
            else
            {
                $settings = $this.ExportedInstance
            }

            $currentSettings = @{}
            foreach ($propertyName in @('EnableBuildings', 'EnablePlacesWebApp', 'PlacesFinderEnabled', 'SpaceAnalyticsEnabled', 'SpaceAnalyticsBuildingsList', 'WorkplaceWifiNetworkSSIDList'))
            {
                $scopedValues = @()
                foreach ($scopedValue in ($settings | Where-Object -Property Name -In @("Places.$propertyName", "Presence.$propertyName")).ScopedValues)
                {
                    $value = $scopedValue.ScopeValue.StringValue
                    if ($scopedValue.ScopeValue.HasBoolValue)
                    {
                        $value = $scopedValue.ScopeValue.BoolValue.ToString().ToLower()
                    }
                    $scopedValues += "$($scopedValue.ScopeId):$value"
                }
                $currentSettings[$propertyName] = $scopedValues
            }

            Write-Verbose -Message 'Found the Microsoft Places Tenant Settings'
            $result = @{
                EnableBuildings              = $currentSettings.EnableBuildings
                EnablePlacesWebApp           = $currentSettings.EnablePlacesWebApp
                IsSingleInstance             = 'Yes'
                PlacesFinderEnabled          = $currentSettings.PlacesFinderEnabled
                SpaceAnalyticsBuildingsList  = $currentSettings.SpaceAnalyticsBuildingsList
                SpaceAnalyticsEnabled        = $currentSettings.SpaceAnalyticsEnabled
                WorkplaceWifiNetworkSSIDList = $currentSettings.WorkplaceWifiNetworkSSIDList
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

        Write-Verbose -Message 'Setting configuration of the Microsoft Places Tenant Settings'

        if (-not [System.String]::IsNullOrEmpty($this.ApplicationId))
        {
            throw 'The Microsoft Places tenant settings cannot be updated with a service principal. Please specify the Credential parameter instead.'
        }

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftPlaces')

            $updateParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
            $updateParameters.Remove('IsSingleInstance') | Out-Null
            foreach ($propertyName in @($updateParameters.Keys))
            {
                $updateParameters[$propertyName] = $updateParameters[$propertyName] -join ','
            }

            if ($updateParameters.ContainsKey('WorkplaceWifiNetworkSSIDList'))
            {
                Set-PlacesSettings -Collection 'Presence' -WorkplaceWifiNetworkSSIDList $updateParameters.WorkplaceWifiNetworkSSIDList -ErrorAction Stop | Out-Null
                $updateParameters.Remove('WorkplaceWifiNetworkSSIDList') | Out-Null
            }

            if ($updateParameters.Count -gt 0)
            {
                Set-PlacesSettings -Collection 'Places' @updateParameters -ErrorAction Stop | Out-Null
            }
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

    [string] Export()
    {
        if ($this.RequiresPowerShellCore())
        {
            return [string] $this.InvokeInPowerShellCore('Export')
        }

        $ConnectionMode = $this.Connect('MicrosoftPlaces')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            $dscContent = [System.Text.StringBuilder]::new()
            $this.ExportedInstance = $this.GetPlacesSettings()
            $Results = $this.GetForExport(@{ IsSingleInstance = 'Yes' })

            if ($null -ne $Global:M365DSCExportResourceInstancesCount)
            {
                $Global:M365DSCExportResourceInstancesCount++
            }

            $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                -ConnectionMode $ConnectionMode `
                -ModulePath $this.GetModulePath() `
                -Results $Results `
                -Credential $this.Credential
            [void]$dscContent.Append($currentDSCBlock)
            Save-M365DSCPartialExport -Content $currentDSCBlock `
                -FileName $Global:PartialExportFileName

            Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite

            return $dscContent.ToString()
        }
        catch
        {
            Write-M365DSCHost -Message $Global:M365DSCEmojiRedX

            $this.LogError($_, 'Error during Export:')

            throw
        }
    }

    hidden [System.Object[]] GetPlacesSettings()
    {
        $settings = @()
        foreach ($collection in @('Places', 'Presence'))
        {
            $settings += Get-PlacesSettings -Collection $collection -ReadFromPrimary -ErrorAction Stop
        }

        return $settings
    }
}
