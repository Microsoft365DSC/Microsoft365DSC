using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class AADAuthenticationStrengthPolicy : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The name of the policy.')]
    [ValidateLength(1, 30)]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('A description of the policy.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier of the policy.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('The authentication method combinations allowed by this authentication strength policy.')]
    [System.String[]] $AllowedCombinations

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

    [AADAuthenticationStrengthPolicy] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [AADAuthenticationStrengthPolicy]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Entra ID Authentication Strength Policy with DisplayName {$($this.DisplayName)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.DisplayName -ne $this.ExportedInstance.DisplayName)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $getValue = $null

                if (-not [System.String]::IsNullOrEmpty($this.Id))
                {
                    $getValue = Get-MgBetaPolicyAuthenticationStrengthPolicy -AuthenticationStrengthPolicyId $this.Id -ErrorAction 'SilentlyContinue'
                }

                if ($null -eq $getValue)
                {
                    $getValue = Get-MgBetaPolicyAuthenticationStrengthPolicy | Where-Object -FilterScript { $_.DisplayName -eq $this.DisplayName } -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Entra ID Authentication Strength Policy with DisplayName {$($this.DisplayName)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }
            Write-Verbose -Message "Found the Entra ID Authentication Strength Policy with DisplayName {$($this.DisplayName)}"
            $results = @{
                Description         = $getValue.Description
                DisplayName         = $getValue.DisplayName
                Id                  = $getValue.Id
                AllowedCombinations = $getValue.allowedCombinations
                Ensure              = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Entra ID Authentication Strength Policy with DisplayName {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()
        $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Entra ID Authentication Strength Policy with DisplayName {$($this.DisplayName)}"
            $createParameters = $boundParameters
            $createParameters.Remove('Id') | Out-Null
            New-MgBetaPolicyAuthenticationStrengthPolicy -BodyParameter $createParameters | Out-Null
        }
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Entra ID Authentication Strength Policy with DisplayName {$($this.DisplayName)}"
            $updateParameters = $boundParameters
            $updateParameters.Remove('Id') | Out-Null
            $combinations = $updateParameters.AllowedCombinations
            $updateParameters.Remove('AllowedCombinations') | Out-Null

            # Need to retrieve the policy to make sure we are not trying to update a builtIn one.
            $policyObject = Get-MgBetaPolicyAuthenticationStrengthPolicy -AuthenticationStrengthPolicyId $currentInstance.Id
            if ($policyObject.PolicyType -eq 'builtIn')
            {
                throw "Authentication Strength Policy {$($this.DisplayName)} is a built-in and cannot be updated."
            }
            else
            {
                Update-MgBetaPolicyAuthenticationStrengthPolicy -AuthenticationStrengthPolicyId $currentInstance.Id -BodyParameter $updateParameters

                Write-Verbose -Message "Updating the Azure AD Authentication Strength Policy allowed combination with DisplayName {$($this.DisplayName)}"
                Update-MgBetaPolicyAuthenticationStrengthPolicyAllowedCombination -AuthenticationStrengthPolicyId $currentInstance.Id `
                    -AllowedCombinations $combinations
            }
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Entra ID Authentication Strength Policy with Id {$($currentInstance.Id)} and DisplayName {$($this.DisplayName)}"
            Remove-MgBetaPolicyAuthenticationStrengthPolicy -AuthenticationStrengthPolicyId $currentInstance.Id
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
        return Get-MgBetaPolicyAuthenticationStrengthPolicy `
            -All `
            -Filter $this.GetMergedFilter("policyType ne 'builtIn'") `
            -NoPageSize `
            -ErrorAction Stop
    }
}
