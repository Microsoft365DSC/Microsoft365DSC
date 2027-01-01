using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class SCDLPCompliancePolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The Name parameter specifies the unique name of the DLP policy. If the value contains spaces, enclose the value in quotation marks.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('The Comment parameter specifies an optional comment.')]
    [System.String] $Comment

    [DscProperty()]
    [System.ComponentModel.Description('You can change the display name of DLP policies and rules.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The EndpointDLPLocation parameter specifies the user accounts to include in the DLP policy for Endpoint DLP when they are logged on to an onboarded device. You identify the account by name or email address. You can use the value All to include all user accounts.')]
    [System.String[]] $EndpointDlpLocation

    [DscProperty()]
    [System.ComponentModel.Description('The EndpointDlpLocationException parameter specifies the user accounts to exclude from Endpoint DLP when you use the value All for the EndpointDlpLocation parameter. You identify the account by name or email address.')]
    [System.String[]] $EndpointDlpLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The EndpointDlpAdaptiveScopes parameter specifies the names of the adaptive scopes whose user accounts for Endpoint DLP are included in the DLP policy.')]
    [System.String[]] $EndpointDlpAdaptiveScopes

    [DscProperty()]
    [System.ComponentModel.Description('The EndpointDlpAdaptiveScopesException parameter specifies the names of the adaptive scopes whose user accounts for Endpoint DLP are excluded from the DLP policy.')]
    [System.String[]] $EndpointDlpAdaptiveScopesException

    [DscProperty()]
    [System.ComponentModel.Description('The OnPremisesScannerDlpLocation parameter specifies the on-premises file shares and SharePoint document libraries and folders to include in the DLP policy. You can use the value All to include all on-premises file shares and SharePoint document libraries and folders.')]
    [System.String[]] $OnPremisesScannerDlpLocation

    [DscProperty()]
    [System.ComponentModel.Description('The OnPremisesScannerDlpLocationException parameter specifies the on-premises file shares and SharePoint document libraries and folders to exclude from the DLP policy if you use the value All for the OnPremisesScannerDlpLocation parameter.')]
    [System.String[]] $OnPremisesScannerDlpLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The PowerBIDlpLocation parameter specifies the Power BI workspace IDs to include in the DLP policy. Only workspaces hosted in Premium Gen2 capacities are permitted. You can use the value All to include all supported workspaces.')]
    [System.String[]] $PowerBIDlpLocation

    [DscProperty()]
    [System.ComponentModel.Description('The PowerBIDlpLocationException parameter specifies the Power BI workspace IDs to exclude from the DLP policy when you use the value All for the PowerBIDlpLocation parameter. Only workspaces hosted in Premium Gen2 capacities are permitted.')]
    [System.String[]] $PowerBIDlpLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The ThirdPartyAppDlpLocation parameter specifies the non-Microsoft cloud apps to include in the DLP policy. You can use the value All to include all connected apps.')]
    [System.String[]] $ThirdPartyAppDlpLocation

    [DscProperty()]
    [System.ComponentModel.Description('The ThirdPartyAppDlpLocationException parameter specifies the non-Microsoft cloud apps to exclude from the DLP policy when you use the value All for the ThirdPartyAppDlpLocation parameter.')]
    [System.String[]] $ThirdPartyAppDlpLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The ExchangeLocation parameter specifies Exchange Online mailboxes to include in the DLP policy. You can only use the value All for this parameter to include all mailboxes.')]
    [System.String[]] $ExchangeLocation

    [DscProperty()]
    [System.ComponentModel.Description('Exchange members to include.')]
    [System.String[]] $ExchangeSenderMemberOf

    [DscProperty()]
    [System.ComponentModel.Description('Exchange members to exclude.')]
    [System.String[]] $ExchangeSenderMemberOfException

    [DscProperty()]
    [System.ComponentModel.Description('The ExchangeAdaptiveScopes parameter specifies the names of the adaptive scopes whose Exchange mailboxes are included in the DLP policy.')]
    [System.String[]] $ExchangeAdaptiveScopes

    [DscProperty()]
    [System.ComponentModel.Description('The ExchangeAdaptiveScopesException parameter specifies the names of the adaptive scopes whose Exchange mailboxes are excluded from the DLP policy.')]
    [System.String[]] $ExchangeAdaptiveScopesException

    [DscProperty()]
    [System.ComponentModel.Description('The Mode parameter specifies the action and notification level of the DLP policy. Valid values are: Enable, TestWithNotifications, TestWithoutNotifications, Disable and PendingDeletion.')]
    [ValidateSet('Enable', 'TestWithNotifications', 'TestWithoutNotifications', 'Disable', 'PendingDeletion')]
    [System.String] $Mode

    [DscProperty()]
    [System.ComponentModel.Description('The OneDriveLocation parameter specifies the OneDrive for Business sites to include. You identify the site by its URL value, or you can use the value All to include all sites.')]
    [System.String[]] $OneDriveLocation

    [DscProperty()]
    [System.ComponentModel.Description('This parameter specifies the OneDrive for Business sites to exclude when you use the value All for the OneDriveLocation parameter. You identify the site by its URL value.')]
    [System.String[]] $OneDriveLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The OneDriveSharedBy parameter specifies the users to include in the DLP policy (the sites of the OneDrive user accounts are included in the policy). You identify the users by UPN.')]
    [System.String[]] $OneDriveSharedBy

    [DscProperty()]
    [System.ComponentModel.Description('The OneDriveSharedByMemberOf parameter specifies the distribution groups or mail-enabled security groups to include in the DLP policy (the OneDrive sites of group members are included in the policy). You identify the groups by email address.')]
    [System.String[]] $OneDriveSharedByMemberOf

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfOneDriveSharedBy parameter specifies the users to exclude from the DLP policy (the sites of the OneDrive user accounts are included in the policy). You identify the users by UPN.')]
    [System.String[]] $ExceptIfOneDriveSharedBy

    [DscProperty()]
    [System.ComponentModel.Description('The ExceptIfOneDriveSharedByMemberOf parameter specifies the distribution groups or mail-enabled security groups to exclude from the DLP policy (the OneDrive sites of group members are excluded from the policy). You identify the groups by email address.')]
    [System.String[]] $ExceptIfOneDriveSharedByMemberOf

    [DscProperty()]
    [System.ComponentModel.Description('The OneDriveAdaptiveScopes parameter specifies the names of the adaptive scopes whose OneDrive sites are included in the DLP policy.')]
    [System.String[]] $OneDriveAdaptiveScopes

    [DscProperty()]
    [System.ComponentModel.Description('The OneDriveAdaptiveScopesException parameter specifies the names of the adaptive scopes whose OneDrive sites are excluded from the DLP policy.')]
    [System.String[]] $OneDriveAdaptiveScopesException

    [DscProperty()]
    [System.ComponentModel.Description('Priority for the Policy.')]
    [System.Nullable[System.UInt32]] $Priority

    [DscProperty()]
    [System.ComponentModel.Description('The SharePointLocation parameter specifies the SharePoint Online sites to include. You identify the site by its URL value, or you can use the value All to include all sites.')]
    [System.String[]] $SharePointLocation

    [DscProperty()]
    [System.ComponentModel.Description('This parameter specifies the SharePoint Online sites to exclude when you use the value All for the SharePointLocation parameter. You identify the site by its URL value.')]
    [System.String[]] $SharePointLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The SharePointAdaptiveScopes parameter specifies the names of the adaptive scopes whose SharePoint sites are included in the DLP policy.')]
    [System.String[]] $SharePointAdaptiveScopes

    [DscProperty()]
    [System.ComponentModel.Description('The SharePointAdaptiveScopesException parameter specifies the names of the adaptive scopes whose SharePoint sites are excluded from the DLP policy.')]
    [System.String[]] $SharePointAdaptiveScopesException

    [DscProperty()]
    [System.ComponentModel.Description('Teams locations to include')]
    [System.String[]] $TeamsLocation

    [DscProperty()]
    [System.ComponentModel.Description('Teams locations to exclude.')]
    [System.String[]] $TeamsLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The TeamsAdaptiveScopes parameter specifies the names of the adaptive scopes whose Teams chat and channel messages are included in the DLP policy.')]
    [System.String[]] $TeamsAdaptiveScopes

    [DscProperty()]
    [System.ComponentModel.Description('The TeamsAdaptiveScopesException parameter specifies the names of the adaptive scopes whose Teams chat and channel messages are excluded from the DLP policy.')]
    [System.String[]] $TeamsAdaptiveScopesException

    [DscProperty()]
    [System.ComponentModel.Description('The EnforcementPlanes parameter defines the layer where policy actions are run. Browser is for use with policies applied to unmanaged cloud apps in Edge for Business. Application is for use with policies applied to Entra-registered enterprise applications in the organization. Microsoft 365 Copilot only supports CopilotExperiences.')]
    [ValidateSet('Application', 'Browser', 'CopilotExperiences', 'Network')]
    [System.String[]] $EnforcementPlanes

    [DscProperty()]
    [System.ComponentModel.Description('The Locations parameter specifies to whom, what, and where the DLP policy applies.')]
    [MSFT_SCDLPPolicyLocation[]] $Locations

    [DscProperty()]
    [System.ComponentModel.Description('The PolicyRBACScopes parameter specifies the administrative units to assign to the policy. A valid value is the display name or the Microsoft Entra ObjectID (GUID value) of the administrative unit.')]
    [System.String[]] $PolicyRBACScopes

    [DscProperty()]
    [System.ComponentModel.Description('Specify if this policy should exist or not.')]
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

    [SCDLPCompliancePolicy] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [SCDLPCompliancePolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Purview DLP Compliance Policy with Name {$($this.Name)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Name -ne $this.Name)
            {
                $null = $this.Connect('SecurityComplianceCenter')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullReturn = $this.GetBoundParameters()
                $nullReturn.Ensure = 'Absent'

                Write-Verbose -Message "Retrieving DLPCompliancePolicy {$($this.Name)}"
                $PolicyObject = Invoke-M365DSCCommand -ScriptBlock { Get-DlpCompliancePolicy -Identity $this.Name -ErrorAction Stop } -SuppressNotFoundError

                if ($null -eq $PolicyObject -or $PolicyObject.Mode -eq 'PendingDeletion')
                {
                    Write-Verbose -Message "Could not find the Purview DLP Compliance Policy with Name {$($this.Name)}"
                    return $this.AsResult($nullReturn)
                }
            }
            else
            {
                $PolicyObject = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Purview DLP Compliance Policy with Name {$($this.Name)}"

            $policyRBACScopesValue = @()
            if ($PolicyObject.PolicyRBACScopes.Count -gt 0)
            {
                $null = $this.Connect('MicrosoftGraph')
                $policyRBACScopesValue = Resolve-M365DSCAdministrativeUnitName -CurrentValues $PolicyObject.PolicyRBACScopes -DesiredValues $this.PolicyRBACScopes
            }

            $result = @{
                Ensure                                = 'Present'
                Name                                  = $PolicyObject.Name
                Comment                               = $PolicyObject.Comment
                DisplayName                           = $PolicyObject.DisplayName
                EndpointDlpLocation                   = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.EndpointDlpLocation.Name -ElementType ([System.String])
                EndpointDlpLocationException          = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.EndpointDlpLocationException.Name -ElementType ([System.String])
                EndpointDlpAdaptiveScopes             = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.EndpointDlpAdaptiveScopes.Name -ElementType ([System.String])
                EndpointDlpAdaptiveScopesException    = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.EndpointDlpAdaptiveScopesException.Name -ElementType ([System.String])
                ExchangeLocation                      = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.ExchangeLocation.Name -ElementType ([System.String])
                ExchangeSenderMemberOf                = $this.GetMemberValues($PolicyObject.ExchangeSenderMemberOf, 'PrimarySmtpAddress')
                ExchangeSenderMemberOfException       = $this.GetMemberValues($PolicyObject.ExchangeSenderMemberOfException, 'PrimarySmtpAddress')
                ExchangeAdaptiveScopes                = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.ExchangeAdaptiveScopes.Name -ElementType ([System.String])
                ExchangeAdaptiveScopesException       = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.ExchangeAdaptiveScopesException.Name -ElementType ([System.String])
                Mode                                  = $PolicyObject.Mode
                OneDriveLocation                      = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.OneDriveLocation.Name -ElementType ([System.String])
                OneDriveLocationException             = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.OneDriveLocationException.Name -ElementType ([System.String])
                OneDriveSharedBy                      = $this.GetMemberValues($PolicyObject.OneDriveSharedBy, 'PrimarySmtpAddress')
                OneDriveSharedByMemberOf              = $this.GetMemberValues($PolicyObject.OneDriveSharedByMemberOf, 'DisplayName')
                ExceptIfOneDriveSharedBy              = $this.GetMemberValues($PolicyObject.ExceptIfOneDriveSharedBy, 'PrimarySmtpAddress')
                ExceptIfOneDriveSharedByMemberOf      = $this.GetMemberValues($PolicyObject.ExceptIfOneDriveSharedByMemberOf, 'DisplayName')
                OneDriveAdaptiveScopes                = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.OneDriveAdaptiveScopes.Name -ElementType ([System.String])
                OneDriveAdaptiveScopesException       = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.OneDriveAdaptiveScopesException.Name -ElementType ([System.String])
                OnPremisesScannerDlpLocation          = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.OnPremisesScannerDlpLocation.Name -ElementType ([System.String])
                OnPremisesScannerDlpLocationException = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.OnPremisesScannerDlpLocationException.Name -ElementType ([System.String])
                PowerBIDlpLocation                    = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.PowerBIDlpLocation.Name -ElementType ([System.String])
                PowerBIDlpLocationException           = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.PowerBIDlpLocationException.Name -ElementType ([System.String])
                Priority                              = $PolicyObject.Priority
                SharePointLocation                    = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.SharePointLocation.Name -ElementType ([System.String])
                SharePointLocationException           = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.SharePointLocationException.Name -ElementType ([System.String])
                SharePointAdaptiveScopes              = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.SharePointAdaptiveScopes.Name -ElementType ([System.String])
                SharePointAdaptiveScopesException     = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.SharePointAdaptiveScopesException.Name -ElementType ([System.String])
                TeamsLocation                         = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.TeamsLocation.Name -ElementType ([System.String])
                TeamsLocationException                = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.TeamsLocationException.Name -ElementType ([System.String])
                TeamsAdaptiveScopes                   = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.TeamsAdaptiveScopes.Name -ElementType ([System.String])
                TeamsAdaptiveScopesException          = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.TeamsAdaptiveScopesException.Name -ElementType ([System.String])
                ThirdPartyAppDlpLocation              = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.ThirdPartyAppDlpLocation.Name -ElementType ([System.String])
                ThirdPartyAppDlpLocationException     = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.ThirdPartyAppDlpLocationException.Name -ElementType ([System.String])
                EnforcementPlanes                     = $PolicyObject.EnforcementPlanes
                Locations                             = ConvertFrom-M365DSCPolicyLocation -PolicyLocations $PolicyObject.Locations -DesiredLocations $this.Locations
                PolicyRBACScopes                      = $policyRBACScopesValue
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

        Write-Verbose -Message "Setting configuration of the Purview DLP Compliance Policy with Name {$($this.Name)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $CurrentPolicy = $this.Get().ToHashtable()

        $null = $this.Connect('MicrosoftGraph')

        $boundParameters = $this.GetBoundParameters()

        foreach ($propertyName in @('OneDriveSharedByMemberOf', 'ExceptIfOneDriveSharedByMemberOf'))
        {
            if ($this.$propertyName.Count -eq 0)
            {
                continue
            }

            $groupIds = @()
            foreach ($group in $this.$propertyName)
            {
                $groupId = Get-M365DSCGroupIdByDisplayName -GroupDisplayName $group
                if ($null -eq $groupId)
                {
                    throw "Failed to find group with display name '$group' to add to $propertyName. Ensure the group exists and the display name is correct."
                }
                $groupIds += $groupId
            }
            $boundParameters[$propertyName] = $groupIds
        }

        if ($this.Ensure -eq 'Present' -and $boundParameters.ContainsKey('PolicyRBACScopes'))
        {
            $boundParameters.PolicyRBACScopes = Resolve-M365DSCAdministrativeUnitId -Values $this.PolicyRBACScopes
        }

        $endpointDlpLocationSupported = (Get-Command -Name 'New-DlpCompliancePolicy').Parameters.ContainsKey('EndpointDlpLocation')
        if (-not $endpointDlpLocationSupported -and
            ($boundParameters.ContainsKey('EndpointDlpLocation') -or $boundParameters.ContainsKey('EndpointDlpLocationException')))
        {
            Write-Warning -Message "The Security & Compliance cmdlets no longer accept EndpointDlpLocation and EndpointDlpLocationException. Both are ignored for policy {$($this.Name)}."
            $boundParameters.Remove('EndpointDlpLocation') | Out-Null
            $boundParameters.Remove('EndpointDlpLocationException') | Out-Null
        }

        if ($this.Locations.Length -gt 0)
        {
            $boundParameters.Locations = ConvertTo-M365DSCPolicyLocation -DesiredLocations $this.Locations -CurrentInstance $CurrentPolicy -PolicyName $this.Name
        }

        if ($this.Ensure -eq 'Present' -and $CurrentPolicy.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Purview DLP Compliance Policy with Name {$($this.Name)}"
            $createParameters = $boundParameters
            $CreationParams = Remove-M365DSCAuthenticationParameter -BoundParameters $createParameters
            New-DLPCompliancePolicy @CreationParams
        }
        elseif ($this.Ensure -eq 'Present' -and $CurrentPolicy.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Purview DLP Compliance Policy with Name {$($this.Name)}"
            $updateParameters = $boundParameters
            $CreationParams = Remove-M365DSCAuthenticationParameter -BoundParameters $updateParameters
            $CreationParams.Remove('Name') | Out-Null
            $CreationParams.Add('Identity', $this.Name) | Out-Null

            $locationNames = @(
                'SharePointLocation'
                'ExchangeLocation'
                'OneDriveLocation'
                'OnPremisesScannerDlpLocation'
                'PowerBIDlpLocation'
                'TeamsLocation'
                'ThirdPartyAppDlpLocation'
                'OneDriveLocationException'
                'SharePointLocationException'
                'TeamsLocationException'
                'OnPremisesScannerDlpLocationException'
                'PowerBIDlpLocationException'
                'ThirdPartyAppDlpLocationException'
            )
            if ($endpointDlpLocationSupported)
            {
                $locationNames += @('EndpointDlpLocation', 'EndpointDlpLocationException')
            }
            Update-M365DSCLocationParameter -Parameters $CreationParams `
                -CurrentValues $CurrentPolicy `
                -DesiredValues $this `
                -LocationNames $locationNames

            Write-Verbose -Message "Updating Policy with values: $(Convert-M365DscHashtableToString -Hashtable $CreationParams)"
            Set-DLPCompliancePolicy @CreationParams
        }
        elseif ($this.Ensure -eq 'Absent' -and $CurrentPolicy.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Purview DLP Compliance Policy with Name {$($this.Name)}"
            # If the Policy exists and it shouldn't, simply remove it;
            try
            {
                $policy = Get-DlpCompliancePolicy -Identity $this.Name -ErrorAction SilentlyContinue
                if ($null -eq $policy)
                {
                    Write-Verbose -Message "Policy $($this.Name) was not found."
                }
                elseif ("$($policy.Mode)" -ne 'PendingDeletion')
                {
                    Remove-DLPCompliancePolicy -Identity $this.Name -Confirm:$false
                }
                else
                {
                    Write-Verbose -Message "Policy $($this.Name) is already in the process of being deleted."
                }
            }
            catch
            {
                $this.LogError($_, "Error removing the DLP compliance policy $($this.Name)")

                throw
            }
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'SecurityComplianceCenter'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-DLPCompliancePolicy -ErrorAction Stop | Where-Object -Property Mode -NE 'PendingDeletion'
    }

    # Returns one property of the members, which the cmdlet returns as JSON.
    hidden [System.String[]] GetMemberValues([System.Object[]] $Members, [System.String] $PropertyName)
    {
        $values = @()
        foreach ($member in $Members)
        {
            $values += (ConvertFrom-Json $member).$PropertyName
        }

        return $values
    }
}

class MSFT_SCDLPPolicyLocation
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Where the DLP policy applies. For Microsoft 365 Copilot, use the value Copilot.M365. For an application in Entra ID, use its application id.')]
    [System.String] $Location

    [DscProperty()]
    [System.ComponentModel.Description('The source of the location, for example Entra for an application in Entra ID. Not used for Microsoft 365 Copilot.')]
    [System.String] $LocationSource

    [DscProperty()]
    [System.ComponentModel.Description('The type of the location. Use Individual for an application and Group for an application group. Not used for Microsoft 365 Copilot.')]
    [ValidateSet('Individual', 'Group')]
    [System.String] $LocationType

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('What the DLP policy applies to. Use the value Applications.')]
    [System.String] $Workload

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Who the DLP policy applies to.')]
    [MSFT_SCDLPPolicyLocationMember[]] $Inclusions

    [DscProperty()]
    [System.ComponentModel.Description('Exclude security groups, distribution groups, or users from the scope of this DLP policy.')]
    [MSFT_SCDLPPolicyLocationMember[]] $Exclusions
}

class MSFT_SCDLPPolicyLocationMember
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The email address of the user or the display name of the group. For the entire tenant, use All.')]
    [System.String] $Identity

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The type of the member. Use IndividualResource for a user.')]
    [ValidateSet('Group', 'IndividualResource', 'Tenant')]
    [System.String] $Type
}
