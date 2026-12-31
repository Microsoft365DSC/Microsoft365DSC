using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class O365BrowserSiteList : M365DSCResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('The description of the site list.')]
    [System.String] $Description

    [DscProperty(Key)]
    [System.ComponentModel.Description('The name of the site list.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('A collection of shared cookies defined for the site list.')]
    [MSFT_MicrosoftGraphBrowserSharedCookie[]] $SharedCookies

    [DscProperty()]
    [System.ComponentModel.Description('A collection of sites defined for the site list.')]
    [MSFT_MicrosoftGraphBrowserSite[]] $Sites

    [DscProperty()]
    [System.ComponentModel.Description('The current status of the site list. Specify published to publish each change with the next revision. Changes stay pending when Status is not specified.')]
    [ValidateSet('published')]
    [System.String] $Status

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the list should exist.')]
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

    [O365BrowserSiteList] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [O365BrowserSiteList]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the O365 Browser Site List with Id {$($this.Id)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Id -ne $this.Id)
            {
                $null = $this.Connect('MicrosoftGraph')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'

                $getValue = $null
                if (-not [System.String]::IsNullOrEmpty($this.Id))
                {
                    $getValue = Get-MgBetaAdminEdgeInternetExplorerModeSiteList -BrowserSiteListId $this.Id `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue -and -not [System.String]::IsNullOrEmpty($this.DisplayName))
                {
                    $getValue = Get-MgBetaAdminEdgeInternetExplorerModeSiteList `
                        -Filter "displayName eq '$($this.DisplayName -replace "'", "''")'" `
                        -ErrorAction SilentlyContinue | Select-Object -First 1
                }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the O365 Browser Site List with Id {$($this.Id)}"
                    return $this.AsResult($nullResult)
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the O365 Browser Site List with Id {$($this.Id)}"

            $sharedCookiesValue = $this.GetSharedCookies($getValue.Id)
            $sitesValue = Get-MgBetaAdminEdgeInternetExplorerModeSiteListSite -BrowserSiteListId $getValue.Id -All -ErrorAction Stop
            $activeItems = @{
                SharedCookies = $sharedCookiesValue | Where-Object -Property status -NE 'pendingDelete'
                Sites         = $sitesValue | Where-Object -Property status -NE 'pendingDelete'
            }

            # The site list keeps the status published while a removed site is still pending.
            $pendingEntries = @($sitesValue) + @($sharedCookiesValue) | Where-Object -Property status -Like 'pending*'
            $statusValue = $null
            if ($getValue.Status -eq 'published' -and $null -eq $pendingEntries)
            {
                $statusValue = 'published'
            }

            $result = @{
                Description   = $getValue.Description
                DisplayName   = $getValue.DisplayName
                Id            = $getValue.Id
                SharedCookies = $this.GetComplexValue($activeItems, 'SharedCookies')
                Sites         = $this.GetComplexValue($activeItems, 'Sites')
                Status        = $statusValue
                Ensure        = 'Present'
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

        Write-Verbose -Message "Setting configuration of the O365 Browser Site List with Id {$($this.Id)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $currentInstance = $this.Get().ToHashtable()

            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

            $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters
            $boundParameters.Remove('Id') | Out-Null
            $siteListId = $currentInstance.Id

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the O365 Browser Site List with Id {$($this.Id)}"

                $createParameters = @{
                    displayName = $this.DisplayName
                    description = "$($this.Description)"
                }

                $siteListId = (New-MgBetaAdminEdgeInternetExplorerModeSiteList -BodyParameter $createParameters).Id
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating the O365 Browser Site List with Id {$($this.Id)}"

                $updateParameters = @{
                    displayName = $this.DisplayName
                }
                if ($boundParameters.ContainsKey('Description'))
                {
                    $updateParameters.description = $this.Description
                }

                Update-MgBetaAdminEdgeInternetExplorerModeSiteList -BrowserSiteListId $currentInstance.Id -BodyParameter $updateParameters | Out-Null
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing the O365 Browser Site List with Id {$($this.Id)}"

                Remove-MgBetaAdminEdgeInternetExplorerModeSiteList -BrowserSiteListId $currentInstance.Id | Out-Null
            }

            if ($this.Ensure -eq 'Present')
            {
                if ($null -ne $this.Sites)
                {
                    $currentSites = Get-MgBetaAdminEdgeInternetExplorerModeSiteListSite -BrowserSiteListId $siteListId -All -ErrorAction Stop
                    foreach ($currentSite in $currentSites)
                    {
                        if ($currentSite.status -ne 'pendingDelete' -and $currentSite.webUrl -notin $this.Sites.WebUrl)
                        {
                            Write-Verbose -Message "Removing site {$($currentSite.webUrl)} from site list {$($this.DisplayName)}"
                            Remove-MgBetaAdminEdgeInternetExplorerModeSiteListSite -BrowserSiteListId $siteListId -BrowserSiteId $currentSite.id | Out-Null
                        }
                    }

                    foreach ($site in $boundParameters.sites)
                    {
                        $currentSite = $currentSites | Where-Object -Property webUrl -EQ $site.webUrl
                        if ($null -eq $currentSite)
                        {
                            Write-Verbose -Message "Creating site {$($site.webUrl)} in site list {$($this.DisplayName)}"
                            New-MgBetaAdminEdgeInternetExplorerModeSiteListSite -BrowserSiteListId $siteListId -BodyParameter $site | Out-Null
                        }
                        elseif ($currentSite.status -eq 'pendingDelete' -or [O365BrowserSiteList]::TestDifferent($site, $currentSite))
                        {
                            Write-Verbose -Message "Updating site {$($site.webUrl)} in site list {$($this.DisplayName)}"
                            Update-MgBetaAdminEdgeInternetExplorerModeSiteListSite -BrowserSiteListId $siteListId -BrowserSiteId $currentSite.id -BodyParameter $site | Out-Null
                        }
                    }
                }

                if ($null -ne $this.SharedCookies)
                {
                    $currentSharedCookies = $this.GetSharedCookies($siteListId)
                    $remainingSharedCookieIds = @()
                    foreach ($sharedCookie in $boundParameters.sharedCookies)
                    {
                        $currentSharedCookie = $currentSharedCookies | Where-Object -FilterScript {
                            $_.displayName -eq $sharedCookie.displayName -and $_.hostOrDomain -eq $sharedCookie.hostOrDomain -and $_.path -eq $sharedCookie.path
                        }
                        if ($null -eq $currentSharedCookie)
                        {
                            Write-Verbose -Message "Creating shared cookie {$($sharedCookie.displayName)} in site list {$($this.DisplayName)}"
                            New-MgBetaAdminEdgeInternetExplorerModeSiteListSharedCookie -BrowserSiteListId $siteListId -BodyParameter $sharedCookie | Out-Null
                            continue
                        }

                        $remainingSharedCookieIds += $currentSharedCookie.id
                        if ($currentSharedCookie.status -eq 'pendingDelete' -or [O365BrowserSiteList]::TestDifferent($sharedCookie, $currentSharedCookie))
                        {
                            Write-Verbose -Message "Updating shared cookie {$($sharedCookie.displayName)} in site list {$($this.DisplayName)}"
                            Update-MgBetaAdminEdgeInternetExplorerModeSiteListSharedCookie -BrowserSiteListId $siteListId -BrowserSharedCookieId $currentSharedCookie.id -BodyParameter $sharedCookie | Out-Null
                        }
                    }

                    foreach ($currentSharedCookie in $currentSharedCookies)
                    {
                        if ($currentSharedCookie.status -ne 'pendingDelete' -and $currentSharedCookie.id -notin $remainingSharedCookieIds)
                        {
                            Write-Verbose -Message "Removing shared cookie {$($currentSharedCookie.displayName)} from site list {$($this.DisplayName)}"
                            Remove-MgBetaAdminEdgeInternetExplorerModeSiteListSharedCookie -BrowserSiteListId $siteListId -BrowserSharedCookieId $currentSharedCookie.id | Out-Null
                        }
                    }
                }

                if ($this.Status -eq 'published')
                {
                    # A new revision must be greater than the published one.
                    $currentRevision = (Get-MgBetaAdminEdgeInternetExplorerModeSiteList -BrowserSiteListId $siteListId -ErrorAction Stop).Revision
                    $nextRevision = "$([System.Int32] "$currentRevision".Split('.')[0] + 1).0"

                    $publishParameters = @{
                        revision = $nextRevision
                    }

                    Write-Verbose -Message "Publishing revision {$nextRevision} of site list {$($this.DisplayName)}"
                    Publish-MgBetaAdminEdgeInternetExplorerModeSiteList -BrowserSiteListId $siteListId -BodyParameter $publishParameters | Out-Null
                }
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
        return 'MicrosoftGraph'
    }

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-MgBetaAdminEdgeInternetExplorerModeSiteList -All -Filter $this.Filter -ErrorAction Stop
    }

    hidden [System.Collections.Hashtable] GetExportKey([System.Object] $Instance)
    {
        return @{
            Id          = $Instance.Id
            DisplayName = $Instance.DisplayName
        }
    }

    # Graph adds a leading dot to the domain of a cookie that is not host-only.
    hidden [System.Object[]] GetSharedCookies([System.String] $SiteListId)
    {
        $currentSharedCookies = Get-MgBetaAdminEdgeInternetExplorerModeSiteListSharedCookie -BrowserSiteListId $SiteListId -All -ErrorAction Stop
        foreach ($sharedCookie in $currentSharedCookies)
        {
            $sharedCookie.hostOrDomain = $sharedCookie.hostOrDomain.TrimStart('.')
        }

        return $currentSharedCookies
    }

    hidden static [System.Boolean] TestDifferent([System.Collections.Hashtable] $Desired, [System.Object] $Current)
    {
        foreach ($key in $Desired.Keys)
        {
            if ($Desired[$key] -cne $Current.$key)
            {
                return $true
            }
        }

        return $false
    }
}

class MSFT_MicrosoftGraphBrowserSharedCookie
{
    [DscProperty()]
    [System.ComponentModel.Description('The comment for the shared cookie.')]
    [System.String] $Comment

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The name of the cookie.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('Controls whether a cookie is a host-only or domain cookie.')]
    [System.Nullable[System.Boolean]] $HostOnly

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The URL of the cookie. Specify a domain without a leading dot.')]
    [System.String] $HostOrDomain

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The path of the cookie.')]
    [System.String] $Path

    [DscProperty()]
    [System.ComponentModel.Description('Specifies how the cookies are shared between Microsoft Edge and Internet Explorer. The possible values are: microsoftEdge, internetExplorer11, both, unknownFutureValue.')]
    [ValidateSet('microsoftEdge', 'internetExplorer11', 'both', 'unknownFutureValue')]
    [System.String] $SourceEnvironment
}

