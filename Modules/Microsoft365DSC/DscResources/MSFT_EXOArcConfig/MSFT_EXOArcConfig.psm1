using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class EXOArcConfig : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Only valid value is ''Yes''.')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('The domain names of the ARC sealers.')]
    [System.String[]] $ArcTrustedSealers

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

    [EXOArcConfig] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [EXOArcConfig]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Exchange Online Arc Config'

        try
        {
            if (-not $this.ExportedInstance)
            {
                $null = $this.Connect('ExchangeOnline')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = @{
                    IsSingleInstance = 'Yes'
                }

                $ArcConfigSettings = Invoke-M365DSCCommand -ScriptBlock { Get-ArcConfig -ErrorAction Stop } -SuppressNotFoundError
                if ($null -eq $ArcConfigSettings)
                {
                    Write-Verbose -Message 'Could not find the Exchange Online Arc Config'
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $ArcConfigSettings = $this.ExportedInstance
            }

            Write-Verbose -Message 'Found the Exchange Online Arc Config'

            $arcTrustedSealersValue = @()
            if (-not [System.String]::IsNullOrEmpty($ArcConfigSettings.ArcTrustedSealers))
            {
                $arcTrustedSealersValue = $ArcConfigSettings.ArcTrustedSealers -split ','
            }

            $result = @{
                IsSingleInstance  = 'Yes'
                ArcTrustedSealers = $arcTrustedSealersValue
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

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')
        Write-Verbose -Message 'Setting configuration of the Exchange Online Arc Config'

        $null = $this.Connect('ExchangeOnline')

        $ArcConfigParams = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
        $ArcConfigParams.Remove('IsSingleInstance') | Out-Null

        if ([System.String]::IsNullOrEmpty($this.ArcTrustedSealers -join ''))
        {
            Write-Warning -Message 'The setting ArcTrustedSealers was not updated. Exchange Online does not accept an empty list for it.'
        }
        else
        {
            Write-Verbose -Message "Setting Arc Config with values: $(Convert-M365DscHashtableToString -Hashtable $ArcConfigParams)"
            Set-ArcConfig -Identity Default @ArcConfigParams

            Write-Verbose -Message 'Arc Config updated successfully'
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            ReportPostProcessing = $true
            PostProcessing       = {
                param($DesiredValues, $CurrentValues, $ValuesToCheck, $PostProcessingArgs)

                # An empty text in the list equals an empty list
                foreach ($values in @($DesiredValues, $CurrentValues))
                {
                    if ($values.ContainsKey('ArcTrustedSealers'))
                    {
                        $values.ArcTrustedSealers = @($values.ArcTrustedSealers | Where-Object -FilterScript { -not [System.String]::IsNullOrEmpty($_) })
                    }
                }

                return [System.Tuple[Hashtable, Hashtable, Hashtable]]::new($DesiredValues, $CurrentValues, $ValuesToCheck)
            }
        }
    }

    hidden [System.String] GetWorkload()
    {
        return 'ExchangeOnline'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-ArcConfig -ErrorAction Stop
    }
}
