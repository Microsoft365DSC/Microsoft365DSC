using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class SCPolicyConfig : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Accepted value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('Default value is false. If set to false, then you cannot specify BandwidthLimitEnabled nor DailyBandwidthLimitInMb')]
    [System.Nullable[System.Boolean]] $AdvancedClassificationEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Default value is false.')]
    [System.Nullable[System.Boolean]] $AuditFileActivity

    [DscProperty()]
    [System.ComponentModel.Description('Default value is true.')]
    [System.Nullable[System.Boolean]] $BandwidthLimitEnabled

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [MSFT_PolicyConfigBusinessJustificationList[]] $BusinessJustificationList

    [DscProperty()]
    [System.ComponentModel.Description('Default value is Off.')]
    [System.String] $CloudAppMode

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String[]] $CloudAppRestrictionList

    [DscProperty()]
    [System.ComponentModel.Description('Default value is 0. If set to 0, you cannot specify the BusinessJustificationList parameter as part of your configuration.')]
    [System.Nullable[System.UInt32]] $CustomBusinessJustificationNotification

    [DscProperty()]
    [System.ComponentModel.Description('Default value is 1000')]
    [System.Nullable[System.UInt32]] $DailyBandwidthLimitInMB

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [MSFT_PolicyConfigDLPAppGroups[]] $DLPAppGroups

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [MSFT_PolicyConfigDLPNetworkShareGroups[]] $DLPNetworkShareGroups

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [MSFT_PolicyConfigDLPPrinterGroups[]] $DLPPrinterGroups

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [MSFT_PolicyConfigDLPRemovableMediaGroups[]] $DLPRemovableMediaGroups

    [DscProperty()]
    [System.ComponentModel.Description('Default value is true.')]
    [System.Nullable[System.Boolean]] $IncludePredefinedUnallowedBluetoothApps

    [DscProperty()]
    [System.ComponentModel.Description('Default value is true.')]
    [System.Nullable[System.Boolean]] $MacDefaultPathExclusionsEnabled

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String[]] $MacPathExclusion

    [DscProperty()]
    [System.ComponentModel.Description('Default value is false.')]
    [System.Nullable[System.Boolean]] $NetworkPathEnforcementEnabled

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $NetworkPathExclusion

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String[]] $PathExclusion

    [DscProperty()]
    [System.ComponentModel.Description('Default value is false')]
    [System.Nullable[System.Boolean]] $serverDlpEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Default value is false')]
    [System.Nullable[System.Boolean]] $FileCopiedToCloudFullUrlEnabled

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [MSFT_PolicyConfigEvidenceStoreSettings] $EvidenceStoreSettings

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [MSFT_PolicyConfigDLPSiteGroups[]] $SiteGroups

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [MSFT_PolicyConfigApp[]] $UnallowedApp

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [MSFT_PolicyConfigApp[]] $UnallowedCloudSyncApp

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [MSFT_PolicyConfigApp[]] $UnallowedBluetoothApp

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [MSFT_PolicyConfigApp[]] $UnallowedBrowser

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [MSFT_PolicyConfigQuarantineParameters] $QuarantineParameters

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String[]] $VPNSettings

    [DscProperty()]
    [System.ComponentModel.Description('The EnableLabelCoauth parameter enables or disables co-authoring support in Office desktop apps for the entire organization. Default value is false.')]
    [System.Nullable[System.Boolean]] $EnableLabelCoauth

    [DscProperty()]
    [System.ComponentModel.Description('The EnableSpoAipMigration parameter enables or disables built-in labeling for supported Office files in SharePoint and OneDrive.')]
    [System.Nullable[System.Boolean]] $EnableSpoAipMigration

    [DscProperty()]
    [System.ComponentModel.Description('The ExtendTeamsDlpPoliciesToSharePointOneDrive parameter enables the Teams DLP Policy to automatically extend protection to the content stored in OneDrive shared in 1:1 chats and content stored in SharePoint associated with Teams teams shared through channel chats.')]
    [System.Nullable[System.Boolean]] $ExtendTeamsDlpPoliciesToSharePointOneDrive

    [DscProperty()]
    [System.ComponentModel.Description('The RuleErrorAction parameter specifies what to do if an error is encountered during the evaluation of the rule. Valid values are: Ignore (default value), RetryThenBlock.')]
    [ValidateSet('Ignore', 'RetryThenBlock')]
    [System.String] $RuleErrorAction

    [DscProperty()]
    [System.ComponentModel.Description('The SenderAddressLocation parameter specifies where to look for sender addresses in conditions and exceptions that examine sender email addresses. Valid values are: Header: Only examine senders in the message headers (the From field). This value is the default. Envelope: Only examine senders from the message envelope (the MAIL FROM value used in SMTP message transmission, which is typically stored in the Return-Path field). HeaderOrEnvelope: Examine senders in the message header (the From field) and the message envelope (the Return-Path field).')]
    [ValidateSet('Header', 'Envelope', 'HeaderOrEnvelope')]
    [System.String] $SenderAddressLocation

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

    [SCPolicyConfig] Get()
    {
        $BusinessJustificationListValue = $null
        $EvidenceStoreSettingsValue = $null
        $Name = $null
        $VPNSettingsValue = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [SCPolicyConfig]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Purview Policy Config'

        try
        {
            $null = $this.Connect('SecurityComplianceCenter')

            #Ensure the proper dependencies are installed in the current environment.
            Confirm-M365DSCDependencies

            #region Telemetry
            $this.AddTelemetry('Get')
            #endregion

            $instance = Get-PolicyConfig -ErrorAction Stop
            $EndpointDlpGlobalSettingsValue = ConvertFrom-Json $instance.EndpointDlpGlobalSettings
            $DlpPrinterGroupsObject = ConvertFrom-Json $instance.DlpPrinterGroups
            $DlpAppGroupsObject = ConvertFrom-Json $instance.DlpAppGroups
            $SiteGroupsObject = ConvertFrom-Json $instance.SiteGroups
            $DLPRemovableMediaGroupsObject = ConvertFrom-Json $instance.DLPRemovableMediaGroups
            $DlpNetworkShareGroupsObject = ConvertFrom-Json $instance.DlpNetworkShareGroups

            #EvidenceStoreSettings
            $entry = $EndpointDlpGlobalSettingsValue | Where-Object { $_.Setting -eq 'EvidenceStoreSettings' }
            if ($null -ne $entry)
            {
                $entry = ConvertFrom-Json $entry.Value
                $EvidenceStoreSettingsValue = [ordered]@{
                    FileEvidenceIsEnabled = $entry.FileEvidenceIsEnabled
                    NumberOfDaysToRetain  = [Uint32]$entry.NumberOfDaysToRetain
                    StorageAccounts       = [Array]$entry.StorageAccounts
                    Store                 = $entry.Store
                }
            }

            # NetworkPathExclusion
            $NetworkPathExclusionValue = ($EndpointDlpGlobalSettingsValue | Where-Object { $_.Setting -eq 'NetworkPathExclusion' }).Value

            # DlpAppGroups
            $DlpAppGroupsValue = @()
            foreach ($group in $DlpAppGroupsObject)
            {
                $entry = [ordered]@{
                    Name        = $group.Name
                    Id          = $group.Id
                    Description = $group.Description
                    Apps        = @()
                }

                foreach ($appEntry in $group.Apps)
                {
                    $app = [ordered]@{
                        ExecutableName = $appEntry.ExecutableName
                        Name           = $appEntry.Name
                        Quarantine     = [Boolean]::Parse($appEntry.Quarantine)
                    }
                    $entry.Apps += $app
                }
                $DlpAppGroupsValue += $entry
            }

            # CloudAppMode
            $CloudAppModeValue = ($EndpointDlpGlobalSettingsValue | Where-Object { $_.Setting -eq 'CloudAppMode' }).Value

            # SiteGroups
            $SiteGroupsValue = @()
            foreach ($siteGroup in $SiteGroupsObject)
            {
                $entry = [ordered]@{
                    Id   = $siteGroup.Id
                    Name = $siteGroup.Name
                }

                $addresses = @()
                foreach ($address in $siteGroup.Addresses)
                {
                    $addresses += [ordered]@{
                        MatchType    = $address.MatchType
                        Url          = $address.Url
                        AddressLower = $address.AddressLower
                        AddressUpper = $address.AddressUpper
                    }
                }
                $entry.Add('Addresses', $addresses)
                $SiteGroupsValue += $entry
            }

            # CustomBusinessJustificationNotification
            $CustomBusinessJustificationNotificationValue = [Uint32]($EndpointDlpGlobalSettingsValue | Where-Object { $_.Setting -eq 'CustomBusinessJustificationNotification' }).Value

            if (-not [System.String]::IsNullOrEmpty($EndpointDlpGlobalSettingsValue.Setting))
            {
                $entities = $EndpointDlpGlobalSettingsValue | Where-Object -FilterScript { $_.Setting -eq 'BusinessJustificationList' }

                # BusinessJustificationList
                if ($null -ne $entities)
                {
                    $entities = ConvertFrom-Json ($entities.value)
                    $BusinessJustificationListValue = @()
                    foreach ($entity in $entities)
                    {
                        $current = [ordered]@{
                            Id                = $entity.Id
                            Enable            = [Boolean]$entity.Enable
                            justificationText = [System.String]($entity.justificationText | Select-Object -First 1) # Contains only one value
                        }
                        $BusinessJustificationListValue += $current
                    }
                }

                # VPNSettings
                $entity = $EndpointDlpGlobalSettingsValue | Where-Object { $_.Setting -eq 'VPNSettings' }
                if ($null -ne $entity)
                {
                    $entity = ConvertFrom-Json ($entity.value)
                    $VPNSettingsValue = [Array]$entity.serverAddress
                }
            }
            else
            {
                $BusinessJustificationListValue = @()
                $VPNSettingsValue = @()
            }

            # DlpPrinterGroups
            $DlpPrinterGroupsValue = @()
            foreach ($group in $DlpPrinterGroupsObject.groups)
            {
                $entry = [ordered]@{
                    groupName = $group.groupName
                    groupId   = $group.groupId
                }

                $printers = @()
                foreach ($printer in $group.printers)
                {
                    $current = [ordered]@{
                        universalPrinter = $printer.universalPrinter -eq 'true'
                        usbPrinter       = $printer.usbPrinter -eq 'true'
                        usbPrinterId     = $printer.usbPrinterPID
                        name             = $printer.name
                        alias            = $printer.alias
                        usbPrinterVID    = $printer.usbPrinterVID
                        ipRange          = @{
                            fromAddress = $printer.ipRange.from
                            toAddress   = $printer.ipRange.to
                        }
                        corporatePrinter = $printer.CorporatePrinter -eq 'true'
                        printToLocal     = $printer.printToLocal -eq 'true'
                        printToFile      = $printer.printToFile -eq 'true'
                    }

                    $printers += $current
                }
                $entry.Add('printers', $printers)
                $DlpPrinterGroupsValue += $entry
            }

            # DLPRemovableMediaGroups
            $DLPRemovableMediaGroupsValue = @()
            foreach ($group in $DLPRemovableMediaGroupsObject.groups)
            {
                $entry = [ordered]@{
                    groupName = $group.groupName
                }

                $medias = @()
                foreach ($media in $group.removableMedia)
                {
                    $current = [ordered]@{
                        deviceId          = $media.deviceId
                        removableMediaVID = $media.removableMediaVID
                        name              = $media.name
                        alias             = $media.alias
                        removableMediaPID = $media.removableMediaPID
                        instancePathId    = $media.instancePathId
                        serialNumberId    = $media.serialNumberId
                        hardwareId        = $media.hardwareId
                    }
                    $medias += $current
                }
                $entry.Add('removableMedia', $medias)

                $DLPRemovableMediaGroupsValue += $entry
            }

            # DlpNetworkShareGroups
            $DlpNetworkShareGroupsValue = @()
            foreach ($group in $DlpNetworkShareGroupsObject.groups)
            {
                $entry = [ordered]@{
                    groupName    = $group.groupName
                    groupId      = $group.groupId
                    networkPaths = [Array]$group.networkPaths
                }
                $DlpNetworkShareGroupsValue += $entry
            }

            $QuarantineParametersValue = $null
            if ($null -ne ($EndpointDlpGlobalSettingsValue | Where-Object { $_.Setting -eq 'QuarantineParameters' }))
            {
                $quarantineInfo = [Array]($EndpointDlpGlobalSettingsValue | Where-Object { $_.Setting -eq 'QuarantineParameters' }).Value
                $quarantineInfo = ConvertFrom-Json $quarantineInfo[0]
                $QuarantineParametersValue = [ordered]@{
                    EnableQuarantineForCloudSyncApps = $quarantineInfo.EnableQuarantineForCloudSyncApps
                    QuarantinePath                   = $quarantineInfo.QuarantinePath
                    MacQuarantinePath                = $quarantineInfo.MacQuarantinePath
                    ShouldReplaceFile                = $quarantineInfo.ShouldReplaceFile
                    FileReplacementText              = $quarantineInfo.FileReplacementText
                }
            }

            #EnableLabelCoauthValue
            $EnableLabelCoauthValue = $false # default value
            if (-not [System.String]::IsNullOrEmpty($instance.EnableLabelCoauth))
            {
                $EnableLabelCoauthValue = $instance.EnableLabelCoauth
            }

            Write-Verbose -Message 'Found the Purview Policy Config'
            $results = @{
                IsSingleInstance                           = 'Yes'
                EvidenceStoreSettings                      = $EvidenceStoreSettingsValue
                NetworkPathExclusion                       = $NetworkPathExclusionValue
                DLPAppGroups                               = $DlpAppGroupsValue
                CloudAppMode                               = $CloudAppModeValue
                SiteGroups                                 = $SiteGroupsValue
                CustomBusinessJustificationNotification    = $CustomBusinessJustificationNotificationValue
                BusinessJustificationList                  = $BusinessJustificationListValue
                DLPPrinterGroups                           = $DlpPrinterGroupsValue
                DLPRemovableMediaGroups                    = $DLPRemovableMediaGroupsValue
                DLPNetworkShareGroups                      = $DlpNetworkShareGroupsValue
                VPNSettings                                = $VPNSettingsValue
                EnableLabelCoauth                          = $EnableLabelCoauthValue
                EnableSpoAipMigration                      = $instance.EnableSpoAipMigration
                QuarantineParameters                       = $QuarantineParametersValue
                ExtendTeamsDlpPoliciesToSharePointOneDrive = $instance.ExtendTeamsDlpToSpoOdbConsent
                RuleErrorAction                            = $instance.RuleErrorAction
                SenderAddressLocation                      = $instance.SenderAddressLocation
            }
            $defaultValues = @{
                AdvancedClassificationEnabled           = $false
                AuditFileActivity                       = $false
                BandwidthLimitEnabled                   = $true
                CloudAppRestrictionList                 = @()
                DailyBandwidthLimitInMB                 = 1000
                FileCopiedToCloudFullUrlEnabled         = $false
                IncludePredefinedUnallowedBluetoothApps = $true
                MacDefaultPathExclusionsEnabled         = $true
                MacPathExclusion                        = @()
                NetworkPathEnforcementEnabled           = $false
                PathExclusion                           = @()
                serverDlpEnabled                        = $false
            }
            foreach ($settingName in $defaultValues.Keys)
            {
                $settingValue = ($EndpointDlpGlobalSettingsValue | Where-Object -Property Setting -EQ $settingName).Value
                if ([System.String]::IsNullOrEmpty($settingValue))
                {
                    $settingValue = $defaultValues[$settingName]
                }
                elseif ($defaultValues[$settingName] -is [System.Boolean])
                {
                    $settingValue = [System.Boolean]::Parse($settingValue)
                }
                $results.Add($settingName, $settingValue)
            }
            foreach ($settingName in @('UnallowedApp', 'UnallowedCloudSyncApp', 'UnallowedBluetoothApp', 'UnallowedBrowser'))
            {
                $applications = @()
                foreach ($entry in ($EndpointDlpGlobalSettingsValue | Where-Object -Property Setting -EQ $settingName))
                {
                    $applications += @{
                        Value      = $entry.Value
                        Executable = $entry.Executable
                    }
                }
                $results.Add($settingName, $applications)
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
        $Name = $null
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message 'Setting configuration of the Purview Policy Config'

        $null = $this.Connect('SecurityComplianceCenter')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $boundParameters = $this.GetBoundParameters()
        $currentPolicyConfig = Get-PolicyConfig -ErrorAction Stop

        $currentSiteGroups = ConvertFrom-Json $currentPolicyConfig.SiteGroups
        $SiteGroupsValue = @()
        foreach ($site in $this.SiteGroups)
        {
            $entry = @{
                Name = $site.Name
            }

            $currentGroup = [SCPolicyConfig]::FindGroup($currentSiteGroups, $site.Id, $site.Name)
            if ($null -ne $currentGroup)
            {
                $entry.Add('Id', $currentGroup.Id)
                if ($null -ne $currentGroup.Description)
                {
                    $entry.Add('Description', $currentGroup.Description)
                }
            }

            $addressesValue = @()
            foreach ($address in $site.Addresses)
            {
                $addressesValue += @{
                    MatchType    = $address.MatchType
                    Url          = $address.Url
                    AddressLower = $address.AddressLower
                    AddressUpper = $address.AddressUpper
                }
            }

            $entry.Add('Addresses', (ConvertTo-Json $addressesValue -Compress -Depth 10))
            $SiteGroupsValue += $entry
        }

        # Set-PolicyConfig replaces the whole list
        $currentSettings = ConvertFrom-Json $currentPolicyConfig.EndpointDlpGlobalSettings
        $EndpointDlpGlobalSettingsValue = @()
        foreach ($setting in $currentSettings)
        {
            if (-not $boundParameters.ContainsKey($setting.Setting))
            {
                $entry = @{}
                foreach ($property in $setting.PSObject.Properties)
                {
                    $entry.Add($property.Name, $property.Value)
                }
                $EndpointDlpGlobalSettingsValue += $entry
            }
        }

        # These settings are stored as JSON text
        $jsonSettings = @{}
        if ($null -ne $this.EvidenceStoreSettings)
        {
            $storageAccounts = @()
            foreach ($storageAccount in $this.EvidenceStoreSettings.StorageAccounts)
            {
                $storageAccounts += @{
                    Name    = $storageAccount.Name
                    BlobUri = $storageAccount.BlobUri
                }
            }

            $jsonSettings.EvidenceStoreSettings = ConvertTo-Json @{
                FileEvidenceIsEnabled = $this.EvidenceStoreSettings.FileEvidenceIsEnabled
                Store                 = $this.EvidenceStoreSettings.Store
                NumberOfDaysToRetain  = $this.EvidenceStoreSettings.NumberOfDaysToRetain
                StorageAccounts       = $storageAccounts
            } -Depth 10 -Compress
        }

        if ($null -ne $this.QuarantineParameters)
        {
            $jsonSettings.QuarantineParameters = ConvertTo-Json @{
                EnableQuarantineForCloudSyncApps = $this.QuarantineParameters.EnableQuarantineForCloudSyncApps
                QuarantinePath                   = $this.QuarantineParameters.QuarantinePath
                MacQuarantinePath                = $this.QuarantineParameters.MacQuarantinePath
                ShouldReplaceFile                = $this.QuarantineParameters.ShouldReplaceFile
                FileReplacementText              = $this.QuarantineParameters.FileReplacementText
            } -Depth 10 -Compress
        }

        if ($null -ne $this.BusinessJustificationList)
        {
            $justifications = @()
            foreach ($justification in $this.BusinessJustificationList)
            {
                $justificationTexts = @()
                if (-not [System.String]::IsNullOrEmpty($justification.justificationText))
                {
                    $justificationTexts += $justification.justificationText
                }
                $justifications += @{
                    Id                = $justification.Id
                    Enable            = $justification.Enable
                    justificationText = $justificationTexts
                }
            }
            $jsonSettings.BusinessJustificationList = ConvertTo-Json $justifications -Depth 10 -Compress
        }

        if ($null -ne $this.VPNSettings)
        {
            $jsonSettings.VPNSettings = ConvertTo-Json @{ serverAddress = $this.VPNSettings } -Depth 10 -Compress
        }

        foreach ($settingName in @(
                'AdvancedClassificationEnabled'
                'BandwidthLimitEnabled'
                'DailyBandwidthLimitInMB'
                'EvidenceStoreSettings'
                'MacDefaultPathExclusionsEnabled'
                'PathExclusion'
                'MacPathExclusion'
                'UnallowedApp'
                'UnallowedCloudSyncApp'
                'NetworkPathEnforcementEnabled'
                'NetworkPathExclusion'
                'QuarantineParameters'
                'IncludePredefinedUnallowedBluetoothApps'
                'UnallowedBluetoothApp'
                'UnallowedBrowser'
                'CloudAppRestrictionList'
                'CloudAppMode'
                'CustomBusinessJustificationNotification'
                'BusinessJustificationList'
                'VPNSettings'
                'serverDlpEnabled'
                'AuditFileActivity'
                'FileCopiedToCloudFullUrlEnabled'
            ))
        {
            if (($settingName -eq 'DailyBandwidthLimitInMB' -and $this.BandwidthLimitEnabled -eq $false) -or
                ($settingName -eq 'CloudAppMode' -and [System.String]::IsNullOrEmpty($this.CloudAppMode)))
            {
                continue
            }

            $settingValues = $this.$settingName
            if ($jsonSettings.ContainsKey($settingName))
            {
                $settingValues = $jsonSettings[$settingName]
            }

            foreach ($settingValue in $settingValues)
            {
                $entry = @{
                    Setting = $settingName
                    Value   = "$settingValue"
                }
                if ($settingValue -is [MSFT_PolicyConfigApp])
                {
                    $entry.Value = $settingValue.Value
                    $entry.Add('Executable', "$($settingValue.Executable)")

                    $currentApp = $currentSettings | Where-Object -FilterScript {
                        $_.Setting -eq $settingName -and $_.Executable -eq $settingValue.Executable
                    } | Select-Object -First 1
                    if ($null -ne $currentApp.FfeEnabled)
                    {
                        $entry.Add('FfeEnabled', $currentApp.FfeEnabled)
                    }
                }
                elseif ($settingValue -is [System.Boolean] -and $settingName -ne 'IncludePredefinedUnallowedBluetoothApps')
                {
                    $entry.Value = $entry.Value.ToLower()
                }
                $EndpointDlpGlobalSettingsValue += $entry
            }
        }

        $currentAppGroups = ConvertFrom-Json $currentPolicyConfig.DlpAppGroups
        $DLPAppGroupsValue = @()
        foreach ($group in $this.DLPAppGroups)
        {
            $entry = @{
                Name        = $group.Name
                Description = "$($group.Description)"
            }

            $currentGroup = [SCPolicyConfig]::FindGroup($currentAppGroups, $group.Id, $group.Name)
            if ($null -ne $currentGroup)
            {
                $entry.Add('Id', $currentGroup.Id)
            }

            $appsValues = @()
            foreach ($app in $group.Apps)
            {
                $appEntry = @{
                    Name           = $app.Name
                    ExecutableName = $app.ExecutableName
                    Quarantine     = $app.Quarantine
                }

                $currentApp = $currentGroup.Apps | Where-Object -Property ExecutableName -EQ $app.ExecutableName | Select-Object -First 1
                if ($null -ne $currentApp.FfeEnabled)
                {
                    $appEntry.Add('FfeEnabled', $currentApp.FfeEnabled)
                }
                $appsValues += $appEntry
            }
            $entry.Add('Apps', (ConvertTo-Json $appsValues -Depth 10 -Compress))
            $DLPAppGroupsValue += $entry
        }

        $DlpPrinterGroupsValue = @{
            groups = @()
        }
        $groupCount = 0
        foreach ($group in $this.DLPPrinterGroups)
        {
            $entry = @{
                groupName = "$($group.groupName.ToString())"
                printers  = @()
            }

            foreach ($printer in $group.printers)
            {
                $printerEntry = Remove-NullEntriesFromHashtable -Hash @{
                    alias         = $printer.alias
                    name          = $printer.name
                    usbPrinterPID = $printer.usbPrinterId
                    usbPrinterVID = $printer.usbPrinterVID
                }

                foreach ($flag in @('universalPrinter', 'usbPrinter', 'corporatePrinter', 'printToFile', 'printToLocal'))
                {
                    if ($null -ne $printer.$flag)
                    {
                        $printerEntry.Add($flag, "$($printer.$flag)".ToLower())
                    }
                }

                if (-not [System.String]::IsNullOrEmpty($printer.ipRange.fromAddress))
                {
                    $printerEntry.Add('ipRange', @(
                            @{
                                from = $printer.ipRange.fromAddress
                                to   = $printer.ipRange.toAddress
                            }
                        ))
                }
                $entry.printers += $printerEntry
            }
            $DlpPrinterGroupsValue.groups += $entry
            $groupCount++
        }
        if ($groupCount -eq 0)
        {
            $DlpPrinterGroupsValue = $null
        }

        $DLPRemovableMediaGroupsValue = @{
            groups = @()
        }
        $groupCount = 0
        foreach ($group in $this.DLPRemovableMediaGroups)
        {
            $entry = @{
                groupName      = $group.groupName
                removableMedia = @(
                )
            }

            foreach ($media in $group.removableMedia)
            {
                $entry.removableMedia += Remove-NullEntriesFromHashtable -Hash @{
                    alias             = $media.alias
                    name              = $media.name
                    removableMediaPID = $media.removableMediaPID
                    removableMediaVID = $media.removableMediaVID
                    serialNumberId    = $media.serialNumberId
                    deviceId          = $media.deviceId
                    instancePathId    = $media.instancePathId
                    hardwareId        = $media.hardwareId
                }
            }
            $DLPRemovableMediaGroupsValue.groups += $entry
            $groupCount++
        }
        if ($groupCount -eq 0)
        {
            $DLPRemovableMediaGroupsValue = $null
        }

        $params = @{
            EndpointDlpGlobalSettings = $EndpointDlpGlobalSettingsValue
        }

        if ($boundParameters.ContainsKey('SiteGroups'))
        {
            $params.Add('SiteGroups', $SiteGroupsValue)
        }

        if ($boundParameters.ContainsKey('DLPAppGroups'))
        {
            $params.Add('DlpAppGroups', $DLPAppGroupsValue)
        }

        if ($boundParameters.ContainsKey('DLPPrinterGroups'))
        {
            $params.Add('DlpPrinterGroups', (ConvertTo-Json $DlpPrinterGroupsValue -Depth 10 -Compress))
        }

        if ($boundParameters.ContainsKey('DLPRemovableMediaGroups'))
        {
            $params.Add('DLPRemovableMediaGroups', (ConvertTo-Json $DLPRemovableMediaGroupsValue -Depth 10 -Compress))
        }

        if ($boundParameters.ContainsKey('EnableLabelCoauth'))
        {
            $params.Add('EnableLabelCoauth', $this.EnableLabelCoauth)
        }

        if ($boundParameters.ContainsKey('DLPNetworkShareGroups'))
        {
            $DLPNetworkShareGroupsValue = @{
                groups = @()
            }
            foreach ($group in $this.DLPNetworkShareGroups)
            {
                $DLPNetworkShareGroupsValue.groups += @{
                    groupName    = $group.groupName
                    networkPaths = @($group.networkPaths)
                }
            }
            $params.Add('DlpNetworkShareGroups', (ConvertTo-Json $DLPNetworkShareGroupsValue -Depth 10 -Compress))
        }

        if ($boundParameters.ContainsKey('EnableSpoAipMigration') -and `
                $this.EnableSpoAipMigration -ne $currentPolicyConfig.EnableSpoAipMigration)
        {
            $params.Add('EnableSpoAipMigration', $this.EnableSpoAipMigration)
        }

        foreach ($parameterName in @('ExtendTeamsDlpPoliciesToSharePointOneDrive', 'RuleErrorAction', 'SenderAddressLocation'))
        {
            if ($boundParameters.ContainsKey($parameterName))
            {
                $params.Add($parameterName, $this.$parameterName)
            }
        }

        Write-Verbose -Message "Updating policy config with values:`r`n$(Convert-M365DscHashtableToString -Hashtable $params)"
        Set-PolicyConfig @params
    }

    hidden static [System.Object] FindGroup([System.Object[]] $Groups, [System.String] $Id, [System.String] $Name)
    {
        $group = $Groups | Where-Object -FilterScript { -not [System.String]::IsNullOrEmpty($Id) -and $_.Id -eq $Id }
        if ($null -eq $group)
        {
            $group = $Groups | Where-Object -Property Name -EQ $Name | Select-Object -First 1
        }
        return $group
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'SecurityComplianceCenter'
    }
}

class MSFT_PolicyConfigBusinessJustificationList
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('TBD')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $justificationText

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.Nullable[System.Boolean]] $Enable
}

class MSFT_PolicyConfigDLPAppGroups
{
    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $Id

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('TBD')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [MSFT_PolicyConfigDLPApp[]] $Apps
}

class MSFT_PolicyConfigDLPNetworkShareGroups
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('TBD')]
    [System.String] $groupName

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $groupId

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String[]] $networkPaths
}

class MSFT_PolicyConfigDLPPrinterGroups
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('TBD')]
    [System.String] $groupName

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $groupId

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [MSFT_PolicyConfigPrinter[]] $printers
}

class MSFT_PolicyConfigDLPRemovableMediaGroups
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('TBD')]
    [System.String] $groupName

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [MSFT_PolicyConfigRemovableMedia[]] $removableMedia
}

class MSFT_PolicyConfigEvidenceStoreSettings
{
    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.Nullable[System.Boolean]] $FileEvidenceIsEnabled

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.Nullable[System.UInt32]] $NumberOfDaysToRetain

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [MSFT_PolicyConfigStorageAccount[]] $StorageAccounts

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $Store
}

class MSFT_PolicyConfigDLPSiteGroups
{
    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $Id

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('TBD')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [MSFT_PolicyConfigSiteGroupAddress[]] $addresses
}

class MSFT_PolicyConfigApp
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the application.')]
    [System.String] $Value

    [DscProperty()]
    [System.ComponentModel.Description('Name of the executable file.')]
    [System.String] $Executable
}

class MSFT_PolicyConfigQuarantineParameters
{
    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.Nullable[System.Boolean]] $EnableQuarantineForCloudSyncApps

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $QuarantinePath

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $MacQuarantinePath

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.Nullable[System.Boolean]] $ShouldReplaceFile

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $FileReplacementText
}

class MSFT_PolicyConfigDLPApp
{
    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $ExecutableName

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('TBD')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.Nullable[System.Boolean]] $Quarantine
}

class MSFT_PolicyConfigPrinter
{
    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.Nullable[System.Boolean]] $universalPrinter

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.Nullable[System.Boolean]] $usbPrinter

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $usbPrinterId

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $name

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('TBD')]
    [System.String] $alias

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $usbPrinterVID

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [MSFT_PolicyConfigIPRange] $ipRange

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.Nullable[System.Boolean]] $corporatePrinter

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.Nullable[System.Boolean]] $printToLocal

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.Nullable[System.Boolean]] $printToFile
}

class MSFT_PolicyConfigRemovableMedia
{
    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $deviceId

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $removableMediaVID

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $name

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('TBD')]
    [System.String] $alias

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $removableMediaPID

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $instancePathId

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $serialNumberId

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $hardwareId
}

class MSFT_PolicyConfigStorageAccount
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('TBD')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $BlobUri
}

class MSFT_PolicyConfigSiteGroupAddress
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The match type to perform. If UrlMatch is selected, then the Url property must be configured. If IPv4 or IPv6RangeMatch are selected, then AddressLower and AddressUpper must be configured.')]
    [ValidateSet('UrlMatch', 'IPv4RangeMatch', 'IPv6RangeMatch')]
    [System.String] $MatchType

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $Url

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $AddressLower

    [DscProperty()]
    [System.ComponentModel.Description('TBD')]
    [System.String] $AddressUpper
}

class MSFT_PolicyConfigIPRange
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('TBD')]
    [System.String] $fromAddress

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('TBD')]
    [System.String] $toAddress
}
