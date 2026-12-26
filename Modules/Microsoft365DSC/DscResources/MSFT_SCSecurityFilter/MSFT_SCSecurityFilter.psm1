using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class SCSecurityFilter : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The FilterName parameter specifies the name of the compliance security filter that you want to view. If the value contains spaces, enclose the value in quotation marks (\')]
    [System.String] $FilterName

    [DscProperty()]
    [System.ComponentModel.Description('The Action parameter filters the results by the type of search action that a filter is applied to. ')]
    [ValidateSet('Export', 'Preview', 'Purge', 'Search', 'All')]
    [System.String] $Action

    [DscProperty()]
    [System.ComponentModel.Description('The User parameter filters the results by the user who gets a filter applied to their searches. Acceptable values are : The alias or email address of a user, All or The name of a role group')]
    [System.String[]] $Users

    [DscProperty()]
    [System.ComponentModel.Description('The Description parameter specifies a description for the compliance security filter. The maximum length is 256 characters. If the value contains spaces, enclose the value in quotation marks (\')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('The Filters parameter specifies the search criteria for the compliance security filter. The filters are applied to the users specified by the Users parameter. You can create three different types of filters: Mailbox filter, Mailbox content filter or Site and site content filter')]
    [System.String[]] $Filters

    [DscProperty()]
    [System.ComponentModel.Description('The Region parameter specifies the satellite location for multi-geo tenants to conduct eDiscovery searches in.')]
    [ValidateSet('APC', 'AUS', 'CAN', 'EUR', 'FRA', 'GBR', 'IND', 'JPN', 'LAM', 'NAM', '')]
    [System.String] $Region

    [DscProperty()]
    [System.ComponentModel.Description('Specify if this label policy should exist or not.')]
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
    [System.ComponentModel.Description('Path to certificate used in service principal usually a PFX file.')]
    [System.String] $CertificatePath

    [DscProperty()]
    [System.ComponentModel.Description('Username can be made up to anything but password will be used for CertificatePassword')]
    [System.Management.Automation.PSCredential] $CertificatePassword

    [DscProperty()]
    [System.ComponentModel.Description('Managed ID being used for authentication.')]
    [System.Nullable[System.Boolean]] $ManagedIdentity

    [DscProperty()]
    [System.ComponentModel.Description('Access token used for authentication.')]
    [System.String[]] $AccessTokens

    [SCSecurityFilter] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [SCSecurityFilter]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Purview Security Filter with FilterName {$($this.FilterName)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.FilterName -ne $this.FilterName)
            {
                $null = $this.ConnectEDiscovery()

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullReturn = $this.GetBoundParameters()
                $nullReturn.Ensure = 'Absent'

                $secFilter = Invoke-M365DSCCommand -ScriptBlock { Get-ComplianceSecurityFilter -FilterName $this.FilterName -ErrorAction Stop -WarningAction Ignore -Confirm:$false } -SuppressNotFoundError

                if ($null -eq $secFilter)
                {
                    Write-Verbose -Message "Could not find the Purview Security Filter with FilterName {$($this.FilterName)}"
                    return $this.AsResult($nullReturn)
                }
            }
            else
            {
                $secFilter = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Purview Security Filter with FilterName {$($this.FilterName)}"
            $result = $this.MapSecurityFilter($secFilter)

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

        Write-Verbose -Message "Setting configuration of the Purview Security Filter with FilterName {$($this.FilterName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $CurrentFilter = $this.Get().ToHashtable()

        if ($this.Ensure -eq 'Present' -and $CurrentFilter.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Purview Security Filter with FilterName {$($this.FilterName)}"

            $CreationParams = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

            New-ComplianceSecurityFilter @CreationParams -Confirm:$false
        }
        elseif ($this.Ensure -eq 'Present' -and $CurrentFilter.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Purview Security Filter with FilterName {$($this.FilterName)}"

            $SetParams = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

            Set-ComplianceSecurityFilter @SetParams -Confirm:$false
        }
        elseif ($this.Ensure -eq 'Absent' -and $CurrentFilter.Ensure -eq 'Present')
        {
            # If the filter exists and it shouldn't, simply remove it;Need to force deletion
            Write-Verbose -Message "Removing the Purview Security Filter with FilterName {$($this.FilterName)}"

            Remove-ComplianceSecurityFilter -FilterName $this.FilterName -Confirm:$false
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

        $ConnectionMode = $this.ConnectEDiscovery()

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            [array]$securityFilters = Get-ComplianceSecurityFilter -ErrorAction Stop -WarningAction Ignore -Confirm:$false

            $dscContent = [System.Text.StringBuilder]::new()
            $i = 1
            if ($securityFilters.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }
            foreach ($filter in $securityFilters)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                Write-M365DSCHost -Message "    |---[$i/$($securityFilters.Count)] $($filter.FilterName)" -DeferWrite

                $Params = @{
                    FilterName = $filter.FilterName
                }
                $this.ExportedInstance = $filter
                $Results = $this.GetForExport($Params)

                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -RawResults $this.RawExportResults

                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                [void]$dscContent.Append($currentDSCBlock)
                Save-M365DSCPartialExport -Content $currentDSCBlock `
                    -FileName $Global:PartialExportFileName
                $i++
            }
        }
        catch
        {
            $this.LogError($_, 'Error during Export:')

            throw
        }
        return $dscContent.ToString()
    }

    hidden [System.Collections.Hashtable] MapSecurityFilter([System.Object] $Filter)
    {
        $result = @{
            FilterName            = $Filter.FilterName
            Action                = $Filter.Action
            Users                 = $Filter.Users
            Description           = $Filter.Description
            Filters               = $Filter.Filters
            Region                = $Filter.Region
            Ensure                = 'Present'
            Credential            = $this.Credential
            ApplicationId         = $this.ApplicationId
            TenantId              = $this.TenantId
            CertificateThumbprint = $this.CertificateThumbprint
            CertificatePath       = $this.CertificatePath
            CertificatePassword   = $this.CertificatePassword
            ManagedIdentity       = $false
            AccessTokens          = $null
        }
        return $result
    }
}
