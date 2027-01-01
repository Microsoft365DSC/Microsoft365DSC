using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class SPOApp : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The name of the App.')]
    [System.String] $Identity

    [DscProperty(Key)]
    [System.ComponentModel.Description('The path the the app package on disk.')]
    [System.String] $Path

    [DscProperty()]
    [System.ComponentModel.Description('This will deploy/trust an app into the app catalog.')]
    [System.Nullable[System.Boolean]] $Publish

    [DscProperty()]
    [System.ComponentModel.Description('Overwrites the existing app package if it already exists.')]
    [System.Nullable[System.Boolean]] $Overwrite

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the site collection exists, absent ensures it is removed')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the account to authenticate with.')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Secret of the Entra ID application to authenticate with.')]
    [System.Management.Automation.PSCredential] $ApplicationSecret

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

    [SPOApp] Get()
    {
        $nullReturn = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [SPOApp]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the SharePoint Online App with Identity {$($this.Identity)} and Path {$($this.Path)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Title -ne $this.Identity)
            {
                $null = $this.Connect('PnP')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullReturn = $this.GetBoundParameters()
                $nullReturn.Ensure = 'Absent'

                $app = Invoke-M365DSCCommand -ScriptBlock { Get-PnPApp -Identity $this.Identity -ErrorAction Stop } -SuppressNotFoundError
            }
            else
            {
                $app = $this.ExportedInstance
            }

            if ($null -eq $app)
            {
                Write-Verbose -Message "Could not find the SharePoint Online App with Identity {$($this.Identity)} and Path {$($this.Path)}"
                return $this.AsResult($nullReturn)
            }

            Write-Verbose -Message "Found the SharePoint Online App with Identity {$($this.Identity)} and Path {$($this.Path)}"
            $result = @{
                Identity  = $app.Title
                Path      = $this.Path
                Publish   = $app.Deployed
                Overwrite = $this.Overwrite
                Ensure    = 'Present'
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

        Write-Verbose -Message "Setting configuration of the SharePoint Online App with Identity {$($this.Identity)} and Path {$($this.Path)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentApp = $this.Get().ToHashtable()

        if ($this.Ensure -eq 'Present' -and $currentApp.Ensure -eq 'Present' -and $this.Overwrite -eq $false)
        {
            throw "The app already exists in the Catalog. To overwrite it, please make sure you set the Overwrite property to 'true'."
        }
        elseif ($this.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Adding app instance $($this.Identity)"
            Add-PnPApp -Path $this.Path -Overwrite:$true -Force
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentApp.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the SharePoint Online App with Identity {$($this.Identity)} and Path {$($this.Path)}"
            Remove-PnPApp -Identity $this.Identity -Force
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [string] Export()
    {
        $dscContent = $null
        if ($this.RequiresPowerShellCore())
        {
            return [string] $this.InvokeInPowerShellCore('Export')
        }

        try
        {
            $ConnectionMode = $this.Connect('PnP')

            #Ensure the proper dependencies are installed in the current environment.
            Confirm-M365DSCDependencies

            #region Telemetry
            $this.AddTelemetry('Export')
            #endregion

            $dscContent = [System.Text.StringBuilder]::new()
            $tenantAppCatalogUrl = Get-PnPTenantAppCatalogUrl -ErrorAction Stop

            if (-not [string]::IsNullOrEmpty($tenantAppCatalogUrl))
            {
                $ConnectionMode = $this.Connect('PnP', $tenantAppCatalogUrl)

                $authenticationParameters = Get-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
                [array]$filesToDownload = Get-AllSPOPackages @authenticationParameters
                $tenantAppCatalogPath = $tenantAppCatalogUrl.Replace('https://', '')
                $tenantAppCatalogPath = $tenantAppCatalogPath.Replace($tenantAppCatalogPath.Split('/')[0], '')

                $i = 1

                if ($filesToDownload.Count -eq 0)
                {
                    Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                }
                else
                {
                    Write-M365DSCHost -Message "`r`n" -DeferWrite
                }
                foreach ($file in $filesToDownload)
                {
                    $displayName = $file.Name
                    if ($file.IsStoreApp)
                    {
                        $displayName = $file.Title
                    }
                    Write-M365DSCHost -Message "    |---[$i/$($filesToDownload.Count)] $displayName" -DeferWrite

                    if ($file.IsStoreApp)
                    {
                        $identityValue = $file.Title
                        $app = Invoke-M365DSCCommand -ScriptBlock { Get-PnPApp -Identity $identityValue -ErrorAction Stop } -SuppressNotFoundError
                    }
                    else
                    {
                        $identityValue = $file.Name.ToLower().Replace('.app', '').Replace('.sppkg', '')
                        $app = Invoke-M365DSCCommand -ScriptBlock { Get-PnPApp -Identity $identityValue -ErrorAction Stop } -SuppressNotFoundError

                        if ($null -eq $app)
                        {
                            $identityValue = $file.Title
                            $app = Invoke-M365DSCCommand -ScriptBlock { Get-PnPApp -Identity $file.Title -ErrorAction Stop } -SuppressNotFoundError
                        }
                    }
                    if ($null -ne $app)
                    {
                        $Params = @{
                            Identity = $identityValue
                            Path     = ''
                        }
                        if (-not $file.IsStoreApp)
                        {
                            $Params.Path = ("`$PSScriptRoot\" + $file.Name)
                        }

                        $this.ExportedInstance = $app
                        $Results = $this.GetForExport($Params)
                        $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                            -ConnectionMode $ConnectionMode `
                            -ModulePath $this.GetModulePath() `
                            -Results $Results `
                            -Credential $this.Credential
                        [void]$dscContent.Append($currentDSCBlock)
                        Save-M365DSCPartialExport -Content $currentDSCBlock `
                            -FileName $Global:PartialExportFileName
                    }
                    $i++
                    Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                }

                foreach ($file in $filesToDownload)
                {
                    if ($file.IsStoreApp)
                    {
                        continue
                    }
                    $appInstanceUrl = $tenantAppCatalogPath + '/AppCatalog/' + $file.Name
                    $appFileName = $appInstanceUrl.Split('/')[$appInstanceUrl.Split('/').Length - 1]
                    Get-PnPFile -Url $appInstanceUrl -Path $env:TEMP -Filename $appFileName -AsFile -Force | Out-Null
                }
            }
            else
            {
                Write-Verbose -Message '    * App Catalog is not configured on tenant. Cannot extract information about SharePoint apps.'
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

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            ExcludedProperties = @('Path', 'Publish', 'Overwrite')
        }
    }
}
