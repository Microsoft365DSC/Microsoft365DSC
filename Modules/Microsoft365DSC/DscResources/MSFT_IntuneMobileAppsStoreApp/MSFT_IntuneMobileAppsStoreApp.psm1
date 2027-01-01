using module ..\_Base\M365DSCResourceBase.psm1
using module ..\_Base\M365DSCComplexTypes.psm1

[DscResource()]
class IntuneMobileAppsStoreApp : M365DSCIntuneResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id

    [DscProperty(Key)]
    [System.ComponentModel.Description('The admin provided or imported title of the app.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The architecture for which this app can run on. Only applicable for the ''iOS'' TargetPlatform.')]
    [MSFT_MicrosoftGraphiosDeviceType] $ApplicableDeviceType

    [DscProperty()]
    [System.ComponentModel.Description('The App Store URL. Cannot be changed after creation.')]
    [System.String] $AppStoreUrl

    [DscProperty()]
    [System.ComponentModel.Description('The Identity Name. Only applicable for the ''iOS'' TargetPlatform.')]
    [System.String] $BundleId

    [DscProperty()]
    [System.ComponentModel.Description('The value for the minimum applicable operating system.')]
    [MSFT_MicrosoftGraphMinimumOperatingSystem] $MinimumSupportedOperatingSystem

    [DscProperty()]
    [System.ComponentModel.Description('The description of the app.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('The developer of the app.')]
    [System.String] $Developer

    [DscProperty()]
    [System.ComponentModel.Description('The more information Url.')]
    [System.String] $InformationUrl

    [DscProperty()]
    [System.ComponentModel.Description('The value indicating whether the app is marked as featured by the admin.')]
    [System.Nullable[System.Boolean]] $IsFeatured

    [DscProperty()]
    [System.ComponentModel.Description('The large icon, to be displayed in the app details and used for upload of the icon.')]
    [MSFT_MicrosoftGraphMimeContent] $LargeIcon

    [DscProperty()]
    [System.ComponentModel.Description('Notes for the app.')]
    [System.String] $Notes

    [DscProperty()]
    [System.ComponentModel.Description('The owner of the app.')]
    [System.String] $Owner

    [DscProperty()]
    [System.ComponentModel.Description('The privacy statement Url.')]
    [System.String] $PrivacyInformationUrl

    [DscProperty()]
    [System.ComponentModel.Description('The publisher of the app.')]
    [System.String] $Publisher

    [DscProperty()]
    [System.ComponentModel.Description('List of scope tag ids for this mobile app.')]
    [System.String[]] $RoleScopeTagIds

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The target platform of the mobile app.')]
    [ValidateSet('android', 'ios')]
    [System.String] $TargetPlatform

    [DscProperty()]
    [System.ComponentModel.Description('The list of categories for this app.')]
    [MSFT_DeviceManagementMobileAppCategory[]] $Categories

    [DscProperty()]
    [System.ComponentModel.Description('Represents the assignment to the Intune policy.')]
    [MSFT_DeviceManagementStoreMobileAppAssignment[]] $Assignments

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the policy exists, absent ensures it is removed.')]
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

    IntuneMobileAppsStoreApp() : base()
    {
        $this.ResourceCache['androidExclusive'] = @('V4_0', 'V4_0_3', 'V4_1', 'V4_2', 'V4_3', 'V4_4', 'V5_0', 'V5_1', 'V6_0', 'V7_0', 'V7_1', 'V8_1')
        $this.ResourceCache['iOSExclusive'] = @('V16_0', 'V17_0', 'V18_0', 'V26_0', 'V27_0')

        # Graph resolves OData type casts case-sensitively, while ValidateSet accepts any casing.
        $this.ResourceCache['odataTypes'] = @{
            android = '#microsoft.graph.androidStoreApp'
            ios     = '#microsoft.graph.iosStoreApp'
        }
    }

    [IntuneMobileAppsStoreApp] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [IntuneMobileAppsStoreApp]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Intune Mobile Apps Store App with Id {$($this.Id)} and DisplayName {$($this.DisplayName)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.DisplayName -ne $this.DisplayName)
            {

                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $getValue = $null

                #region resource generator code
                if (-not [System.String]::IsNullOrEmpty($this.Id))
                {
                    $getValue = Get-MgBetaDeviceAppManagementMobileApp -MobileAppId $this.Id -ExpandProperty 'categories', 'assignments' -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Intune Mobile Apps Store App with Id {$($this.Id)}"

                    if (-not [System.String]::IsNullOrEmpty($this.DisplayName))
                    {
                        $getValue = Get-MgBetaDeviceAppManagementMobileApp -All `
                            -Filter "DisplayName eq '$($this.DisplayName -replace "'", "''")'" `
                            -ErrorAction SilentlyContinue | Where-Object -Property '@odata.type' -In @('#microsoft.graph.androidStoreApp', '#microsoft.graph.iosStoreApp')
                    }
                }
                #endregion
                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Intune Mobile Apps Store App with DisplayName {$($this.DisplayName)}"
                    return $this.AsResult($nullResult)
                }

                $getValue = Get-MgBetaDeviceAppManagementMobileApp -MobileAppId $getValue.Id -ExpandProperty 'categories', 'assignments'
            }
            else
            {
                $getValue = Get-MgBetaDeviceAppManagementMobileApp -MobileAppId $this.ExportedInstance.Id `
                    -ExpandProperty 'categories', 'assignments'
            }
            $resolvedId = $getValue.Id
            Write-Verbose -Message "Found the Intune Mobile Apps Store App with Id {$($resolvedId)} and DisplayName {$($this.DisplayName)}"

            $results = @{
                #region resource generator code
                ApplicableDeviceType            = $this.GetComplexValue($getValue, 'ApplicableDeviceType')
                AppStoreUrl                     = $getValue.appStoreUrl
                BundleId                        = $getValue.bundleId
                Categories                      = $this.GetComplexValue($getValue, 'Categories')
                MinimumSupportedOperatingSystem = $this.GetComplexValue($getValue, 'MinimumSupportedOperatingSystem')
                Description                     = $getValue.Description
                Developer                       = $getValue.Developer
                DisplayName                     = $getValue.DisplayName
                InformationUrl                  = $getValue.InformationUrl
                IsFeatured                      = $getValue.IsFeatured
                LargeIcon                       = $this.GetComplexValue($getValue, 'LargeIcon')
                Notes                           = $getValue.Notes
                Owner                           = $getValue.Owner
                PrivacyInformationUrl           = $getValue.PrivacyInformationUrl
                Publisher                       = $getValue.Publisher
                RoleScopeTagIds                 = Resolve-M365DSCIntuneRoleScopeTagNames -CurrentValues $getValue.RoleScopeTagIds -DesiredValues $this.RoleScopeTagIds
                TargetPlatform                  = $getValue.'@odata.type'.Replace('#microsoft.graph.', '').Replace('StoreApp', '')
                Id                              = $getValue.Id
                Ensure                          = 'Present'
                #endregion
            }
            $assignmentResult = Get-M365DSCIntuneAssignments -MobileApp -Instance $getValue -ScriptBlock {
                Get-MgBetaDeviceAppManagementMobileAppAssignment -MobileAppId $resolvedId
            }
            foreach ($assignment in $assignmentResult)
            {
                if ($null -ne $assignment.assignmentSettings -and $null -ne $assignment.assignmentSettings.vpnConfigurationId)
                {
                    $vpnConfiguration = Get-MgBetaDeviceManagementDeviceConfiguration -DeviceConfigurationId $assignment.assignmentSettings.vpnConfigurationId -Property 'DisplayName' -ErrorAction SilentlyContinue
                    if ($null -ne $vpnConfiguration)
                    {
                        $assignment.assignmentSettings.vpnConfigurationId = $vpnConfiguration.DisplayName
                    }
                }
            }
            $results.Add('Assignments', $assignmentResult)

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

        Write-Verbose -Message "Setting configuration of the Intune Mobile Apps Store App with Id {$($this.Id)} and DisplayName {$($this.DisplayName)}"

        $this.ValidateBoundParameters()

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()

        foreach ($assignment in $this.Assignments)
        {
            if ($null -ne $assignment.assignmentSettings -and -not [System.String]::IsNullOrEmpty($assignment.assignmentSettings.vpnConfigurationId))
            {
                if (-not [System.Guid]::TryParse($assignment.assignmentSettings.vpnConfigurationId, [ref][System.Guid]::Empty))
                {
                    [array]$vpnConfiguration = Get-MgBetaDeviceManagementDeviceConfiguration -All -Filter "displayName eq '$($assignment.assignmentSettings.vpnConfigurationId -replace "'", "''")'" | Where-Object -Property '@odata.type' -Like '#microsoft.graph.*VpnConfiguration'
                    if ($null -eq $vpnConfiguration -or $vpnConfiguration.Count -eq 0)
                    {
                        throw "Could not find a VPN Configuration Policy with DisplayName '$($assignment.assignmentSettings.vpnConfigurationId)'."
                    }
                    $assignment.assignmentSettings.vpnConfigurationId = $vpnConfiguration.Id
                }
            }
        }

        $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

        if ($boundParameters.ContainsKey('RoleScopeTagIds'))
        {
            $boundParameters.RoleScopeTagIds = Resolve-M365DSCIntuneRoleScopeTagIds -RoleScopeTagIds $this.RoleScopeTagIds
        }

        $boundParameters.Remove('Categories') | Out-Null
        $boundParameters.Remove('TargetPlatform') | Out-Null

        $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters

        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Intune Mobile Apps Store App with DisplayName {$($this.DisplayName)}"
            $createParameters = $boundParameters
            $createParameters.Remove('Assignments') | Out-Null

            $createParameters.Remove('Id') | Out-Null

            #region resource generator code
            $createParameters.Add('@odata.type', $this.GetODataType())
            $policy = New-MgBetaDeviceAppManagementMobileApp -BodyParameter $createParameters

            if ($this.GetBoundParameters().ContainsKey('Categories'))
            {
                Update-DeviceAppManagementAppCategory -App $policy -Categories $this.Categories
            }

            if ($policy.Id)
            {
                $assignmentsHash = ConvertTo-IntuneMobileAppAssignment -IncludeDeviceFilter:$true -Assignments $this.Assignments
                Wait-M365DSCIntuneMobileAppPublished -AppId $policy.Id
                Update-DeviceAppManagementPolicyAssignment `
                    -AppManagementPolicyId $policy.Id `
                    -Assignments $assignmentsHash
            }
            #endregion
        }
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Intune Mobile Apps Store App with Id {$($currentInstance.Id)} and DisplayName {$($this.DisplayName)}"
            $updateParameters = $boundParameters
            $updateParameters.Remove('AppStoreUrl') | Out-Null
            $updateParameters.Remove('Assignments') | Out-Null

            $updateParameters.Remove('Id') | Out-Null

            #region resource generator code
            $updateParameters.Add('@odata.type', $this.GetODataType())
            Update-MgBetaDeviceAppManagementMobileApp `
                -MobileAppId $currentInstance.Id `
                -BodyParameter $updateParameters

            if ($this.GetBoundParameters().ContainsKey('Categories'))
            {
                Update-DeviceAppManagementAppCategory -App $currentInstance -Categories $this.Categories -Compare
            }

            if ($this.GetBoundParameters().ContainsKey('Assignments'))
            {
                $assignmentsHash = ConvertTo-IntuneMobileAppAssignment -IncludeDeviceFilter:$true -Assignments $this.Assignments
                Update-DeviceAppManagementPolicyAssignment `
                    -AppManagementPolicyId $currentInstance.Id `
                    -Assignments $assignmentsHash
            }
            #endregion
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Intune Mobile Apps Store App with Id {$($currentInstance.Id)} and DisplayName {$($this.DisplayName)}"
            #region resource generator code
            Remove-MgBetaDeviceAppManagementMobileApp -MobileAppId $currentInstance.Id
            #endregion
        }
    }

    [bool] Test()
    {
        $this.ValidateBoundParameters()

        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [void] ValidateBoundParameters()
    {
        $this.AssertPropertyAllowed(@('ApplicableDeviceType', 'BundleId'), 'TargetPlatform', @('iOS'))
        foreach ($version in $this.ResourceCache['iOSExclusive'])
        {
            $this.AssertPropertyAllowed("MinimumSupportedOperatingSystem.$version", 'TargetPlatform', @('iOS'))
        }
        foreach ($version in $this.ResourceCache['androidExclusive'])
        {
            $this.AssertPropertyAllowed("MinimumSupportedOperatingSystem.$version", 'TargetPlatform', @('Android'))
        }
    }

    hidden [System.Object[]] GetExportInstances()
    {
        $mergedFilter = $this.GetMergedFilter("isof('microsoft.graph.androidStoreApp') or isof('microsoft.graph.iosStoreApp')")
        return Get-MgBetaDeviceAppManagementMobileApp `
            -Filter $mergedFilter `
            -All `
            -ErrorAction Stop
    }

    hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)
    {
        return @{
            Id             = $Instance.Id
            DisplayName    = $Instance.DisplayName
            TargetPlatform = $Instance.'@odata.type'.Replace('#microsoft.graph.', '').Replace('StoreApp', '')
            Ensure         = 'Present'
        }
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            ExcludedProperties = @('AppStoreUrl', 'TargetPlatform')
        }
    }

    hidden [System.String] GetODataType()
    {
        $odataTypes = $this.ResourceCache['odataTypes']
        if ([System.String]::IsNullOrEmpty($this.TargetPlatform) -or -not $odataTypes.ContainsKey($this.TargetPlatform))
        {
            throw "TargetPlatform {$($this.TargetPlatform)} is not supported for an Intune Mobile Apps Store App."
        }

        return $odataTypes[$this.TargetPlatform]
    }
}


