using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class SCFilePlanPropertySubCategory : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The Name parameter specifies the unique name of the sub-category.')]
    [System.String] $Name

    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('The Category parameter specifies the name of the parent category associated with the sub-category.')]
    [System.String] $Category

    [DscProperty()]
    [System.ComponentModel.Description('Specify if this category should exist or not.')]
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

    [SCFilePlanPropertySubCategory] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [SCFilePlanPropertySubCategory]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Purview File Plan Property Sub Category with Name {$($this.Name)}"

        try
        {
            if (-not $this.ExportedInstance -or $this.ExportedInstance.Name -ne $this.Name)
            {
                $null = $this.Connect('SecurityComplianceCenter')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $nullReturn = $this.GetBoundParameters()
                $nullReturn.Ensure = 'Absent'

                $categories = Get-M365DSCExportCachedCollection -Collection 'purviewFilePlanCategories'
                $parent = $categories | Where-Object -FilterScript { $_.DisplayName -eq $this.Category -and "$($_.Mode)" -ne 'PendingDeletion' }

                if ($null -eq $parent)
                {
                    Write-Warning -Message "Invalid Parent Category {$($this.Category)} detected in the Get() method"
                    return $this.AsResult($nullReturn)
                }

                $parentId = $parent.Guid
                $subCategories = Get-M365DSCExportCachedCollection -Collection 'purviewFilePlanSubCategories'
                $property = $subCategories | Where-Object -FilterScript { $_.DisplayName -eq $this.Name -and `
                        $_.ParentId -eq $parentId -and "$($_.Mode)" -ne 'PendingDeletion' }

                if ($null -eq $property)
                {
                    Write-Verbose -Message "Could not find the Purview File Plan Property Sub Category with Name {$($this.Name)}"
                    return $this.AsResult($nullReturn)
                }
            }
            else
            {
                $property = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Purview File Plan Property Sub Category with Name {$($this.Name)}"

            $result = @{
                Name     = $property.DisplayName
                Category = $this.Category
                Ensure   = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Purview File Plan Property Sub Category with Name {$($this.Name)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $Current = $this.Get().ToHashtable()

        if ($this.Ensure -eq 'Present' -and $Current.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Purview File Plan Property Sub Category with Name {$($this.Name)}"
            $pendingProperty = Get-FilePlanPropertySubCategory -ErrorAction Stop | Where-Object -FilterScript { $_.DisplayName -eq $this.Name -and "$($_.Mode)" -eq 'PendingDeletion' }
            foreach ($pending in $pendingProperty)
            {
                Write-Verbose -Message "Completing the pending deletion of the file plan sub-category {$($this.Name)}"
                Remove-FilePlanPropertySubCategory -Identity $pending.Guid -ForceDeletion -Confirm:$false -ErrorAction Stop
            }

            $CreationParams = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()
            $CreationParams.Add('ParentId', $this.Category)
            $CreationParams.Remove('Category') | Out-Null

            New-FilePlanPropertySubCategory @CreationParams
        }
        elseif ($this.Ensure -eq 'Present' -and $Current.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Purview File Plan Property Sub Category with Name {$($this.Name)}"
            # Do Nothing
        }
        elseif ($this.Ensure -eq 'Absent' -and $Current.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Purview File Plan Property Sub Category with Name {$($this.Name)}"
            try
            {
                $parentId = (Get-FilePlanPropertyCategory -ErrorAction Stop | Where-Object -Property DisplayName -EQ $this.Category).Guid
                $property = Get-FilePlanPropertySubCategory | Where-Object -FilterScript { $_.DisplayName -eq $this.Name -and `
                        $_.ParentId -eq $parentId }
                if ($null -eq $property)
                {
                    Write-Verbose -Message "Property $($this.Name) was not found."
                }
                elseif ("$($property.Mode)" -ne 'PendingDeletion')
                {
                    Remove-FilePlanPropertySubCategory -Identity $property.Guid -Confirm:$false -ErrorAction Stop
                    Remove-FilePlanPropertySubCategory -Identity $property.Guid -ForceDeletion -Confirm:$false -ErrorAction Stop
                }
                else
                {
                    Write-Verbose -Message "Property $($this.Name) is already in the process of being deleted."
                }
            }
            catch
            {
                $this.LogError($_, "Error removing the file plan property $($this.Name)")

                throw
            }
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
            [array]$Properties = Get-M365DSCExportCachedCollection -Collection 'purviewFilePlanSubCategories'
            [array]$categories = Get-M365DSCExportCachedCollection -Collection 'purviewFilePlanCategories'

            $i = 1
            $dscContent = [System.Text.StringBuilder]::new()
            if ($Properties.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }
            foreach ($Property in $Properties)
            {
                $parent = $categories | Where-Object -FilterScript { $_.Guid -like "*$($property.ParentId)*" }
                Write-M365DSCHost -Message "    |---[$i/$($Properties.Length)] $($Property.Name)" -DeferWrite

                $this.ExportedInstance = $Property
                $Results = $this.GetForExport(@{ Name = $Property.DisplayName; Category = $parent.DisplayName })
                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -RawResults $this.RawExportResults
                [void]$dscContent.Append($currentDSCBlock)
                Save-M365DSCPartialExport -Content $currentDSCBlock `
                    -FileName $Global:PartialExportFileName
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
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
