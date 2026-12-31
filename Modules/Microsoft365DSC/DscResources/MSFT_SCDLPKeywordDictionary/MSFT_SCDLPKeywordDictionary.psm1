using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class SCDLPKeywordDictionary : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The Name parameter specifies a unique name for the DLP keyword dictionary.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('The Description parameter specifies descriptive text for the DLP keyword dictionary.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the terms that are used in the DLP keyword dictionary.')]
    [System.String[]] $Keywords

    [DscProperty()]
    [System.ComponentModel.Description('Accepted values: word, string.')]
    [ValidateSet('string', 'word')]
    [System.String] $MatchStyle

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the dictionary should exist.')]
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

    [System.Management.Automation.PSCredential] $ApplicationSecret

    [SCDLPKeywordDictionary] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [SCDLPKeywordDictionary]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Purview DLP Keyword Dictionary with Name {$($this.Name)}"

        try
        {
            $null = $this.Connect('SecurityComplianceCenter')

            Confirm-M365DSCDependencies

            $this.AddTelemetry('Get')

            $nullResult = $this.GetBoundParameters()
            $nullResult.Ensure = 'Absent'

            if (-not $this.ExportedInstance -or $this.ExportedInstance.Name -ne $this.Name)
            {
                $getValue = $null
                if (-not [System.String]::IsNullOrEmpty($this.Name))
                {
                    $getValue = Invoke-M365DSCCommand -ScriptBlock { Get-DlpKeywordDictionary -Name $this.Name -ErrorAction Stop } -SuppressNotFoundError
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            if ($null -eq $getValue)
            {
                Write-Verbose -Message "Could not find the Purview DLP Keyword Dictionary with Name {$($this.Name)}"
                return $this.AsResult($nullResult)
            }

            Write-Verbose -Message "Found the Purview DLP Keyword Dictionary with Name {$($this.Name)}"

            $result = @{
                Description = $getValue.Description
                Keywords    = $getValue.KeywordDictionary.Split("`n", [System.StringSplitOptions]::RemoveEmptyEntries)
                MatchStyle  = $getValue.MatchStyle
                Name        = $getValue.Name
                Ensure      = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Purview DLP Keyword Dictionary with Name {$($this.Name)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('SecurityComplianceCenter')

            $currentInstance = $this.Get().ToHashtable()

            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
            if ($boundParameters.ContainsKey('Keywords'))
            {
                $boundParameters.Remove('Keywords') | Out-Null
                $boundParameters.Add('FileData', [System.Text.Encoding]::UTF8.GetBytes($this.Keywords -join "`r`n"))
            }

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the Purview DLP Keyword Dictionary with Name {$($this.Name)}"

                New-DlpKeywordDictionary @boundParameters -ErrorAction Stop | Out-Null
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating the Purview DLP Keyword Dictionary with Name {$($this.Name)}"

                $boundParameters.Remove('Name') | Out-Null

                Set-DlpKeywordDictionary -Identity $this.Name @boundParameters -ErrorAction Stop | Out-Null
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing the Purview DLP Keyword Dictionary with Name {$($this.Name)}"

                Remove-DlpKeywordDictionary -Identity $this.Name -Confirm:$false -ErrorAction Stop | Out-Null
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

    hidden [System.String] GetWorkload()
    {
        return 'SecurityComplianceCenter'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-DlpKeywordDictionary `
            -ErrorAction Stop
    }
}
