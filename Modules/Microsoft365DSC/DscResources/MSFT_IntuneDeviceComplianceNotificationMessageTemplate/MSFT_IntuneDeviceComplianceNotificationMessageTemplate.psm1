using module ..\_Base\M365DSCResourceBase.psm1
using module ..\_Base\M365DSCComplexTypes.psm1

[DscResource()]
class IntuneDeviceComplianceNotificationMessageTemplate : M365DSCIntuneResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('The Message Template Branding Options. Branding is defined in the Intune Admin Console. Possible values are: none, includeCompanyLogo, includeCompanyName, includeContactInformation, includeCompanyPortalLink, includeDeviceDetails')]
    [ValidateSet('none', 'includeCompanyLogo', 'includeCompanyName', 'includeContactInformation', 'includeCompanyPortalLink', 'includeDeviceDetails')]
    [System.String[]] $BrandingOptions

    [DscProperty()]
    [System.ComponentModel.Description('The localized notification message templates.')]
    [MSFT_DeviceManagementNotificationMessageTemplate[]] $LocalizedNotificationMessages

    [DscProperty()]
    [System.ComponentModel.Description('Display name for the Notification Message Template.')]
    [System.String] $Description

    [DscProperty(Key)]
    [System.ComponentModel.Description('Display name for the Notification Message Template.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('List of Scope Tags for this Entity instance.')]
    [System.String[]] $RoleScopeTagIds

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id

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

    [IntuneDeviceComplianceNotificationMessageTemplate] Get()
    {
        Write-Verbose -Message "Getting configuration of the Intune Device Compliance Notification Message Template with Id {$($this.Id)} and DisplayName {$($this.DisplayName)}"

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
                    $getValue = Get-MgBetaDeviceManagementNotificationMessageTemplate -NotificationMessageTemplateId $this.Id `
                        -ExpandProperty 'localizedNotificationMessages' `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Intune Device Compliance Notification Message Template with Id {$($this.Id)}"

                    if (-not [System.String]::IsNullOrEmpty($this.DisplayName))
                    {
                        $getValue = Get-MgBetaDeviceManagementNotificationMessageTemplate -All `
                            -Filter "DisplayName eq '$($this.DisplayName -replace "'", "''")'" `
                            -ExpandProperty 'localizedNotificationMessages' `
                            -ErrorAction SilentlyContinue
                    }
                }
                #endregion
                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Intune Device Compliance Notification Message Template with DisplayName {$($this.DisplayName)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }
            $resolvedId = $getValue.Id
            Write-Verbose -Message "Found the Intune Device Compliance Notification Message Template with Id {$($resolvedId)} and DisplayName {$($this.DisplayName)}"

            #region resource generator code
            $enumBrandingOptions = $null
            if ($null -ne $getValue.BrandingOptions)
            {
                $enumBrandingOptions = $getValue.BrandingOptions.Split(',')
            }

            #endregion

            $results = @{
                #region resource generator code
                BrandingOptions               = $enumBrandingOptions
                Description                   = $getValue.Description
                DisplayName                   = $getValue.DisplayName
                LocalizedNotificationMessages = $this.GetComplexValue($getValue, 'LocalizedNotificationMessages')
                RoleScopeTagIds               = Resolve-M365DSCIntuneRoleScopeTagNames -CurrentValues $getValue.RoleScopeTagIds -DesiredValues $this.RoleScopeTagIds
                Id                            = $getValue.Id
                Ensure                        = 'Present'
                #endregion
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
        Write-Verbose -Message "Setting configuration of the Intune Device Compliance Notification Message Template with Id {$($this.Id)} and DisplayName {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()
        $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

        if ($boundParameters.ContainsKey('RoleScopeTagIds'))
        {
            $boundParameters.RoleScopeTagIds = Resolve-M365DSCIntuneRoleScopeTagIds -RoleScopeTagIds $this.RoleScopeTagIds
        }

        if ($boundParameters.ContainsKey('BrandingOptions'))
        {
            $boundParameters.BrandingOptions = $boundParameters.BrandingOptions -join ','
        }

        $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters

        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Intune Device Compliance Notification Message Template with DisplayName {$($this.DisplayName)}"

            $createParameters = $boundParameters
            $createParameters.Remove('Id') | Out-Null

            $localizedNotificationMessagesConverted = $createParameters.LocalizedNotificationMessages
            $createParameters.Remove('LocalizedNotificationMessages') | Out-Null
            #region resource generator code
            $policy = New-MgBetaDeviceManagementNotificationMessageTemplate -BodyParameter $createParameters
            #endregion

            Update-M365DSCIntuneLocalizedNotificationMessage -NotificationMessageTemplateId $policy.Id `
                -DesiredMessages $localizedNotificationMessagesConverted
        }
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Intune Device Compliance Notification Message Template with Id {$($currentInstance.Id)} and DisplayName {$($this.DisplayName)}"

            $updateParameters = $boundParameters
            $updateParameters.Remove('Id') | Out-Null
            $localizedNotificationMessagesConverted = $updateParameters.LocalizedNotificationMessages
            $updateParameters.Remove('LocalizedNotificationMessages') | Out-Null

            #region resource generator code
            Update-MgBetaDeviceManagementNotificationMessageTemplate `
                -NotificationMessageTemplateId $currentInstance.Id `
                -BodyParameter $updateParameters

            if ($null -ne $localizedNotificationMessagesConverted)
            {
                Update-M365DSCIntuneLocalizedNotificationMessage -NotificationMessageTemplateId $currentInstance.Id `
                    -CurrentMessages $currentInstance.LocalizedNotificationMessages `
                    -DesiredMessages $localizedNotificationMessagesConverted
            }
            #endregion
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Intune Device Compliance Notification Message Template with Id {$($currentInstance.Id)} and DisplayName {$($this.DisplayName)}"
            #region resource generator code
            Remove-MgBetaDeviceManagementNotificationMessageTemplate -NotificationMessageTemplateId $currentInstance.Id
            #endregion
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.Object[]] GetExportInstances()
    {
        $mergedFilter = $this.GetMergedFilter("displayName ne 'EnrollmentNotificationInternalMEO'")
        return Get-MgBetaDeviceManagementNotificationMessageTemplate `
            -ExpandProperty 'localizedNotificationMessages' `
            -Filter $mergedFilter `
            -All `
            -ErrorAction Stop
    }
}