class MSFT_DeviceManagementStoreMobileAppAssignment : MSFT_DeviceManagementMobileAppAssignment
{
    [DscProperty()]
    [System.ComponentModel.Description('The settings of the assignment.')]
    [MSFT_DeviceManagementStoreMobileAppAssignmentSettings] $assignmentSettings
}

class MSFT_DeviceManagementStoreMobileAppAssignmentSettings : MSFT_DeviceManagementMobileAppAssignmentSettings
{
    [DscProperty()]
    [System.ComponentModel.Description('Display name or Id of the VPN configuration profile associated with this policy.')]
    [System.String] $vpnConfigurationId

    [DscProperty()]
    [System.ComponentModel.Description('When TRUE, indicates that the app should be uninstalled when the device is removed from Intune. When FALSE, indicates that the app will not be uninstalled when the device is removed from Intune. By default, property is set to null which internally is treated as TRUE.')]
    [System.Nullable[System.Boolean]] $uninstallOnDeviceRemoval

    [DscProperty()]
    [System.ComponentModel.Description('When TRUE, indicates that the app can be uninstalled by the user. When FALSE, indicates that the app cannot be uninstalled by the user. By default, this property is set to null which internally is treated as TRUE.')]
    [System.Nullable[System.Boolean]] $isRemovable

    [DscProperty()]
    [System.ComponentModel.Description('When TRUE, indicates that the app should not be backed up to iCloud. When FALSE, indicates that the app may be backed up to iCloud. By default, this property is set to null which internally is treated as FALSE.')]
    [System.Nullable[System.Boolean]] $preventManagedAppBackup
}
