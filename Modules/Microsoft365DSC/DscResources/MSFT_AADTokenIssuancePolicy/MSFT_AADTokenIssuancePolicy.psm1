using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADTokenIssuancePolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Display name for this policy. Required.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('Unique identifier for this policy. Read-only.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('Ignore this property. The token-issuance policy can only be applied to service principals and can''t be set globally for the organization.')]
    [System.Nullable[System.Boolean]] $IsOrganizationDefault

    [DscProperty()]
    [System.ComponentModel.Description('A string collection containing a JSON string that defines the rules and settings for this policy. See below for more details about the JSON schema for this property. Required.')]
    [System.String[]] $Definition

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the instance exists, absent ensures it is removed.')]
    [ValidateSet('Absent', 'Present')]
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

    [System.String] $Filter

    [System.Management.Automation.PSCredential] $ApplicationSecret

    [AADTokenIssuancePolicy] Get()
    {
        $instance = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADTokenIssuancePolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Entra ID Token Issuance Policy with Id {$($this.Id)} and DisplayName {$($this.DisplayName)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.DisplayName -ne $this.DisplayName)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                if (-not [System.String]::IsNullOrEmpty($this.Id))
                {
                    $instance = Get-MgBetaPolicyTokenIssuancePolicy -TokenIssuancePolicyId $this.Id -ErrorAction SilentlyContinue
                }

                if ($null -eq $instance)
                {
                    Write-Verbose -Message "Could not find the Entra ID Token Issuance Policy with Id {$($this.Id)}"
                    $instance = Get-MgBetaPolicyTokenIssuancePolicy -Filter "DisplayName eq '$($this.DisplayName -replace "'", "''")'" -ErrorAction SilentlyContinue
                }

                if ($null -eq $instance)
                {
                    Write-Verbose -Message "Could not find the Entra ID Token Issuance Policy with DisplayName {$($this.DisplayName)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            $DefinitionValue = @()
            foreach ($definitionEntry in $instance.Definition)
            {
                $jsonEntry = ConvertFrom-Json $definitionEntry
                $DefinitionValue += ConvertTo-Json $jsonEntry -Depth 10 -Compress
            }

            Write-Verbose -Message "Found the Entra ID Token Issuance Policy with DisplayName {$($this.DisplayName)}"
            $results = @{
                DisplayName           = $instance.DisplayName
                Id                    = $instance.Id
                IsOrganizationDefault = $instance.IsOrganizationDefault
                Definition            = $DefinitionValue
                Ensure                = 'Present'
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
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message "Setting configuration of the Entra ID Token Issuance Policy with DisplayName {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()

        $setParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

        # CREATE
        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Entra ID Token Issuance Policy with DisplayName {$($this.DisplayName)}"
            Write-Verbose -Message "Creating new token issuance policy {$($this.DisplayName)} with:`r`n$(ConvertTo-Json $SetParameters -Depth 10)"
            New-MgBetaPolicyTokenIssuancePolicy -BodyParameter $SetParameters
        }
        # UPDATE
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Entra ID Token Issuance Policy with DisplayName {$($this.DisplayName)}"
            # The service accepts IsOrganizationDefault on create but answers an update with
            # Directory_ObjectNotFound, so the value is only ever sent on the create above.
            $setParameters.Remove('IsOrganizationDefault') | Out-Null

            Write-Verbose -Message "Updating token issuance policy {$($this.DisplayName)} with:`r`n$(ConvertTo-Json $SetParameters -Depth 10)"
            $setParameters.Remove('Id') | Out-Null
            Update-MgBetaPolicyTokenIssuancePolicy -TokenIssuancePolicyId $currentInstance.Id -BodyParameter $SetParameters
        }
        # REMOVE
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Entra ID Token Issuance Policy with DisplayName {$($this.DisplayName)}"
            Remove-MgBetaPolicyTokenIssuancePolicy -TokenIssuancePolicyId $currentInstance.Id
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            ExcludedProperties = @('IsOrganizationDefault')
        }
    }

    hidden [System.String] GetWorkload()
    {
        return 'MicrosoftGraph'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-MgBetaPolicyTokenIssuancePolicy -All -Filter $this.Filter -ErrorAction Stop
    }
}
