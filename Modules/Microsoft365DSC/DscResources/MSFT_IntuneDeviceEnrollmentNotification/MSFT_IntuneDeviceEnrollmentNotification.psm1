using module ..\_Base\M365DSCResourceBase.psm1
using module ..\_Base\M365DSCComplexTypes.psm1

[DscResource()]
class IntuneDeviceEnrollmentNotification : M365DSCIntuneResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('Represents the assignment to the Intune policy.')]
    [MSFT_DeviceManagementConfigurationPolicyAssignments[]] $Assignments

    [DscProperty()]
    [System.ComponentModel.Description('The description of the device enrollment configuration')]
    [System.String] $Description

    [DscProperty(Key)]
    [System.ComponentModel.Description('The display name of the device enrollment configuration')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('The list of notification data. Required to create the notification.')]
    [MSFT_MicrosoftGraphNotificationMessageTemplate[]] $NotificationTemplates

    [DscProperty(Key)]
    [System.ComponentModel.Description('Platform type of the Enrollment Notification. Possible values are: allPlatforms, ios, windows, windowsPhone, android, androidForWork, mac, linux.')]
    [ValidateSet('allPlatforms', 'ios', 'windows', 'windowsPhone', 'android', 'androidForWork', 'mac', 'linux')]
    [System.String] $PlatformType

    [DscProperty()]
    [System.ComponentModel.Description('Priority is used when a user exists in multiple groups that are assigned enrollment configuration. Users are subject only to the configuration with the lowest priority value.')]
    [System.Nullable[System.Int32]] $Priority

    [DscProperty()]
    [System.ComponentModel.Description('Optional role scope tags for the enrollment restrictions.')]
    [System.String[]] $RoleScopeTagIds

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the notification should exist.')]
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

    [IntuneDeviceEnrollmentNotification] Get()
    {
        Write-Verbose -Message "Getting configuration of the Intune Device Enrollment Notification with Id {$($this.Id)}, DisplayName {$($this.DisplayName)} and PlatformType {$($this.PlatformType)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Id -ne $this.Id)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $getValue = $null
                if (-not [System.String]::IsNullOrEmpty($this.Id))
                {
                    $getValue = Get-MgBetaDeviceManagementDeviceEnrollmentConfiguration -DeviceEnrollmentConfigurationId $this.Id `
                        -ErrorAction SilentlyContinue | Where-Object -Property platformType -EQ $this.PlatformType
                }

                if ($null -eq $getValue -and -not [System.String]::IsNullOrEmpty($this.DisplayName))
                {
                    $getValue = Get-MgBetaDeviceManagementDeviceEnrollmentConfiguration `
                        -All `
                        -Filter "displayName eq '$($this.DisplayName -replace "'", "''")' and deviceEnrollmentConfigurationType eq 'enrollmentNotificationsConfiguration'" `
                        -ErrorAction SilentlyContinue | Where-Object -Property platformType -EQ $this.PlatformType
                }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Intune Device Enrollment Notification with DisplayName {$($this.DisplayName)} and PlatformType {$($this.PlatformType)}"
                    return $this.AsResult($nullResult)
                }

                if ($getValue -is [System.Array])
                {
                    throw "Found multiple notifications with DisplayName {$($this.DisplayName)} and PlatformType {$($this.PlatformType)}, make sure that they are unique."
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Intune Device Enrollment Notification with Id {$($getValue.Id)}"

            $notification = @{
                notificationTemplates = $this.GetLinkedTemplates($getValue.notificationTemplates)
            }
            $result = @{
                Description           = $getValue.Description
                DisplayName           = $getValue.DisplayName
                Id                    = $getValue.Id
                NotificationTemplates = $this.GetComplexValue($notification, 'NotificationTemplates')
                PlatformType          = $getValue.platformType
                Priority              = $getValue.Priority
                RoleScopeTagIds       = Resolve-M365DSCIntuneRoleScopeTagNames -CurrentValues $getValue.RoleScopeTagIds -DesiredValues $this.RoleScopeTagIds
                Ensure                = 'Present'
            }

            $assignmentResult = Get-M365DSCIntuneAssignments -Instance $getValue -ScriptBlock {
                Get-MgBetaDeviceManagementDeviceEnrollmentConfigurationAssignment -DeviceEnrollmentConfigurationId $getValue.Id
            }
            $result.Add('Assignments', $assignmentResult)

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
        Write-Verbose -Message "Setting configuration of the Intune Device Enrollment Notification with Id {$($this.Id)}, DisplayName {$($this.DisplayName)} and PlatformType {$($this.PlatformType)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $currentInstance = $this.Get().ToHashtable()

            if ($this.Assignments.dataType -contains '#microsoft.graph.exclusionGroupAssignmentTarget')
            {
                throw "The notification {$($this.DisplayName)} cannot exclude groups. Intune would assign the notification to them."
            }

            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

            if ($boundParameters.ContainsKey('RoleScopeTagIds'))
            {
                $boundParameters.RoleScopeTagIds = Resolve-M365DSCIntuneRoleScopeTagIds -RoleScopeTagIds $this.RoleScopeTagIds
            }

            $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters
            $templates = $boundParameters.NotificationTemplates
            $boundParameters.Remove('Id') | Out-Null
            $boundParameters.Remove('Assignments') | Out-Null
            $boundParameters.Remove('NotificationTemplates') | Out-Null
            $boundParameters.Remove('Priority') | Out-Null
            $boundParameters.Add('@odata.type', '#microsoft.graph.deviceEnrollmentNotificationConfiguration')

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the Intune Device Enrollment Notification with DisplayName {$($this.DisplayName)} and PlatformType {$($this.PlatformType)}"

                if ($templates.Count -eq 0)
                {
                    throw "Specify at least one entry in NotificationTemplates to create the notification {$($this.DisplayName)}."
                }

                # The service creates an empty template for every link with an empty id.
                $templateLinks = @()
                foreach ($template in $templates)
                {
                    $templateLinks += "$($template.templateType)_$([System.Guid]::Empty)"
                }

                $createParameters = $boundParameters
                $createParameters.Add('notificationTemplates', $templateLinks)
                if (-not $createParameters.ContainsKey('RoleScopeTagIds'))
                {
                    $createParameters.Add('roleScopeTagIds', @('0'))
                }

                $createdInstance = New-MgBetaDeviceManagementDeviceEnrollmentConfiguration -BodyParameter $createParameters

                $this.UpdateTemplates($createdInstance, $templates)
                $this.UpdateAssignments($createdInstance.Id)
                $this.UpdatePriority($createdInstance.Id, $createdInstance.Priority)
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating the Intune Device Enrollment Notification with Id {$($currentInstance.Id)}"

                $updateParameters = $boundParameters
                $updateParameters.Remove('PlatformType') | Out-Null

                Update-MgBetaDeviceManagementDeviceEnrollmentConfiguration -DeviceEnrollmentConfigurationId $currentInstance.Id -BodyParameter $updateParameters | Out-Null

                if ($this.GetBoundParameters().ContainsKey('NotificationTemplates'))
                {
                    $notification = Get-MgBetaDeviceManagementDeviceEnrollmentConfiguration -DeviceEnrollmentConfigurationId $currentInstance.Id -ErrorAction Stop
                    $this.UpdateTemplates($notification, $templates)
                }

                if ($this.GetBoundParameters().ContainsKey('Assignments'))
                {
                    $this.UpdateAssignments($currentInstance.Id)
                }

                $this.UpdatePriority($currentInstance.Id, $currentInstance.Priority)
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing the Intune Device Enrollment Notification with Id {$($currentInstance.Id)}"

                Remove-MgBetaDeviceManagementDeviceEnrollmentConfiguration -DeviceEnrollmentConfigurationId $currentInstance.Id | Out-Null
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

    # The list without this filter does not contain the notifications.
    hidden [System.Object[]] GetExportInstances()
    {
        $mergedFilter = $this.GetMergedFilter("deviceEnrollmentConfigurationType eq 'enrollmentNotificationsConfiguration'")
        return Get-MgBetaDeviceManagementDeviceEnrollmentConfiguration `
            -All `
            -Filter $mergedFilter `
            -ExpandProperty 'assignments' `
            -ErrorAction Stop
    }

    # Reads the templates of links such as 'Email_<id>'. A template that does not exist anymore is left out.
    hidden [System.Object[]] GetLinkedTemplates([System.String[]] $TemplateLinks)
    {
        $requests = @()
        foreach ($templateLink in $TemplateLinks)
        {
            $requests += @{
                id     = $templateLink
                method = 'GET'
                url    = "/deviceManagement/notificationMessageTemplates/$($templateLink.Split('_')[1])?`$expand=localizedNotificationMessages"
            }
        }

        $templates = @()
        $responses = Invoke-M365DSCGraphBatchRequest -Requests $requests | Where-Object -Property status -EQ 200
        foreach ($response in $responses)
        {
            $templates += @{
                id                            = $response.body.id
                templateType                  = $response.id.Split('_')[0].ToLower()
                brandingOptions               = $response.body.brandingOptions.Split(',')
                localizedNotificationMessages = $response.body.localizedNotificationMessages
            }
        }

        return $templates
    }

    hidden [void] UpdateTemplates([System.Object] $Notification, [System.Object[]] $Templates)
    {
        $currentTemplates = $this.GetLinkedTemplates($Notification.notificationTemplates)
        $addedTemplates = @($Templates | Where-Object -Property templateType -NotIn $currentTemplates.templateType)
        $removedTemplates = @($currentTemplates | Where-Object -Property templateType -NotIn $Templates.templateType)

        foreach ($template in $addedTemplates)
        {
            Write-Verbose -Message "Adding the template of type {$($template.templateType)} to the Intune Device Enrollment Notification with Id {$($Notification.Id)}"
            $createdTemplate = New-MgBetaDeviceManagementNotificationMessageTemplate -BodyParameter @{
                displayName     = 'EnrollmentNotificationInternalMEO'
                brandingOptions = 'none'
            }
            $currentTemplates += @{
                id           = $createdTemplate.Id
                templateType = $template.templateType
            }
        }

        if ($addedTemplates.Count -gt 0 -or $removedTemplates.Count -gt 0)
        {
            $templateLinks = @()
            foreach ($template in $currentTemplates)
            {
                if ($template.id -notin $removedTemplates.id)
                {
                    $templateLinks += "$($template.templateType)_$($template.id)"
                }
            }

            Update-MgBetaDeviceManagementDeviceEnrollmentConfiguration -DeviceEnrollmentConfigurationId $Notification.Id -BodyParameter @{
                '@odata.type'         = '#microsoft.graph.deviceEnrollmentNotificationConfiguration'
                notificationTemplates = $templateLinks
            } | Out-Null
        }

        foreach ($template in $removedTemplates)
        {
            Write-Verbose -Message "Removing the template of type {$($template.templateType)} from the Intune Device Enrollment Notification with Id {$($Notification.Id)}"
            Remove-MgBetaDeviceManagementNotificationMessageTemplate -NotificationMessageTemplateId $template.id
        }

        foreach ($template in $Templates)
        {
            $currentTemplate = $currentTemplates | Where-Object -Property templateType -EQ $template.templateType
            if ($template.ContainsKey('brandingOptions'))
            {
                Update-MgBetaDeviceManagementNotificationMessageTemplate -NotificationMessageTemplateId $currentTemplate.id -BodyParameter @{
                    brandingOptions = $template.brandingOptions -join ','
                } | Out-Null
            }

            if ($template.ContainsKey('localizedNotificationMessages'))
            {
                Update-M365DSCIntuneLocalizedNotificationMessage -NotificationMessageTemplateId $currentTemplate.id `
                    -CurrentMessages $currentTemplate.localizedNotificationMessages `
                    -DesiredMessages $template.localizedNotificationMessages
            }
        }
    }

    hidden [void] UpdateAssignments([System.String] $NotificationId)
    {
        $assignmentsHash = ConvertTo-IntunePolicyAssignment -IncludeDeviceFilter:$true -Assignments $this.Assignments
        Update-DeviceConfigurationPolicyAssignment `
            -DeviceConfigurationPolicyId $NotificationId `
            -Targets $assignmentsHash `
            -Repository 'deviceManagement/deviceEnrollmentConfigurations' `
            -RootIdentifier 'enrollmentConfigurationAssignments'
    }

    hidden [void] UpdatePriority([System.String] $NotificationId, [System.Int32] $CurrentPriority)
    {
        if ($this.GetBoundParameters().ContainsKey('Priority') -and $this.Priority -ne $CurrentPriority)
        {
            Set-MgBetaDeviceManagementDeviceEnrollmentConfigurationPriority -DeviceEnrollmentConfigurationId $NotificationId -Priority $this.Priority | Out-Null
        }
    }
}

class MSFT_MicrosoftGraphNotificationMessageTemplate
{
    [DscProperty()]
    [System.ComponentModel.Description('The Message Template Branding Options. Branding is defined in the Intune Admin Console. Possible values are: none, includeCompanyLogo, includeCompanyName, includeContactInformation, includeCompanyPortalLink, includeDeviceDetails.')]
    [ValidateSet('none', 'includeCompanyLogo', 'includeCompanyName', 'includeContactInformation', 'includeCompanyPortalLink', 'includeDeviceDetails')]
    [System.String[]] $BrandingOptions

    [DscProperty()]
    [System.ComponentModel.Description('The list of localized messages for this Notification Message Template.')]
    [MSFT_DeviceManagementNotificationMessageTemplate[]] $LocalizedNotificationMessages

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Template type of the Enrollment Notification. Possible values are: email, push.')]
    [ValidateSet('email', 'push')]
    [System.String] $TemplateType
}
