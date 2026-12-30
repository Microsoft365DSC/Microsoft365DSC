using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class SPOSearchResultSource : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The Name of the Result Source.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('Description of the Result Source.')]
    [System.String] $Description

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The protocol of the Result Source.')]
    [ValidateSet('Local', 'Exchange')]
    [System.String] $Protocol

    [DscProperty()]
    [System.ComponentModel.Description('URL of the Exchange Web Services endpoint of an Exchange result source.')]
    [System.String] $SourceURL

    [DscProperty()]
    [System.ComponentModel.Description('Select SharePoint Search Results to search over the entire index. Select People Search Results to enable query processing specific to People Search, such as phonetic name matching or nickname matching. Only people profiles will be returned from a People Search source.')]
    [ValidateSet('SharePoint', 'People')]
    [System.String] $Type

    [DscProperty()]
    [System.ComponentModel.Description('Change incoming queries to use this new query text instead. Include the incoming query in the new text by using the query variable ''{searchTerms}''.')]
    [System.String] $QueryTransform

    [DscProperty()]
    [System.ComponentModel.Description('Specifies if AutoDiscover should be used for the Exchange Source URL')]
    [System.Nullable[System.Boolean]] $UseAutoDiscover

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the Search Result Source exists.')]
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

    SPOSearchResultSource() : base()
    {
        $this.ResourceCache['InfoMapping'] = @(
            @{
                Protocol   = 'Local'
                Type       = 'SharePoint'
                ProviderID = 'fa947043-6046-4f97-9714-40d4c113963d'
            },
            @{
                Protocol   = 'Exchange'
                Type       = 'SharePoint'
                ProviderID = '3a17e140-1574-4093-bad6-e19cdf1c0122'
            },
            @{
                Protocol   = 'Local'
                Type       = 'People'
                ProviderID = 'e4bcc058-f133-4425-8ffc-1d70596ffd33'
            }
        )
    }

    [SPOSearchResultSource] Get()
    {
        $nullReturn = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [SPOSearchResultSource]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the SharePoint Online Search Result Source with Name {$($this.Name)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Name -ne $this.Name)
            {
                $null = $this.Connect('PnP')
                $null = $this.Connect('PnP', (Get-MSCloudLoginConnectionProfile -Workload PnP).AdminUrl)

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullReturn = @{
                    Name     = $this.Name
                    Protocol = $this.Protocol
                    Ensure   = 'Absent'
                }
                $this.ResourceCache['RecentExtract'] = [Xml] (Get-PnPSearchConfiguration -Scope Subscription)
                $source = $this.ResourceCache['RecentExtract'].SearchConfigurationSettings.SearchQueryConfigurationSettings.SearchQueryConfigurationSettings.Sources.Source `
                | Where-Object -FilterScript { $_.Name -eq $this.Name }

                if ($null -eq $source)
                {
                    Write-Verbose -Message "Could not find the SharePoint Online Search Result Source with Name {$($this.Name)}"
                    return $this.AsResult($nullReturn)
                }
            }
            else
            {
                $source = $this.ExportedInstance
            }

            $ExoSource = [string] $source.ConnectionUrlTemplate
            $SourceHasAutoDiscover = $false
            if ('http://auto?autodiscover=true' -eq $ExoSource)
            {
                $SourceHasAutoDiscover = $true
                $ExoSource = $null
            }

            $mapping = $this.ResourceCache['InfoMapping'] | Where-Object -FilterScript { $_.ProviderID -eq $source.ProviderId }

            Write-Verbose -Message "Found the SharePoint Online Search Result Source with Name {$($this.Name)}"
            $returnValue = @{
                Name            = $this.Name
                Description     = [string] $source.Description
                Protocol        = $mapping.Protocol
                Type            = $mapping.Type
                QueryTransform  = [string] $source.QueryTransform._QueryTemplate
                SourceURL       = $ExoSource
                UseAutoDiscover = $SourceHasAutoDiscover
                Ensure          = 'Present'
            }

            return $this.AsResult($returnValue)
        }
        catch
        {
            $this.LogError($_, 'Error retrieving data:')

            throw
        }
    }

    [void] Set()
    {
        $currentID = $null
        if ($this.RequiresPowerShellCore())
        {
            $null = $this.InvokeInPowerShellCore('Set')
            return
        }

        Write-Verbose -Message "Setting configuration of the SharePoint Online Search Result Source with Name {$($this.Name)}"

        $this.ValidateBoundParameters()

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $null = $this.Connect('PnP')
        $null = $this.Connect('PnP', (Get-MSCloudLoginConnectionProfile -Workload PnP).AdminUrl)

        Write-Verbose -Message 'Reading SearchConfigurationSettings XML file'
        $SearchConfigTemplatePath = Join-Path -Path $this.GetModulePath() `
            -ChildPath './Dependencies/SearchConfigurationSettings.xml' `
            -Resolve
        $SearchConfigXML = [Xml] (Get-Content $SearchConfigTemplatePath -Raw)

        $currentConfig = [Xml] (Get-PnPSearchConfiguration -Scope Subscription)
        $source = $currentConfig.SearchConfigurationSettings.SearchQueryConfigurationSettings.SearchQueryConfigurationSettings.Sources.Source `
            | Where-Object -Property Name -EQ $this.Name
        $this.ResourceCache['RecentExtract'] = $null

        if ($null -ne $source)
        {
            Write-Verbose -Message "Removing existing SPOSearchResultSource {$($this.Name)}"
            $currentID = @($source)[0].Id
            $removeXML = [Xml] (Get-Content $SearchConfigTemplatePath -Raw)
            $removeSources = $removeXML.SearchConfigurationSettings.SearchQueryConfigurationSettings.SearchQueryConfigurationSettings.Sources
            foreach ($entry in @($source))
            {
                $null = $removeSources.AppendChild($removeXML.ImportNode($entry, $true))
            }
            Remove-PnPSearchConfiguration -Configuration $removeXML.OuterXml -Scope Subscription
        }

        if ($this.Ensure -eq 'Absent')
        {
            return
        }

        Write-Verbose -Message 'Generating new SearchConfigurationSettings XML file'
        $newSource = $SearchConfigXML.CreateElement('d4p1:Source', `
                'http://schemas.datacontract.org/2004/07/Microsoft.Office.Server.Search.Administration.Query')

        Write-Verbose -Message 'Setting Active'
        $node = $SearchConfigXML.CreateElement('d4p1:Active', `
                'http://schemas.datacontract.org/2004/07/Microsoft.Office.Server.Search.Administration.Query')
        $node.InnerText = 'true'
        $newSource.AppendChild($node) | Out-Null

        Write-Verbose -Message 'Setting ConnectionTimeout'
        $node = $SearchConfigXML.CreateElement('d4p1:ConnectionTimeout', `
                'http://schemas.datacontract.org/2004/07/Microsoft.Office.Server.Search.Administration.Query')
        $node.InnerText = '15000'
        $newSource.AppendChild($node) | Out-Null

        Write-Verbose -Message 'Setting ConnectionUrlTemplate'
        $node = $SearchConfigXML.CreateElement('d4p1:ConnectionUrlTemplate', `
                'http://schemas.datacontract.org/2004/07/Microsoft.Office.Server.Search.Administration.Query')
        if ($this.UseAutoDiscover -eq $true)
        {
            $node.InnerText = 'http://auto?autodiscover=true'
        }
        else
        {
            $node.InnerText = $this.SourceURL
        }
        $newSource.AppendChild($node) | Out-Null

        Write-Verbose -Message 'Setting CreatedDate'
        $node = $SearchConfigXML.CreateElement('d4p1:CreatedDate', `
                'http://schemas.datacontract.org/2004/07/Microsoft.Office.Server.Search.Administration.Query')
        $node.InnerText = [DateTime]::Now.ToString('yyyy-MM-ddTHH:mm:ss.00')
        $newSource.AppendChild($node) | Out-Null

        Write-Verbose -Message 'Setting Description'
        $node = $SearchConfigXML.CreateElement('d4p1:Description', `
                'http://schemas.datacontract.org/2004/07/Microsoft.Office.Server.Search.Administration.Query')
        $node.InnerText = $this.Description
        $newSource.AppendChild($node) | Out-Null

        Write-Verbose -Message 'Setting HasPermissionToReadAuthInfo'
        $node = $SearchConfigXML.CreateElement('d4p1:HasPermissionToReadAuthInfo', `
                'http://schemas.datacontract.org/2004/07/Microsoft.Office.Server.Search.Administration.Query')
        $node.InnerText = 'true'
        $newSource.AppendChild($node) | Out-Null

        Write-Verbose -Message 'Setting Existing Id'
        $node = $SearchConfigXML.CreateElement('d4p1:Id', `
                'http://schemas.datacontract.org/2004/07/Microsoft.Office.Server.Search.Administration.Query')

        if ($null -ne $currentID)
        {
            $node.InnerText = $currentId
        }
        else
        {
            $node.InnerText = (New-Guid).ToString()
        }
        $newSource.AppendChild($node) | Out-Null

        Write-Verbose -Message 'Setting LastModifiedDate'
        $node = $SearchConfigXML.CreateElement('d4p1:LastModifiedDate', `
                'http://schemas.datacontract.org/2004/07/Microsoft.Office.Server.Search.Administration.Query')
        $node.InnerText = [DateTime]::Now.ToString('yyyy-MM-ddTHH:mm:ss.00')
        $newSource.AppendChild($node) | Out-Null

        Write-Verbose -Message 'Setting MaximumResponseLength'
        $node = $SearchConfigXML.CreateElement('d4p1:MaximumResponseLength', `
                'http://schemas.datacontract.org/2004/07/Microsoft.Office.Server.Search.Administration.Query')
        $node.InnerText = '64'
        $newSource.AppendChild($node) | Out-Null

        Write-Verbose -Message 'Setting Name'
        $node = $SearchConfigXML.CreateElement('d4p1:Name', `
                'http://schemas.datacontract.org/2004/07/Microsoft.Office.Server.Search.Administration.Query')
        $node.InnerText = $this.Name
        $newSource.AppendChild($node) | Out-Null

        # SharePoint rejects OverridePropertiesForSeralization when the owner is missing and fills in an empty one
        Write-Verbose -Message 'Setting Owner'
        $node = $SearchConfigXML.CreateElement('d4p1:Owner', `
                'http://schemas.datacontract.org/2004/07/Microsoft.Office.Server.Search.Administration.Query')
        $newSource.AppendChild($node) | Out-Null

        Write-Verbose -Message 'Setting ProviderId'
        $mapping = $this.ResourceCache['InfoMapping'] | Where-Object -FilterScript { $_.Protocol -eq $this.Protocol -and $_.Type -eq $this.Type }
        $node = $SearchConfigXML.CreateElement('d4p1:ProviderId', `
                'http://schemas.datacontract.org/2004/07/Microsoft.Office.Server.Search.Administration.Query')
        $node.InnerText = $mapping.ProviderID
        $newSource.AppendChild($node) | Out-Null

        Write-Verbose -Message 'Setting QueryTransform'
        $queryTransformNode = $SearchConfigXML.CreateElement('d4p1:QueryTransform', `
                'http://schemas.datacontract.org/2004/07/Microsoft.Office.Server.Search.Administration.Query')
        $queryTransformNode.SetAttribute('xmlns:d6p1', 'http://www.microsoft.com/sharepoint/search/KnownTypes/2008/08')

        Write-Verbose -Message 'Setting QueryTransform:Id'
        $node = $SearchConfigXML.CreateElement('d6p1:Id', `
                'http://www.microsoft.com/sharepoint/search/KnownTypes/2008/08')
        $node.InnerText = (New-Guid).ToString()
        $queryTransformNode.AppendChild($node)

        Write-Verbose -Message 'Setting QueryTransform:OverridePropertiesForSeralization'
        $node = $SearchConfigXML.CreateElement('d6p1:OverridePropertiesForSeralization', `
                'http://www.microsoft.com/sharepoint/search/KnownTypes/2008/08')
        $node.InnerXml = '<d7p1:KeyValueOfstringanyType xmlns:d7p1="http://schemas.microsoft.com/2003/10/Serialization/Arrays">' + `
            '<d7p1:Key>AllowPartialResults</d7p1:Key>' + `
            '<d7p1:Value xmlns:i="http://www.w3.org/2001/XMLSchema-instance" xmlns:d9p1="http://www.w3.org/2001/XMLSchema" i:type="d9p1:boolean">true</d7p1:Value>' + `
            '</d7p1:KeyValueOfstringanyType>'
        $queryTransformNode.AppendChild($node) | Out-Null

        Write-Verbose -Message 'Setting QueryTransform:ParentType'
        $node = $SearchConfigXML.CreateElement('d6p1:ParentType', `
                'http://www.microsoft.com/sharepoint/search/KnownTypes/2008/08')
        $node.InnerText = 'Source'
        $queryTransformNode.AppendChild($node)

        Write-Verbose -Message 'Setting QueryTransform:QueryPropertyExpressions'
        $QueryPropertyExpressions = $SearchConfigXML.CreateElement('d6p1:QueryPropertyExpressions', `
                'http://www.microsoft.com/sharepoint/search/KnownTypes/2008/08')

        Write-Verbose -Message 'Setting QueryTransform:QueryPropertyExpressions:MaxSize'
        $node = $SearchConfigXML.CreateElement('d6p1:MaxSize', `
                'http://www.microsoft.com/sharepoint/search/KnownTypes/2008/08')
        $node.InnerText = '2147483647'
        $QueryPropertyExpressions.AppendChild($node)

        Write-Verbose -Message 'Setting QueryTransform:QueryPropertyExpressions:OrderedItems'
        $node = $SearchConfigXML.CreateElement('d6p1:OrderedItems', `
                'http://www.microsoft.com/sharepoint/search/KnownTypes/2008/08')
        $QueryPropertyExpressions.AppendChild($node)

        $queryTransformNode.AppendChild($QueryPropertyExpressions)

        Write-Verbose -Message 'Setting QueryTransform:_IsReadOnly'
        $node = $SearchConfigXML.CreateElement('d6p1:_IsReadOnly', `
                'http://www.microsoft.com/sharepoint/search/KnownTypes/2008/08')
        $node.InnerText = 'true'
        $queryTransformNode.AppendChild($node)

        Write-Verbose -Message 'Setting QueryTransform:_QueryTemplate'
        $node = $SearchConfigXML.CreateElement('d6p1:_QueryTemplate', `
                'http://www.microsoft.com/sharepoint/search/KnownTypes/2008/08')
        $node.InnerText = $this.QueryTransform
        $queryTransformNode.AppendChild($node) | Out-Null

        Write-Verbose -Message 'Setting QueryTransform:_SourceId'
        $node = $SearchConfigXML.CreateElement('d6p1:_SourceId', `
                'http://www.microsoft.com/sharepoint/search/KnownTypes/2008/08')
        $nilAttribute = $SearchConfigXML.CreateAttribute('i', 'nil', 'http://www.w3.org/2001/XMLSchema-instance')
        $nilAttribute.Value = 'true'
        $null = $node.Attributes.Append($nilAttribute)
        $queryTransformNode.AppendChild($node)

        Write-Verbose -Message 'Inserting QueryTransform'
        $newSource.AppendChild($queryTransformNode) | Out-Null

        Write-Verbose -Message 'Inserting new Source Node'
        $xmlNode = $SearchConfigXML.SearchConfigurationSettings.SearchQueryConfigurationSettings.SearchQueryConfigurationSettings.Sources.OwnerDocument.ImportNode($newSource, $true)
        $SearchConfigXML.SearchConfigurationSettings.SearchQueryConfigurationSettings.SearchQueryConfigurationSettings.Sources.AppendChild($xmlNode)

        Write-Verbose -Message 'Saving XML file in a temporary location'
        $tempPath = Join-Path -Path $ENV:TEMP `
            -ChildPath ((New-Guid).ToString().Split('-')[0] + '.config')
        $SearchConfigXML.OuterXml | Out-File $tempPath

        # Create the Result Source if it doesn't already exist
        Write-Verbose -Message 'Applying new Search Configuration back to the Office365 Tenant'
        Set-PnPSearchConfiguration -Scope Subscription -Path $tempPath
    }

    [bool] Test()
    {
        $this.ValidateBoundParameters()

        return ([M365DSCResourceBase] $this).Test()
    }

    hidden [void] ValidateBoundParameters()
    {
        if ($this.UseAutoDiscover -and $this.Ensure -ne 'Absent')
        {
            $this.AssertPropertyAllowed('UseAutoDiscover', 'Protocol', @('Exchange'))
            if (-not [System.String]::IsNullOrEmpty($this.SourceURL))
            {
                throw 'SourceURL cannot be combined with UseAutoDiscover.'
            }
        }
    }

    [string] Export()
    {
        if ($this.RequiresPowerShellCore())
        {
            return [string] $this.InvokeInPowerShellCore('Export')
        }

        try
        {
            $ConnectionMode = $this.Connect('PnP')
            $ConnectionMode = $this.Connect('PnP', (Get-MSCloudLoginConnectionProfile -Workload PnP).AdminUrl)

            #Ensure the proper dependencies are installed in the current environment.
            Confirm-M365DSCDependencies

            #region Telemetry
            $this.AddTelemetry('Export')
            #endregion

            $SearchConfig = [Xml] (Get-PnPSearchConfiguration -Scope Subscription -ErrorAction Stop)
            [array]$sources = $SearchConfig.SearchConfigurationSettings.SearchQueryConfigurationSettings.SearchQueryConfigurationSettings.Sources.Source

            $dscContent = [System.Text.StringBuilder]::new()
            $i = 1
            $sourcesLength = $sources.Length

            if ($sources.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }
            foreach ($source in $sources)
            {
                $mapping = $this.ResourceCache['InfoMapping'] | Where-Object -FilterScript { $_.ProviderID -eq $source.ProviderId }
                Write-M365DSCHost -Message "    |---[$i/$($sourcesLength)] $($source.Name)" -DeferWrite

                if ($null -eq $mapping)
                {
                    Write-Verbose -Message "Skipping result source {$($source.Name)} with unsupported provider {$($source.ProviderId)}"
                    Write-M365DSCHost -Message $Global:M365DSCEmojiRedX -CommitWrite
                    $i++
                    continue
                }

                $Params = @{
                    Name     = $source.Name
                    Protocol = $mapping.Protocol
                }
                $this.ExportedInstance = $source
                $Results = $this.GetForExport($Params)
                if ($Results -is [System.Collections.Hashtable] -and $Results.Count -gt 2)
                {
                    $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                        -ConnectionMode $ConnectionMode `
                        -ModulePath $this.GetModulePath() `
                        -Results $Results `
                        -Credential $this.Credential
                    [void]$dscContent.Append($currentDSCBlock)
                    Save-M365DSCPartialExport -Content $currentDSCBlock `
                        -FileName $Global:PartialExportFileName

                    Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                }
                else
                {
                    Write-M365DSCHost -Message $Global:M365DSCEmojiRedX -CommitWrite
                }

                $i++
            }
            return $dscContent.ToString()
        }
        catch
        {
            $this.LogError($_, 'Error during Export:')

            throw
        }
    }
}
