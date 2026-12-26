using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class IntuneDeviceCategory : M365DSCIntuneResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Display name of the device category.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('Description of the device category.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('Optional role scope tags for the device category.')]
    [System.String[]] $RoleScopeTagIds

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the category exists, absent ensures it is removed.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the Intune Admin')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory tenant used for authentication.')]
    [System.String] $TenantId

    [DscProperty()]
    [System.ComponentModel.Description('Secret of the Azure Active Directory tenant used for authentication.')]
    [System.Management.Automation.PSCredential] $ApplicationSecret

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

    [System.String] $Filter

    [IntuneDeviceCategory] Get()
    {
        $Identity = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [IntuneDeviceCategory]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Intune Device Category with DisplayName {$($this.DisplayName)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.DisplayName -ne $this.DisplayName)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $category = Get-MgBetaDeviceManagementDeviceCategory -Filter "DisplayName eq '$($this.DisplayName -replace "'", "''")'" -All
                if ($null -eq $category)
                {
                    Write-Verbose -Message "Could not find the Intune Device Category with DisplayName {$($this.DisplayName)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $category = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Intune Device Category with DisplayName {$($this.DisplayName)}"
            $result = @{
                DisplayName     = $category.DisplayName
                Description     = $category.Description
                RoleScopeTagIds = Resolve-M365DSCIntuneRoleScopeTagNames -CurrentValues $category.RoleScopeTagIds -DesiredValues $this.RoleScopeTagIds
                Ensure          = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Intune Device Category with DisplayName {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentCategory = $this.Get().ToHashtable()

        $resolvedRoleScopeTagIds = $this.RoleScopeTagIds
        if ($null -ne $resolvedRoleScopeTagIds)
        {
            $resolvedRoleScopeTagIds = Resolve-M365DSCIntuneRoleScopeTagIds -RoleScopeTagIds $resolvedRoleScopeTagIds
        }

        if ($this.Ensure -eq 'Present' -and $currentCategory.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Intune Device Category with DisplayName {$($this.DisplayName)}"
            $createParameters = @{
                DisplayName = $this.DisplayName
            }
            if ($null -ne $this.Description)
            {
                $createParameters.Description = $this.Description
            }
            if ($null -ne $resolvedRoleScopeTagIds)
            {
                $createParameters.RoleScopeTagIds = $resolvedRoleScopeTagIds
            }
            New-MgBetaDeviceManagementDeviceCategory -BodyParameter $createParameters
        }
        elseif ($this.Ensure -eq 'Present' -and $currentCategory.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Intune Device Category with DisplayName {$($this.DisplayName)}"
            $category = Get-MgBetaDeviceManagementDeviceCategory -All -Filter "DisplayName eq '$($this.DisplayName -replace "'", "''")'"
            $updateParameters = @{
                DisplayName = $this.DisplayName
            }
            if ($null -ne $this.Description)
            {
                $updateParameters.Description = $this.Description
            }
            if ($null -ne $resolvedRoleScopeTagIds)
            {
                $updateParameters.RoleScopeTagIds = $resolvedRoleScopeTagIds
            }
            Update-MgBetaDeviceManagementDeviceCategory -DeviceCategoryId $category.id -BodyParameter $updateParameters
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentCategory.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Intune Device Category with DisplayName {$($this.DisplayName)}"
            $category = Get-MgBetaDeviceManagementDeviceCategory -All -Filter "DisplayName eq '$($this.DisplayName -replace "'", "''")'"
            Remove-MgBetaDeviceManagementDeviceCategory -DeviceCategoryId $category.id
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-MgBetaDeviceManagementDeviceCategory -All -Filter $this.Filter -ErrorAction Stop
    }
}
