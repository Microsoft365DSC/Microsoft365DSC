using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class PlacesSection : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The name of the building that contains the section.')]
    [System.String] $Building

    [DscProperty(Key)]
    [System.ComponentModel.Description('The name that is associated with the section.')]
    [System.String] $DisplayName

    [DscProperty(Key)]
    [System.ComponentModel.Description('The name of the floor that contains the section.')]
    [System.String] $Floor

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the section location in latitude, longitude, and (optionally) altitude coordinates.')]
    [MSFT_MicrosoftGraphOutlookGeoCoordinates] $GeoCoordinates

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for the section.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the section is wheelchair accessible.')]
    [System.Nullable[System.Boolean]] $IsWheelChairAccessible

    [DscProperty()]
    [System.ComponentModel.Description('User-defined description of the section.')]
    [System.String] $Label

    [DscProperty()]
    [System.ComponentModel.Description('The phone number of the section.')]
    [System.String] $Phone

    [DscProperty()]
    [System.ComponentModel.Description('Custom tags that are associated with the section for categorization or filtering.')]
    [System.String[]] $Tags

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the section should exist.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials for the Microsoft Graph delegated permissions.')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID tenant used for authentication.')]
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

    PlacesSection() : base()
    {
        $this.ResourceCache['Buildings'] = @{}
        $this.ResourceCache['Floors'] = @{}
    }

    [PlacesSection] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [PlacesSection]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of Microsoft Places section {$($this.DisplayName)}"

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            Confirm-M365DSCDependencies

            $this.AddTelemetry('Get')

            $nullResult = $this.GetBoundParameters()
            $nullResult.Ensure = 'Absent'

            if (-not $this.ExportedInstance -or $this.ExportedInstance.Id -ne $this.Id)
            {
                $getValue = $null
                if (-not [System.String]::IsNullOrEmpty($this.Id))
                {
                    $getValue = Get-MgBetaPlaceAsSection -PlaceId $this.Id `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue)
                {
                    [array] $sections = Get-MgBetaPlaceAsSection -All -ErrorAction Stop |
                        Where-Object -Property DisplayName -EQ $this.DisplayName
                    foreach ($section in $sections)
                    {
                        $parentFloor = $this.GetFloor($section.ParentId)
                        if ($parentFloor.DisplayName -eq $this.Floor -and $parentFloor.Building -eq $this.Building)
                        {
                            $getValue = $section
                            break
                        }
                    }
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            if ($null -eq $getValue)
            {
                Write-Verbose -Message "No Microsoft Places section with DisplayName {$($this.DisplayName)} was found"
                return $this.AsResult($nullResult)
            }

            Write-Verbose -Message "Found Microsoft Places section with DisplayName {$($this.DisplayName)}"

            $parentFloor = $this.GetFloor($getValue.ParentId)

            $complexGeoCoordinates = [ordered]@{}
            $complexGeoCoordinates.Add('Altitude', $getValue.GeoCoordinates.altitude)
            $complexGeoCoordinates.Add('Latitude', $getValue.GeoCoordinates.latitude)
            $complexGeoCoordinates.Add('Longitude', $getValue.GeoCoordinates.longitude)
            if ($complexGeoCoordinates.values.Where({ $null -ne $_ }).Count -eq 0)
            {
                $complexGeoCoordinates = $null
            }

            $result = @{
                Building               = $parentFloor.Building
                DisplayName            = $getValue.DisplayName
                Floor                  = $parentFloor.DisplayName
                GeoCoordinates         = $complexGeoCoordinates
                Id                     = $getValue.Id
                IsWheelChairAccessible = $getValue.IsWheelChairAccessible
                Label                  = $getValue.Label
                Phone                  = $getValue.Phone
                Tags                   = $getValue.Tags
                Ensure                 = 'Present'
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

        Write-Verbose -Message "Setting configuration of Microsoft Places section {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $currentInstance = $this.Get().ToHashtable()

            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

            $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters
            $boundParameters.Remove('Id') | Out-Null
            $boundParameters.Remove('Building') | Out-Null
            $boundParameters.Remove('Floor') | Out-Null
            $boundParameters.Add('@odata.type', '#microsoft.graph.section')

            if ($this.Ensure -eq 'Present' -and ($currentInstance.Ensure -eq 'Absent' -or $currentInstance.Floor -ne $this.Floor -or $currentInstance.Building -ne $this.Building))
            {
                $parentFloor = $null
                [array] $floors = Get-MgBetaPlaceAsFloor -All -ErrorAction Stop |
                    Where-Object -Property DisplayName -EQ $this.Floor
                foreach ($candidate in $floors)
                {
                    if ($this.GetFloor($candidate.Id).Building -eq $this.Building)
                    {
                        $parentFloor = $candidate
                        break
                    }
                }
                if ($null -eq $parentFloor)
                {
                    throw "The floor {$($this.Floor)} in the building {$($this.Building)} of the section {$($this.DisplayName)} was not found. Microsoft Graph only lists floors when the Microsoft Places setting EnableBuildings is turned on."
                }
                $boundParameters.Add('parentId', $parentFloor.Id)
            }

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating new Microsoft Places section {$($this.DisplayName)}"

                New-MgBetaPlace -BodyParameter $boundParameters -ErrorAction Stop | Out-Null
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating Microsoft Places section {$($this.DisplayName)}"

                Update-MgBetaPlace -PlaceId $currentInstance.Id -BodyParameter $boundParameters -ErrorAction Stop | Out-Null
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing Microsoft Places section {$($this.DisplayName)}"

                Remove-MgBetaPlace -PlaceId $currentInstance.Id -ErrorAction Stop | Out-Null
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

    [string] Export()
    {
        if ($this.RequiresPowerShellCore())
        {
            return [string] $this.InvokeInPowerShellCore('Export')
        }

        $ConnectionMode = $this.Connect('MicrosoftGraph')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            [array] $exportedInstances = Get-MgBetaPlaceAsSection -All -ErrorAction Stop

            $dscContent = [System.Text.StringBuilder]::new()
            $i = 1

            if ($exportedInstances.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }

            foreach ($exportedInstance in $exportedInstances)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                Write-M365DSCHost -Message "    |---[$i/$($exportedInstances.Count)] $($exportedInstance.DisplayName)" -DeferWrite

                $parentFloor = $this.GetFloor($exportedInstance.ParentId)
                $Params = @{
                    Id          = $exportedInstance.Id
                    Building    = $parentFloor.Building
                    DisplayName = $exportedInstance.DisplayName
                    Floor       = $parentFloor.DisplayName
                }

                $this.ExportedInstance = $exportedInstance
                $Results = $this.GetForExport($Params)

                if ($null -ne $Results.GeoCoordinates)
                {
                    $complexTypeStringResult = Get-M365DSCDRGComplexTypeToString `
                        -ComplexObject $Results.GeoCoordinates `
                        -CIMInstanceName 'MSFT_MicrosoftGraphOutlookGeoCoordinates'
                    if (-not [System.String]::IsNullOrWhiteSpace($complexTypeStringResult))
                    {
                        $Results.GeoCoordinates = $complexTypeStringResult
                    }
                    else
                    {
                        $Results.Remove('GeoCoordinates') | Out-Null
                    }
                }
                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -NoEscape @('GeoCoordinates')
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
            Write-M365DSCHost -Message $Global:M365DSCEmojiRedX

            $this.LogError($_, 'Error during Export:')

            throw
        }
    }

    hidden [System.String] GetBuildingName([System.String] $Id)
    {
        if (-not $this.ResourceCache['Buildings'].ContainsKey($Id))
        {
            $this.ResourceCache['Buildings'][$Id] = (Get-MgBetaPlaceAsBuilding -PlaceId $Id -ErrorAction Stop).DisplayName
        }

        return $this.ResourceCache['Buildings'][$Id]
    }

    hidden [System.Collections.Hashtable] GetFloor([System.String] $Id)
    {
        if (-not $this.ResourceCache['Floors'].ContainsKey($Id))
        {
            $place = Get-MgBetaPlaceAsFloor -PlaceId $Id -ErrorAction Stop
            $this.ResourceCache['Floors'][$Id] = @{
                Building    = $this.GetBuildingName($place.ParentId)
                DisplayName = $place.DisplayName
            }
        }

        return $this.ResourceCache['Floors'][$Id]
    }
}

class MSFT_MicrosoftGraphOutlookGeoCoordinates
{
    [DscProperty()]
    [System.ComponentModel.Description('The altitude of the location.')]
    [System.Nullable[System.Double]] $Altitude

    [DscProperty()]
    [System.ComponentModel.Description('The latitude of the location.')]
    [System.Nullable[System.Double]] $Latitude

    [DscProperty()]
    [System.ComponentModel.Description('The longitude of the location.')]
    [System.Nullable[System.Double]] $Longitude
}
