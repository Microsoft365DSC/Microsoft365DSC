using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class PlacesBuilding : M365DSCResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('The physical address of the place, including the street, city, state, country or region, and postal code.')]
    [MSFT_MicrosoftGraphPhysicalAddress] $Address

    [DscProperty(Key)]
    [System.ComponentModel.Description('The name that is associated with the building.')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the building location in latitude, longitude, and (optionally) altitude coordinates.')]
    [MSFT_MicrosoftGraphOutlookGeoCoordinates] $GeoCoordinates

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for the building.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the building is wheelchair accessible.')]
    [System.Nullable[System.Boolean]] $IsWheelChairAccessible

    [DscProperty()]
    [System.ComponentModel.Description('User-defined description of the building.')]
    [System.String] $Label

    [DscProperty()]
    [System.ComponentModel.Description('The phone number of the building.')]
    [System.String] $Phone

    [DscProperty()]
    [System.ComponentModel.Description('A set of links to external resources that are associated with the building.')]
    [MSFT_MicrosoftGraphResourceLink[]] $ResourceLinks

    [DscProperty()]
    [System.ComponentModel.Description('Custom tags that are associated with the building for categorization or filtering.')]
    [System.String[]] $Tags

    [DscProperty()]
    [System.ComponentModel.Description('A state that indicates whether the building has Wi-Fi. The possible values are: enabled, disabled.')]
    [ValidateSet('enabled', 'disabled')]
    [System.String] $WifiState

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the building should exist.')]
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

    [PlacesBuilding] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [PlacesBuilding]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of Microsoft Places building {$($this.DisplayName)}"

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
                    $getValue = Get-MgBetaPlaceAsBuilding -PlaceId $this.Id `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue)
                {
                    $getValue = Get-MgBetaPlaceAsBuilding -All -ErrorAction Stop |
                        Where-Object -Property DisplayName -EQ $this.DisplayName |
                        Select-Object -First 1
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            if ($null -eq $getValue)
            {
                Write-Verbose -Message "No Microsoft Places building with DisplayName {$($this.DisplayName)} was found"
                return $this.AsResult($nullResult)
            }

            Write-Verbose -Message "Found Microsoft Places building with DisplayName {$($this.DisplayName)}"

            $complexAddress = [ordered]@{}
            $complexAddress.Add('City', $getValue.Address.city)
            $complexAddress.Add('CountryOrRegion', $getValue.Address.countryOrRegion)
            $complexAddress.Add('PostalCode', $getValue.Address.postalCode)
            $complexAddress.Add('State', $getValue.Address.state)
            $complexAddress.Add('Street', $getValue.Address.street)
            if ($complexAddress.values.Where({ $null -ne $_ }).Count -eq 0)
            {
                $complexAddress = $null
            }

            $complexGeoCoordinates = [ordered]@{}
            $complexGeoCoordinates.Add('Altitude', $getValue.GeoCoordinates.altitude)
            $complexGeoCoordinates.Add('Latitude', $getValue.GeoCoordinates.latitude)
            $complexGeoCoordinates.Add('Longitude', $getValue.GeoCoordinates.longitude)
            if ($complexGeoCoordinates.values.Where({ $null -ne $_ }).Count -eq 0)
            {
                $complexGeoCoordinates = $null
            }

            $complexResourceLinks = @()
            foreach ($currentResourceLinks in $getValue.ResourceLinks)
            {
                $myResourceLinks = [ordered]@{}
                $myResourceLinks.Add('LinkType', $currentResourceLinks.linkType)
                $myResourceLinks.Add('Name', $currentResourceLinks.name)
                $myResourceLinks.Add('Value', $currentResourceLinks.value)
                if ($myResourceLinks.values.Where({ $null -ne $_ }).Count -gt 0)
                {
                    $complexResourceLinks += $myResourceLinks
                }
            }

            $currentWifiState = $getValue.WifiState
            if ($currentWifiState -eq 'unknown')
            {
                $currentWifiState = $null
            }

            $result = @{
                Address                = $complexAddress
                DisplayName            = $getValue.DisplayName
                GeoCoordinates         = $complexGeoCoordinates
                Id                     = $getValue.Id
                IsWheelChairAccessible = $getValue.IsWheelChairAccessible
                Label                  = $getValue.Label
                Phone                  = $getValue.Phone
                ResourceLinks          = [Array]$complexResourceLinks
                Tags                   = $getValue.Tags
                WifiState              = $currentWifiState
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

        Write-Verbose -Message "Setting configuration of Microsoft Places building {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $currentInstance = $this.Get().ToHashtable()

            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

            $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters
            $boundParameters.Remove('Id') | Out-Null
            $boundParameters.Add('@odata.type', '#microsoft.graph.building')

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating new Microsoft Places building {$($this.DisplayName)}"

                $buildingId = (New-MgBetaPlace -BodyParameter $boundParameters -ErrorAction Stop).Id

                # Graph creates buildings that it does not list while EnableBuildings is turned off. Each further run would create a duplicate.
                $isListed = Wait-M365DSCCondition -Description "listing of the building {$($this.DisplayName)}" -ScriptBlock {
                    $buildingId -in (Get-MgBetaPlaceAsBuilding -All -ErrorAction Stop).Id
                }
                if (-not $isListed)
                {
                    Remove-MgBetaPlace -PlaceId $buildingId -ErrorAction Stop | Out-Null
                    throw "The building {$($this.DisplayName)} was removed again because Microsoft Graph does not list it. Turn on the Microsoft Places setting EnableBuildings and wait until the change takes effect."
                }
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating Microsoft Places building {$($this.DisplayName)}"

                Update-MgBetaPlace -PlaceId $currentInstance.Id -BodyParameter $boundParameters -ErrorAction Stop | Out-Null
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing Microsoft Places building {$($this.DisplayName)}"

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
            [array] $exportedInstances = Get-MgBetaPlaceAsBuilding -All -ErrorAction Stop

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

                $Params = @{
                    Id          = $exportedInstance.Id
                    DisplayName = $exportedInstance.DisplayName
                }

                $this.ExportedInstance = $exportedInstance
                $Results = $this.GetForExport($Params)

                if ($null -ne $Results.Address)
                {
                    $complexTypeStringResult = Get-M365DSCDRGComplexTypeToString `
                        -ComplexObject $Results.Address `
                        -CIMInstanceName 'MSFT_MicrosoftGraphPhysicalAddress'
                    if (-not [System.String]::IsNullOrWhiteSpace($complexTypeStringResult))
                    {
                        $Results.Address = $complexTypeStringResult
                    }
                    else
                    {
                        $Results.Remove('Address') | Out-Null
                    }
                }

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

                if ($null -ne $Results.ResourceLinks)
                {
                    $complexTypeStringResult = Get-M365DSCDRGComplexTypeToString `
                        -ComplexObject $Results.ResourceLinks `
                        -CIMInstanceName 'MSFT_MicrosoftGraphResourceLink'
                    if (-not [System.String]::IsNullOrWhiteSpace($complexTypeStringResult))
                    {
                        $Results.ResourceLinks = $complexTypeStringResult
                    }
                    else
                    {
                        $Results.Remove('ResourceLinks') | Out-Null
                    }
                }
                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -NoEscape @('Address', 'GeoCoordinates', 'ResourceLinks')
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
}

class MSFT_MicrosoftGraphPhysicalAddress
{
    [DscProperty()]
    [System.ComponentModel.Description('The city.')]
    [System.String] $City

    [DscProperty()]
    [System.ComponentModel.Description('The country or region as a two-letter ISO 3166-1 country code, for example, ''US''.')]
    [System.String] $CountryOrRegion

    [DscProperty()]
    [System.ComponentModel.Description('The postal code.')]
    [System.String] $PostalCode

    [DscProperty()]
    [System.ComponentModel.Description('The state.')]
    [System.String] $State

    [DscProperty()]
    [System.ComponentModel.Description('The street.')]
    [System.String] $Street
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

class MSFT_MicrosoftGraphResourceLink
{
    [DscProperty()]
    [System.ComponentModel.Description('Type of link. The possible value is: url.')]
    [ValidateSet('url')]
    [System.String] $LinkType

    [DscProperty()]
    [System.ComponentModel.Description('The link text that is visible in the Places app. The maximum length is 200 characters.')]
    [System.String] $Name

    [DscProperty()]
    [System.ComponentModel.Description('The URL of the resource link. The maximum length is 200 characters.')]
    [System.String] $Value
}
