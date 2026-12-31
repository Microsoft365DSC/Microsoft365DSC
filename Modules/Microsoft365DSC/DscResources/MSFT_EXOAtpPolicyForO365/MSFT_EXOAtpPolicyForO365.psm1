using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class EXOAtpPolicyForO365 : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Specifies the resource is a single instance, the value must be ''Yes''')]
    [ValidateSet('Yes')]
    [System.String] $IsSingleInstance

    [DscProperty()]
    [System.ComponentModel.Description('The AllowSafeDocsOpen parameter specifies whether users can click through and bypass the Protected View container even when Safe Documents identifies a file as malicious.')]
    [System.Nullable[System.Boolean]] $AllowSafeDocsOpen

    [DscProperty()]
    [System.ComponentModel.Description('The EnableATPForSPOTeamsODB parameter specifies whether ATP is enabled for SharePoint Online, OneDrive for Business and Microsoft Teams. Default is $false.')]
    [System.Nullable[System.Boolean]] $EnableATPForSPOTeamsODB

    [DscProperty()]
    [System.ComponentModel.Description('The EnableSafeDocs parameter specifies whether to enable the Safe Documents feature in the organization. Default is $false.')]
    [System.Nullable[System.Boolean]] $EnableSafeDocs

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

    [EXOAtpPolicyForO365] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [EXOAtpPolicyForO365]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message 'Getting configuration of the Exchange Online ATP Policy for Microsoft 365'

        try
        {
            if (-not $this.ExportedInstance)
            {
                $null = $this.Connect('ExchangeOnline')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullReturn = @{
                    IsSingleInstance = 'Yes'
                }

                $AtpPolicyForO365 = Invoke-M365DSCCommand -ScriptBlock { Get-AtpPolicyForO365 -Identity 'Default' -ErrorAction Stop } -SuppressNotFoundError
                if (-not $AtpPolicyForO365)
                {
                    Write-Verbose -Message 'Could not find the Exchange Online ATP Policy for Microsoft 365'
                    return $this.AsResult($nullReturn)
                }
            }
            else
            {
                $AtpPolicyForO365 = $this.ExportedInstance
            }

            Write-Verbose -Message 'Found the Exchange Online ATP Policy for Microsoft 365'

            $result = @{
                IsSingleInstance        = 'Yes'
                AllowSafeDocsOpen       = $AtpPolicyForO365.AllowSafeDocsOpen
                EnableATPForSPOTeamsODB = $AtpPolicyForO365.EnableATPForSPOTeamsODB
                EnableSafeDocs          = $AtpPolicyForO365.EnableSafeDocs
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

        Write-Verbose -Message 'Setting configuration of the Exchange Online ATP Policy for Microsoft 365'

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $null = $this.Connect('ExchangeOnline')

        $AtpPolicyParams = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
        $AtpPolicyParams.Remove('IsSingleInstance') | Out-Null
        $AtpPolicyParams.Add('Identity', 'Default')
        Write-Verbose -Message "Setting configuration of the EXO AtpPolicyForO365 Default"

        Set-AtpPolicyForO365 @AtpPolicyParams
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [System.String] GetWorkload()
    {
        return 'ExchangeOnline'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        if ($this.SkipMissingCommand('Get-AtpPolicyForO365', 'The current tenant is not registered to allow for ATP Policies'))
        {
            return @()
        }

        return Get-AtpPolicyForO365 -ErrorAction Stop
    }
}
