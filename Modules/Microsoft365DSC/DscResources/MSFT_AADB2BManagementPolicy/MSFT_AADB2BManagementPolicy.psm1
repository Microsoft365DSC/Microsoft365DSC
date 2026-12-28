using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADB2BManagementPolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Only valid value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('A string collection containing a JSON string that defines the rules and settings for a policy. The syntax for the definition differs for each derived policy type. Required.')]
    [System.String[]] $Definition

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

    [AADB2BManagementPolicy] Get()
    {
        $DisplayName = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADB2BManagementPolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Entra ID B2B Management Policy'

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.DisplayName -ne $DisplayName)
            {

                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $getValue = Get-MgBetaPolicyB2BManagementPolicy `
                    -Filter "DisplayName eq 'B2BManagementPolicy'" `
                    -ErrorAction SilentlyContinue
                #endregion
                if ($null -eq $getValue)
                {
                    throw 'Could not find the Azure AD B2B Management Policy.'
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }
            Write-Verbose -Message 'Found the Entra ID B2B Management Policy'

            $results = @{
                #region resource generator code
                Definition       = $getValue.Definition
                IsSingleInstance = 'Yes'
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
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message 'Setting configuration of the Entra ID B2B Management Policy'

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()
        $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

        Write-Verbose -Message "Updating the Azure AD B2B Management Policy with Id {$($currentInstance.Id)}"

        $updateParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters
        $updateParameters.Remove('IsSingleInstance') | Out-Null

        $currentInstance = Get-MgBetaPolicyB2BManagementPolicy -Filter "DisplayName eq 'B2BManagementPolicy'"

        if ($null -eq $currentInstance)
        {
            Write-Verbose -Message "No existing Azure AD B2B Management Policy found, creating new policy with DisplayName 'B2BManagementPolicy'"
            $createParameters = $updateParameters
            $createParameters.Add('displayName', 'B2BManagementPolicy')
            $null = New-MgBetaPolicyB2BManagementPolicy -BodyParameter $createParameters
        }
        else
        {
            #region resource generator code
            Update-MgBetaPolicyB2BManagementPolicy `
                -B2BManagementPolicyId $currentInstance.Id `
                -BodyParameter $updateParameters
            #endregion
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'MicrosoftGraph'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-MgBetaPolicyB2BManagementPolicy `
            -Filter "DisplayName eq 'B2BManagementPolicy'" `
            -All `
            -ErrorAction Stop
    }
}
