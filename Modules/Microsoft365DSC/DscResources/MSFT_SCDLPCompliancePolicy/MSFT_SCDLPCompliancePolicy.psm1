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
    [System.ComponentModel.Description('Priority for the Policy.')]
    [System.Nullable[System.UInt32]] $Priority

    [DscProperty()]
    [System.ComponentModel.Description('The SharePointLocation parameter specifies the SharePoint Online sites to include. You identify the site by its URL value, or you can use the value All to include all sites.')]
    [System.String[]] $SharePointLocation

    [DscProperty()]
    [System.ComponentModel.Description('This parameter specifies the SharePoint Online sites to exclude when you use the value All for the SharePointLocation parameter. You identify the site by its URL value.')]
    [System.String[]] $SharePointLocationException

    [DscProperty()]
    [System.ComponentModel.Description('Teams locations to include')]
    [System.String[]] $TeamsLocation

    [DscProperty()]
    [System.ComponentModel.Description('Teams locations to exclude.')]
    [System.String[]] $TeamsLocationException

    [DscProperty()]
    [System.ComponentModel.Description('The EnforcementPlanes parameter defines the layer where policy actions are run. Browser is for use with policies applied to unmanaged cloud apps in Edge for Business. Application is for use with policies applied to Entra-registered enterprise applications in the organization. Microsoft 365 Copilot only supports CopilotExperiences.')]
    [ValidateSet('Application', 'Browser', 'CopilotExperiences', 'Network')]
    [System.String[]] $EnforcementPlanes

    [DscProperty()]
    [System.ComponentModel.Description('The Locations parameter specifies to whom, what, and where the DLP policy applies.')]
    [MSFT_SCDLPPolicyLocation[]] $Locations

    [DscProperty()]
    [System.ComponentModel.Description('Specify if this policy should exist or not.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the Exchange Global Admin')]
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

            $result = @{
                Ensure                                = 'Present'
                Name                                  = $PolicyObject.Name
                Comment                               = $PolicyObject.Comment
                DisplayName                           = $PolicyObject.DisplayName
                EndpointDlpLocation                   = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.EndpointDlpLocation.Name -ElementType ([System.String])
                EndpointDlpLocationException          = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.EndpointDlpLocationException.Name -ElementType ([System.String])
                ExchangeLocation                      = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.ExchangeLocation.Name -ElementType ([System.String])
                ExchangeSenderMemberOf                = $this.GetMemberValues($PolicyObject.ExchangeSenderMemberOf, 'PrimarySmtpAddress')
                ExchangeSenderMemberOfException       = $this.GetMemberValues($PolicyObject.ExchangeSenderMemberOfException, 'PrimarySmtpAddress')
                Mode                                  = $PolicyObject.Mode
                OneDriveLocation                      = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.OneDriveLocation.Name -ElementType ([System.String])
                OneDriveLocationException             = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.OneDriveLocationException.Name -ElementType ([System.String])
                OneDriveSharedBy                      = $this.GetMemberValues($PolicyObject.OneDriveSharedBy, 'PrimarySmtpAddress')
                OneDriveSharedByMemberOf              = $this.GetMemberValues($PolicyObject.OneDriveSharedByMemberOf, 'DisplayName')
                ExceptIfOneDriveSharedBy              = $this.GetMemberValues($PolicyObject.ExceptIfOneDriveSharedBy, 'PrimarySmtpAddress')
                ExceptIfOneDriveSharedByMemberOf      = $this.GetMemberValues($PolicyObject.ExceptIfOneDriveSharedByMemberOf, 'DisplayName')
                OnPremisesScannerDlpLocation          = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.OnPremisesScannerDlpLocation.Name -ElementType ([System.String])
                OnPremisesScannerDlpLocationException = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.OnPremisesScannerDlpLocationException.Name -ElementType ([System.String])
                PowerBIDlpLocation                    = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.PowerBIDlpLocation.Name -ElementType ([System.String])
                PowerBIDlpLocationException           = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.PowerBIDlpLocationException.Name -ElementType ([System.String])
                Priority                              = $PolicyObject.Priority
                SharePointLocation                    = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.SharePointLocation.Name -ElementType ([System.String])
                SharePointLocationException           = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.SharePointLocationException.Name -ElementType ([System.String])
                TeamsLocation                         = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.TeamsLocation.Name -ElementType ([System.String])
                TeamsLocationException                = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.TeamsLocationException.Name -ElementType ([System.String])
                ThirdPartyAppDlpLocation              = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.ThirdPartyAppDlpLocation.Name -ElementType ([System.String])
                ThirdPartyAppDlpLocationException     = Get-M365DSCArrayFromProperty -PropertyValue $PolicyObject.ThirdPartyAppDlpLocationException.Name -ElementType ([System.String])
                EnforcementPlanes                     = $PolicyObject.EnforcementPlanes
                Locations                             = $this.ConvertFromPolicyLocations($PolicyObject.Locations)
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
                $groupObject = Get-MgGroup -Filter "displayName eq '$($group -replace "'", "''")'" -Property Id -ErrorAction Stop
                if ($null -eq $groupObject)
                {
                    throw "Failed to find group with display name '$group' to add to $propertyName. Ensure the group exists and the display name is correct."
                }
                $groupIds += $groupObject.Id
            }
            $boundParameters[$propertyName] = $groupIds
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
            $boundParameters.Locations = $this.ConvertToPolicyLocations($CurrentPolicy)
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

    [string] Export()
    {
        if ($this.RequiresPowerShellCore())
        {
            return [string] $this.InvokeInPowerShellCore('Export')
        }

        $ConnectionMode = $this.Connect('SecurityComplianceCenter')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            [array] $policies = Get-DLPCompliancePolicy -ErrorAction Stop | Where-Object -FilterScript { $_.Mode -ne 'PendingDeletion' }

            $i = 1
            $dscContent = [System.Text.StringBuilder]::new()
            if ($policies.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }
            foreach ($policy in $policies)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                Write-M365DSCHost -Message "    |---[$i/$($policies.Count)] $($policy.Name)" -DeferWrite
                $this.ExportedInstance = $policy
                $Results = $this.GetForExport(@{ Name = $policy.Name })
                $complexProperties = $this.ConvertComplexProperties($Results, $true)
                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -NoEscape $complexProperties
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

    hidden [System.Object[]] ConvertFromPolicyLocations([System.String] $PolicyLocations)
    {
        if ([System.String]::IsNullOrEmpty($PolicyLocations))
        {
            return $null
        }

        $values = @()
        foreach ($policyLocation in ($PolicyLocations | ConvertFrom-Json))
        {
            $value = @{
                Workload = $policyLocation.Workload
                Location = $policyLocation.Location
            }
            foreach ($scope in @('Inclusions', 'Exclusions'))
            {
                $members = @()
                foreach ($member in $policyLocation.$scope)
                {
                    $identity = $member.Name
                    if ($member.Type -eq 'Group')
                    {
                        $identity = $member.DisplayName
                    }
                    $members += @{
                        Type     = $member.Type
                        Identity = $identity
                    }
                }
                $value.Add($scope, $members)
            }
            $values += $value
        }

        return $values
    }

    hidden [System.String] ConvertToPolicyLocations([System.Collections.Hashtable] $CurrentPolicy)
    {
        $values = @()
        foreach ($policyLocation in $this.Locations)
        {
            $value = @{
                Workload = $policyLocation.Workload
                Location = $policyLocation.Location
            }

            if ($CurrentPolicy.Ensure -eq 'Absent')
            {
                $value.Add('Inclusions', @($this.ResolveLocationMembers($policyLocation.Inclusions)))
                if ($policyLocation.Exclusions.Length -gt 0)
                {
                    $value.Add('Exclusions', @($this.ResolveLocationMembers($policyLocation.Exclusions)))
                }
                $values += $value
                continue
            }

            $currentLocation = $CurrentPolicy.Locations | Where-Object -Property Location -EQ $policyLocation.Location
            foreach ($scope in @('Inclusions', 'Exclusions'))
            {
                $desiredKeys = @()
                foreach ($member in $policyLocation.$scope)
                {
                    $desiredKeys += "$($member.Type)|$($member.Identity)"
                }
                $toRemove = $currentLocation.$scope | Where-Object -FilterScript { "$($_.Type)|$($_.Identity)" -notin $desiredKeys }
                if ($policyLocation.$scope.Length -gt 0)
                {
                    $value.Add("Add$scope", @($this.ResolveLocationMembers($policyLocation.$scope)))
                }
                if ($null -ne $toRemove -and $null -ne $policyLocation.$scope)
                {
                    $value.Add("Remove$scope", @($this.ResolveLocationMembers($toRemove)))
                }
            }
            $values += $value
        }

        return ConvertTo-Json -InputObject $values -Depth 5 -Compress
    }

    hidden [System.Object[]] ResolveLocationMembers([System.Object[]] $Members)
    {
        $values = @()
        foreach ($member in $Members)
        {
            $identity = $member.Identity
            if ($member.Type -eq 'Group')
            {
                $identity = (Get-MgGroup -Filter "displayName eq '$($member.Identity -replace "'", "''")'" -Property Id -ErrorAction Stop).Id
                if ($null -eq $identity)
                {
                    throw "Failed to find group with display name '$($member.Identity)' to add to Locations. Ensure the group exists and the display name is correct."
                }
            }
            $values += @{
                Type     = $member.Type
                Identity = $identity
            }
        }

        return $values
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
    [System.ComponentModel.Description('Where the DLP policy applies. For Microsoft 365 Copilot, use the value Copilot.M365.')]
    [System.String] $Location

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