class MSFT_MicrosoftGraphBrowserSite
{
    [DscProperty()]
    [System.ComponentModel.Description('Controls the behavior of redirected sites. If true, indicates that the site will open in Internet Explorer 11 or Microsoft Edge even if the site is navigated to as part of a HTTP or meta refresh redirection chain.')]
    [System.Nullable[System.Boolean]] $AllowRedirect

    [DscProperty()]
    [System.ComponentModel.Description('The comment for the site.')]
    [System.String] $Comment

    [DscProperty()]
    [System.ComponentModel.Description('Controls what compatibility setting is used for specific sites or domains. The possible values are: default, internetExplorer8Enterprise, internetExplorer7Enterprise, internetExplorer11, internetExplorer10, internetExplorer9, internetExplorer8, internetExplorer7, internetExplorer5, unknownFutureValue.')]
    [ValidateSet('default', 'internetExplorer8Enterprise', 'internetExplorer7Enterprise', 'internetExplorer11', 'internetExplorer10', 'internetExplorer9', 'internetExplorer8', 'internetExplorer7', 'internetExplorer5', 'unknownFutureValue')]
    [System.String] $CompatibilityMode

    [DscProperty()]
    [System.ComponentModel.Description('The merge type of the site. The possible values are: noMerge, default, unknownFutureValue.')]
    [ValidateSet('noMerge', 'default', 'unknownFutureValue')]
    [System.String] $MergeType

    [DscProperty()]
    [System.ComponentModel.Description('The target environment that the site should open in. The possible values are: internetExplorerMode, internetExplorer11, microsoftEdge, configurable, none, unknownFutureValue.Prior to June 15, 2022, the internetExplorer11 option would allow opening a site in the Internet Explorer 11 (IE11) desktop application. Following the retirement of IE11 on June 15, 2022, the internetExplorer11 option will no longer open an IE11 window and will instead behave the same as the internetExplorerMode option.')]
    [ValidateSet('internetExplorerMode', 'internetExplorer11', 'microsoftEdge', 'configurable', 'none', 'unknownFutureValue')]
    [System.String] $TargetEnvironment

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The URL of the site.')]
    [System.String] $WebUrl
}
