using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class SPOUserProfileProperty : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Username of the user to configure the profile properties for. E.g. John.Smith@contoso.com')]
    [System.String] $UserName

    [DscProperty()]
    [System.ComponentModel.Description('Array of MSFT_SPOUserProfilePropertyInstance representing the profile properties to set.')]
    [MSFT_SPOUserProfilePropertyInstance[]] $Properties

    [DscProperty()]
    [System.ComponentModel.Description('This resource cannot be removed and the value must be set to ''Ensure''.')]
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

    [SPOUserProfileProperty] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [SPOUserProfileProperty]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the SharePoint Online User Profile Property with UserName {$($this.UserName)}"

        try
        {
            if (-not $this.ResourceCache['ExportMode'])
            {
                $null = $this.Connect('PNP')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')
            }

            $nullReturn = @{
                UserName = $this.UserName
                Ensure   = 'Absent'
            }

            $currentProperties = Invoke-M365DSCCommand -ScriptBlock { Get-PnPUserProfileProperty -Account $this.UserName -ErrorAction Stop } -SuppressNotFoundError

            if ($null -eq $currentProperties.AccountName)
            {
                return $this.AsResult($nullReturn)
            }

            # Remove generic properties
            $currentProperties.Remove('AccountName') | Out-Null
            $currentProperties.Remove('DirectReports') | Out-Null
            $currentProperties.Remove('DisplayName') | Out-Null
            $currentProperties.Remove('Email') | Out-Null
            $currentProperties.Remove('ExtendedManagers') | Out-Null
            $currentProperties.Remove('ExtendedReports') | Out-Null
            $currentProperties.Remove('IsFollowed') | Out-Null
            $currentProperties.Remove('LatestPost') | Out-Null
            $currentProperties.Remove('Peers') | Out-Null
            $currentProperties.Remove('PersonalSiteHostUrl') | Out-Null
            $currentProperties.Remove('PersonalUrl') | Out-Null
            $currentProperties.Remove('PictureUrl') | Out-Null
            $currentProperties.Remove('UserUrl') | Out-Null

            $propertiesValue = @()
            foreach ($key in $currentProperties.Keys)
            {
                $convertedProperty = [ordered]@{
                    Key   = $Key
                    Value = $currentProperties[$Key]
                }
                $propertiesValue += $convertedProperty
            }

            Write-Verbose -Message "Found the SharePoint Online User Profile Property with UserName {$($this.UserName)}"
            $result = @{
                UserName   = $this.UserName
                Properties = $propertiesValue
                Ensure     = 'Present'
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

        Write-Verbose -Message "Setting configuration of the SharePoint Online User Profile Property with UserName {$($this.UserName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentProperties = $this.Get().ToHashtable()
        $currentPropertyMap = @{}
        if ($null -ne $currentProperties.Properties)
        {
            foreach ($currentProperty in $currentProperties.Properties)
            {
                if (-not [System.String]::IsNullOrEmpty($currentProperty.Key))
                {
                    $currentPropertyMap[$currentProperty.Key] = $currentProperty.Value
                }
            }
        }

        foreach ($property in $this.Properties)
        {
            if (-not $currentPropertyMap.ContainsKey($property.Key) -or $currentPropertyMap[$property.Key] -ne $property.Value)
            {
                Write-Verbose -Message "Setting Profile Property {$($property.Key)} as {$($property.Value)}"
                try
                {
                    Set-PnPUserProfileProperty -Account $this.UserName -PropertyName $property.Key -Value $property.Value -ErrorAction Stop
                }
                catch
                {
                    Write-Warning -Message "Cannot update property {$($property.Key)}. This value of that key cannot be modified."
                }
            }
        }
    }

    [bool] Test()
    {
        return ([M365DSCResourceBase] $this).Test()
    }

    [System.Collections.Hashtable] GetCompareParameters()
    {
        return @{
            PostProcessing = {
                param($DesiredValues, $CurrentValues, $ValuesToCheck, $PostProcessingArgs)

                if ([M365DSCResourceBase]::IsReportContext($PostProcessingArgs))
                {
                    return [System.Tuple[Hashtable, Hashtable, Hashtable]]::new($DesiredValues, $CurrentValues, $ValuesToCheck)
                }

                # Set() changes only the profile properties that are given
                $managedProperties = @()
                foreach ($property in $CurrentValues.Properties)
                {
                    if ($DesiredValues.Properties.Key -contains $property.Key)
                    {
                        $managedProperties += $property
                    }
                }
                $CurrentValues.Properties = $managedProperties

                return [System.Tuple[Hashtable, Hashtable, Hashtable]]::new($DesiredValues, $CurrentValues, $ValuesToCheck)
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
            $ConnectionMode = $this.Connect('PNP')

            #Ensure the proper dependencies are installed in the current environment.
            Confirm-M365DSCDependencies

            #region Telemetry
            $this.AddTelemetry('Export')
            #endregion

            # Get all instances;
            $instances = Get-PnPUser | Where-Object -FilterScript { $_.PrincipalType -eq 'User' -and '' -ne $_.Email }
            $dscContent = [System.Text.StringBuilder]::new()
            Write-M365DSCHost -Message "`r`n" -DeferWrite
            $i = 1
            $this.ResourceCache['ExportMode'] = $true
            foreach ($instance in $Instances)
            {
                Write-M365DSCHost -Message "    |---[$i/$($Instances.Count)] $($instance.Email)" -DeferWrite
                $Params = @{
                    UserName = $instance.Email
                }

                $Results = $this.GetForExport($Params)
                if ($Results -is [System.Collections.Hashtable] -and $Results.Count -gt 1)
                {
                    if ($Results.Properties)
                    {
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
                    }

                    Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
                }
                else
                {
                    Write-M365DSCHost -Message $Global:M365DSCEmojiRedX -CommitWrite
                }

                $i++
            }

            $organization = ''
            $principal = '' # Principal represents the "NetBios" name of the tenant (e.g. the M365DSC part of M365DSC.onmicrosoft.com)
            $organization = Get-M365DSCOrganization -Credential $this.Credential -TenantId $this.Tenantid
            if ($organization.IndexOf('.') -gt 0)
            {
                $principal = $organization.Split('.')[0]
            }
            $dscContent = $dscContent.ToString()
            if ($dscContent.ToLower().Contains($organization.ToLower()) -or `
                    $dscContent.ToLower().Contains($principal.ToLower()))
            {
                $dscContent = $dscContent -ireplace [regex]::Escape('https://' + $principal + '.sharepoint.com/'), "https://`$(`$OrganizationName.Split('.')[0]).sharepoint.com/"
                $dscContent = $dscContent -ireplace [regex]::Escape('@' + $organization), "@`$(`$OrganizationName)"
            }

            return $dscContent
        }
        catch
        {
            $this.LogError($_, 'Error during Export:')

            throw
        }
    }
}

class MSFT_SPOUserProfilePropertyInstance
{
    [DscProperty(Mandatory)]
    [System.ComponentModel.Description('Name of the User Profile Property.')]
    [System.String] $Key

    [DscProperty()]
    [System.ComponentModel.Description('Value of the User Profile Property.')]
    [System.String] $Value
}
