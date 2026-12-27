using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class SCInsiderRiskEntityList : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The name of the group or setting.')]
    [System.String] $Name

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The setting type.')]
    [System.String] $ListType

    [DscProperty()]
    [System.ComponentModel.Description('Description for the group or setting.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('The display name of the group or setting.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('List of domains')]
    [MSFT_SCInsiderRiskEntityListDomain[]] $Domains

    [DscProperty()]
    [System.ComponentModel.Description('List of file paths.')]
    [System.String[]] $FilePaths

    [DscProperty()]
    [System.ComponentModel.Description('List of file types.')]
    [System.String[]] $FileTypes

    [DscProperty()]
    [System.ComponentModel.Description('List of keywords.')]
    [System.String[]] $Keywords

    [DscProperty()]
    [System.ComponentModel.Description('List of sensitive information types.')]
    [System.String[]] $SensitiveInformationTypes

    [DscProperty()]
    [System.ComponentModel.Description('List of sites.')]
    [MSFT_SCInsiderRiskEntityListSite[]] $Sites

    [DscProperty()]
    [System.ComponentModel.Description('List of trainable classifiers.')]
    [System.String[]] $TrainableClassifiers

    [DscProperty()]
    [System.ComponentModel.Description('List of keywords for exception.')]
    [System.String[]] $ExceptionKeyworkGroups

    [DscProperty()]
    [System.ComponentModel.Description('List of excluded trainable classifiers.')]
    [System.String[]] $ExcludedClassifierGroups

    [DscProperty()]
    [System.ComponentModel.Description('List of excluded domains.')]
    [System.String[]] $ExcludedDomainGroups

    [DscProperty()]
    [System.ComponentModel.Description('List of excluded file paths.')]
    [System.String[]] $ExcludedFilePathGroups

    [DscProperty()]
    [System.ComponentModel.Description('List of excluded file types.')]
    [System.String[]] $ExcludedFileTypeGroups

    [DscProperty()]
    [System.ComponentModel.Description('List of excluded keywords.')]
    [System.String[]] $ExcludedKeyworkGroups

    [DscProperty()]
    [System.ComponentModel.Description('List of excluded sensitive information types.')]
    [System.String[]] $ExcludedSensitiveInformationTypeGroups

    [DscProperty()]
    [System.ComponentModel.Description('List of excluded sites.')]
    [System.String[]] $ExcludedSiteGroups

    [DscProperty()]
    [System.ComponentModel.Description('Specify if this entity should exist or not.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the workload''s Admin')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Azure Active Directory tenant used for authentication.')]
    [System.String] $TenantId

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

    [System.Management.Automation.PSCredential] $ApplicationSecret

    [SCInsiderRiskEntityList] Get()
    {
        $nullResult = $null
        if ($this.RequiresPowerShellCore())
        {
            $remote = [SCInsiderRiskEntityList]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Purview Insider Risk Entity List with Name {$($this.Name)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Name -ne $this.Name)
            {
                $null = $this.Connect('SecurityComplianceCenter')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullResult = $this.GetBoundParameters()
                $nullResult.Ensure = 'Absent'
            }

            $instance = Invoke-M365DSCCommand -ScriptBlock { Get-InsiderRiskEntityList -Identity $this.Name -ErrorAction Stop } -SuppressNotFoundError

            if ($null -eq $instance)
            {
                Write-Verbose -Message "Could not find the Purview Insider Risk Entity List with Name {$($this.Name)}"
                return $this.AsResult($nullResult)
            }

            Write-Verbose -Message "Found the Purview Insider Risk Entity List with Name {$($this.Name)}"
            $results = @{
                DisplayName               = $instance.DisplayName
                Name                      = $instance.Name
                Description               = $instance.Description
                ListType                  = $instance.ListType
                Domains                   = @()
                FilePaths                 = @()
                FileTypes                 = @()
                Keywords                  = @()
                SensitiveInformationTypes = @()
                Sites                     = @()
                TrainableClassifiers      = @()
                Ensure                    = 'Present'
            }

            $exclusionLists = $this.GetExclusionLists()
            foreach ($propertyName in $exclusionLists.Keys)
            {
                $results.Add($propertyName, @())
                if ($instance.Name -eq $exclusionLists[$propertyName])
                {
                    foreach ($entityJson in $instance.Entities)
                    {
                        $entity = ConvertFrom-Json $entityJson
                        $group = Invoke-M365DSCCommand -ScriptBlock { Get-InsiderRiskEntityList -Identity $entity.GroupId -ErrorAction Stop } -SuppressNotFoundError
                        if ($null -eq $group)
                        {
                            Write-Warning -Message "Could not find group with id $($entity.GroupId) of the exclusions in $($this.Name). Skipping group."
                            continue
                        }
                        $results.$propertyName += $group.Name
                    }
                }
            }

            $entityType = $this.GetEntityType($instance.ListType, $instance.Name)
            foreach ($entityJson in $instance.Entities)
            {
                $entity = ConvertFrom-Json $entityJson
                switch ($entityType)
                {
                    'Domains'
                    {
                        $results.Domains += @{
                            Dmn        = $entity.Dmn
                            isMLSubDmn = $entity.isMLSubDmn
                        }
                    }
                    'FilePaths'
                    {
                        $results.FilePaths += $entity.FlPthRgx
                    }
                    'FileTypes'
                    {
                        $results.FileTypes += $entity.Ext
                    }
                    'Keywords'
                    {
                        $results.Keywords += $entity.Name
                    }
                    'SensitiveInformationTypes'
                    {
                        $results.SensitiveInformationTypes += (Get-DLPSensitiveInformationType -Identity $entity.GUID).Name
                    }
                    'Sites'
                    {
                        $results.Sites += @{
                            Url  = $entity.Url
                            Name = $entity.Name
                            Guid = $entity.Guid
                        }
                    }
                    'TrainableClassifiers'
                    {
                        $results.TrainableClassifiers += $entity.Guid
                    }
                }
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

        Write-Verbose -Message "Setting configuration of the Purview Insider Risk Entity List with Name {$($this.Name)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentInstance = $this.Get().ToHashtable()

        foreach ($site in $this.Sites)
        {
            if ([System.String]::IsNullOrEmpty($site.Guid))
            {
                $site.Guid = (New-Guid).ToString()
            }
        }

        # CREATE
        if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Purview Insider Risk Entity List with Name {$($this.Name)}"
            $entityType = $this.GetEntityType($this.ListType, $null)
            if ([System.String]::IsNullOrEmpty($entityType))
            {
                throw "Couldn't identify operation to perform on {$($this.Name)}"
            }

            $desiredItems = $this.$entityType
            if ($entityType -eq 'SensitiveInformationTypes')
            {
                $desiredItems = $this.GetSensitiveInformationTypeIds()
            }

            $entities = @()
            foreach ($item in $desiredItems)
            {
                $entities += $this.ConvertToEntity($entityType, $item)
            }

            Write-Verbose -Message "Creating new entity list {$($this.Name)} of type {$($this.ListType)} with values {$($entities -join ',')}"
            New-InsiderRiskEntityList -Type $this.ListType `
                -Name $this.Name `
                -DisplayName $this.DisplayName `
                -Description $this.Description `
                -Entities $entities | Out-Null
        }
        # UPDATE
        elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Purview Insider Risk Entity List with Name {$($this.Name)}"
            $entityType = $this.GetEntityType($this.ListType, $this.Name)
            if (-not [System.String]::IsNullOrEmpty($entityType))
            {
                $currentItems = $currentInstance.$entityType
                $desiredItems = $this.$entityType
                $keyName = $null
                switch ($entityType)
                {
                    'Domains'
                    {
                        $keyName = 'Dmn'
                    }
                    'Sites'
                    {
                        $keyName = 'Url'
                    }
                    'SensitiveInformationTypes'
                    {
                        $currentItems = @()
                        foreach ($entityJson in (Get-InsiderRiskEntityList -Identity $this.Name).Entities)
                        {
                            $currentItems += (ConvertFrom-Json $entityJson).Guid
                        }
                        $desiredItems = $this.GetSensitiveInformationTypeIds()
                    }
                }

                $referenceValues = $currentItems
                $differenceValues = $desiredItems
                if ($null -ne $keyName)
                {
                    if ($currentItems.Count -gt 0)
                    {
                        $referenceValues = $currentItems.$keyName
                    }
                    if ($desiredItems.Count -gt 0)
                    {
                        $differenceValues = $desiredItems.$keyName
                    }
                }

                $entitiesToAdd = @()
                $entitiesToRemove = @()
                foreach ($difference in (Compare-Object -ReferenceObject $referenceValues -DifferenceObject $differenceValues))
                {
                    $isNew = $difference.SideIndicator -eq '=>'
                    $item = $difference.InputObject
                    if ($null -ne $keyName)
                    {
                        $sourceItems = $currentItems
                        if ($isNew)
                        {
                            $sourceItems = $desiredItems
                        }
                        $item = $sourceItems | Where-Object -Property $keyName -EQ $difference.InputObject
                    }

                    if ($isNew)
                    {
                        $entitiesToAdd += $this.ConvertToEntity($entityType, $item)
                    }
                    else
                    {
                        $entitiesToRemove += $this.ConvertToEntity($entityType, $item)
                    }
                }

                Write-Verbose -Message "Updating entity list {$($this.Name)}"
                Write-Verbose -Message "Adding entities: $($entitiesToAdd -join ',')"
                Write-Verbose -Message "Removing entities: $($entitiesToRemove -join ',')"
                Set-InsiderRiskEntityList -Identity $this.Name `
                    -DisplayName $this.DisplayName `
                    -Description $this.Description `
                    -AddEntities $entitiesToAdd `
                    -RemoveEntities $entitiesToRemove | Out-Null
            }

            foreach ($exclusionList in $this.GetExclusionLists().GetEnumerator())
            {
                $propertyName = $exclusionList.Key
                if ($this.$propertyName.Length -gt 0)
                {
                    $entitiesToAdd = @()
                    $entitiesToRemove = @()
                    $differences = Compare-Object -ReferenceObject $currentInstance.$propertyName -DifferenceObject $this.$propertyName
                    foreach ($diff in $differences)
                    {
                        if ($diff.SideIndicator -eq '=>')
                        {
                            $entitiesToAdd += "{`"GroupId`":`"$($diff.InputObject)`"}"
                        }
                        else
                        {
                            $entitiesToRemove += "{`"GroupId`":`"$($diff.InputObject)`"}"
                        }
                    }

                    Write-Verbose -Message "Updating Group Exclusions for {$($exclusionList.Value)}"
                    Write-Verbose -Message "Adding entities: $($entitiesToAdd -join ',')"
                    Write-Verbose -Message "Removing entities: $($entitiesToRemove -join ',')"
                    Set-InsiderRiskEntityList -Identity $exclusionList.Value `
                        -AddEntities $entitiesToAdd `
                        -RemoveEntities $entitiesToRemove | Out-Null
                    break
                }
            }
        }
        # REMOVE
        elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Purview Insider Risk Entity List with Name {$($this.Name)}"
            Remove-InsiderRiskEntityList -Identity $this.Name -ForceDeletion
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [string] Export()
    {
        if ($this.RequiresPowerShellCore())
        {
            return [string] $this.InvokeInPowerShellCore('Export')
        }

        $ConnectionMode = $this.Connect('SecurityComplianceCenter')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            [array] $exportedInstances = @()
            $availableTypes = @('HveLists', 'DomainLists', 'CriticalAssetLists', 'WindowsFilePathRegexLists', 'SensitiveTypeLists', 'SiteLists', 'KeywordLists', `
                    'CustomDomainLists', 'CustomSiteLists', 'CustomKeywordLists', 'CustomFileTypeLists', 'CustomFilePathRegexLists', `
                    'CustomSensitiveInformationTypeLists', 'CustomMLClassifierTypeLists', 'GlobalExclusionSGMapping', 'DlpPolicyLists')

            # Retrieve entries for each type
            foreach ($listType in $availableTypes)
            {
                $exportedInstances += Get-InsiderRiskEntityList -Type $listType -ErrorAction Stop
            }

            $i = 1
            $dscContent = [System.Text.StringBuilder]::new()
            if ($exportedInstances.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }
            foreach ($config in $exportedInstances)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }
                $displayedKey = $config.ListType + ' - ' + $config.Name
                Write-M365DSCHost -Message "    |---[$i/$($exportedInstances.Count)] $displayedKey" -DeferWrite
                $params = @{
                    DisplayName = $config.DisplayName
                    Name        = $config.Name
                    ListType    = $config.ListType
                }

                $this.ExportedInstance = $config
                $Results = $this.GetForExport($Params)
                $complexProperties = $this.ConvertComplexProperties($Results)

                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -NoEscape $complexProperties

                [void]$dscContent.Append($currentDSCBlock)
                Save-M365DSCPartialExport -Content $currentDSCBlock `
                    -FileName $Global:PartialExportFileName
                $i++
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

    hidden [System.String[]] GetSensitiveInformationTypeIds()
    {
        $typeIds = @()
        foreach ($typeName in $this.SensitiveInformationTypes)
        {
            $sensitiveType = Get-DlpSensitiveInformationType -Identity $typeName
            if ($null -eq $sensitiveType)
            {
                throw "Sensitive information type {$typeName} was not found. Cannot update the entity list {$($this.Name)}."
            }
            $typeIds += $sensitiveType.Id
        }

        return $typeIds
    }

    # Returns the name of the property that contains the entities of a list, or $null for lists without own entities.
    hidden [System.String] GetEntityType([System.String] $EntityListType, [System.String] $EntityListName)
    {
        $entityTypes = [ordered]@{
            Domains                   = @('CustomDomainLists', 'IrmWhitelistDomains')
            FilePaths                 = @('CustomFilePathRegexLists', 'IrmCustomExWinFilePaths', 'IrmDsbldSysExWinFilePaths')
            FileTypes                 = @('CustomFileTypeLists')
            Keywords                  = @('CustomKeywordLists', 'IrmExcludedKeywords', 'IrmNotExcludedKeywords')
            SensitiveInformationTypes = @('CustomSensitiveInformationTypeLists', 'IrmCustomExSensitiveTypes', 'IrmDsbldSysExSensitiveTypes')
            Sites                     = @('CustomSiteLists', 'IrmExcludedSites')
            TrainableClassifiers      = @('CustomMLClassifierTypeLists', 'IrmCustomExMLClassifiers', 'IrmDsbldSysExMLClassifiers')
        }
        foreach ($entityType in $entityTypes.GetEnumerator())
        {
            if ($EntityListType -eq $entityType.Value[0] -or $EntityListName -in ($entityType.Value | Select-Object -Skip 1))
            {
                return $entityType.Key
            }
        }

        return $null
    }

    # Returns the name of the global exclusion list for each property.
    hidden [System.Collections.Specialized.OrderedDictionary] GetExclusionLists()
    {
        return [ordered]@{
            ExcludedDomainGroups                   = 'IrmXSGDomains'
            ExcludedFilePathGroups                 = 'IrmXSGFilePaths'
            ExcludedFileTypeGroups                 = 'IrmXSGFiletypes'
            ExceptionKeyworkGroups                 = 'IrmXSGExceptionKeywords'
            ExcludedKeyworkGroups                  = 'IrmXSGExcludedKeywords'
            ExcludedSensitiveInformationTypeGroups = 'IrmXSGSensitiveInfoTypes'
            ExcludedSiteGroups                     = 'IrmXSGSites'
            ExcludedClassifierGroups               = 'IrmXSGMLClassifierTypes'
        }
    }

    # Returns an entity in the JSON format of the entity list cmdlets.
    hidden [System.String] ConvertToEntity([System.String] $EntityType, [System.Object] $Item)
    {
        switch ($EntityType)
        {
            'Domains'
            {
                return "{`"Dmn`":`"$($Item.Dmn)`",`"isMLSubDmn`":$($Item.isMLSubDmn.ToString().ToLower())}"
            }
            'FilePaths'
            {
                return "{`"FlPthRgx`":`"$($Item.Replace('\', '\\'))`",`"isSrc`":true,`"isTrgt`":true}"
            }
            'FileTypes'
            {
                return "{`"Ext`":`"$Item`"}"
            }
            'Keywords'
            {
                return "{`"Name`":`"$Item`"}"
            }
            'Sites'
            {
                return "{`"Url`":`"$($Item.Url)`",`"Name`":`"$($Item.Name)`",`"Guid`":`"$($Item.Guid)`"}"
            }
        }

        return "{`"Guid`":`"$Item`"}"
    }
}

class MSFT_SCInsiderRiskEntityListDomain
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Domain name.')]
    [System.String] $Dmn

    [DscProperty()]
    [System.ComponentModel.Description('Defines if the entry should include multi-level subdomains or not.')]
    [System.Nullable[System.Boolean]] $isMLSubDmn
}

class MSFT_SCInsiderRiskEntityListSite
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Url of the site.')]
    [System.String] $Url

    [DscProperty()]
    [System.ComponentModel.Description('Name of the site.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('Unique identifier of the site.')]
    [System.String] $Guid
}
