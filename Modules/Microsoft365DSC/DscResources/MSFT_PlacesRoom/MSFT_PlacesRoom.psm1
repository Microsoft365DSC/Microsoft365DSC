using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class PlacesRoom : M365DSCResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('The street address of the room.')]
    [MSFT_MicrosoftGraphPhysicalAddress] $Address

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the name of the audio device in the room.')]
    [System.String] $AudioDeviceName

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the building name or building number that the room is in.')]
    [System.String] $Building

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the capacity of the room.')]
    [System.Nullable[System.Int32]] $Capacity

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the name of the display device in the room.')]
    [System.String] $DisplayDeviceName

    [DscProperty()]
    [System.ComponentModel.Description('The name associated with the room. Required to create the room.')]
    [System.String] $DisplayName

    [DscProperty(Key)]
    [System.ComponentModel.Description('Email address of the room.')]
    [System.String] $EmailAddress

    [DscProperty()]
    [System.ComponentModel.Description('Specifies a descriptive label for the floor, for example, P.')]
    [System.String] $FloorLabel

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the floor number that the room is on.')]
    [System.Nullable[System.Int32]] $FloorNumber

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the room location in latitude, longitude, and optionally, altitude coordinates.')]
    [MSFT_MicrosoftGraphOutlookGeoCoordinates] $GeoCoordinates

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the room is configured with the Microsoft Teams Rooms system.')]
    [System.Nullable[System.Boolean]] $IsTeamsEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Specifies whether the room is wheelchair accessible.')]
    [System.Nullable[System.Boolean]] $IsWheelChairAccessible

    [DscProperty()]
    [System.ComponentModel.Description('Specifies a descriptive label for the room, for example, a number or name.')]
    [System.String] $Label

    [DscProperty()]
    [System.ComponentModel.Description('Specifies a nickname for the room, for example, "conf room".')]
    [System.String] $Nickname

    [DscProperty()]
    [System.ComponentModel.Description('The name of the Microsoft Places building that contains the room. Required to create the room.')]
    [System.String] $ParentBuilding

    [DscProperty()]
    [System.ComponentModel.Description('The name of the Microsoft Places floor that contains the room. Required to create the room.')]
    [System.String] $ParentFloor

    [DscProperty()]
    [System.ComponentModel.Description('The name of the Microsoft Places section that contains the room.')]
    [System.String] $ParentSection

    [DscProperty()]
    [System.ComponentModel.Description('The phone number of the room.')]
    [System.String] $Phone

    [DscProperty()]
    [System.ComponentModel.Description('Specifies other features of the room, for example, details like the type of view or furniture type.')]
    [System.String[]] $Tags

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the name of the video device in the room.')]
    [System.String] $VideoDeviceName

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the room should exist.')]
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

    PlacesRoom() : base()
    {
        $this.ResourceCache['Parents'] = @{}
    }

    [PlacesRoom] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [PlacesRoom]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of Microsoft Places room {$($this.EmailAddress)}"

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            Confirm-M365DSCDependencies

            $this.AddTelemetry('Get')

            $nullResult = $this.GetBoundParameters()
            $nullResult.Ensure = 'Absent'

            if (-not $this.ExportedInstance -or $this.ExportedInstance.EmailAddress -ne $this.EmailAddress)
            {
                $getValue = Get-MgBetaPlaceAsRoom -PlaceId $this.EmailAddress `
                    -ErrorAction SilentlyContinue |
                    Where-Object -Property '@odata.type' -EQ '#microsoft.graph.room'

                if ($null -eq $getValue)
                {
                    $getValue = Get-MgBetaPlaceAsRoom -All -ErrorAction Stop |
                        Where-Object -Property EmailAddress -EQ $this.EmailAddress
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            if ($null -eq $getValue)
            {
                Write-Verbose -Message "No Microsoft Places room with EmailAddress {$($this.EmailAddress)} was found"
                return $this.AsResult($nullResult)
            }

            Write-Verbose -Message "Found Microsoft Places room with EmailAddress {$($this.EmailAddress)}"

            $parent = $this.GetParent($getValue.ParentId)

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

            $result = @{
                Address                = $complexAddress
                AudioDeviceName        = $getValue.AudioDeviceName
                Building               = $getValue.Building
                Capacity               = $getValue.Capacity
                DisplayDeviceName      = $getValue.DisplayDeviceName
                DisplayName            = $getValue.DisplayName
                EmailAddress           = $getValue.EmailAddress
                FloorLabel             = $getValue.FloorLabel
                FloorNumber            = $getValue.FloorNumber
                GeoCoordinates         = $complexGeoCoordinates
                IsTeamsEnabled         = $getValue.IsTeamsEnabled
                IsWheelChairAccessible = $getValue.IsWheelChairAccessible
                Label                  = $getValue.Label
                Nickname               = $getValue.Nickname
                ParentBuilding         = $parent.Building
                ParentFloor            = $parent.Floor
                ParentSection          = $parent.Section
                Phone                  = $getValue.Phone
                Tags                   = $getValue.Tags
                VideoDeviceName        = $getValue.VideoDeviceName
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

        Write-Verbose -Message "Setting configuration of Microsoft Places room {$($this.EmailAddress)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            $currentInstance = $this.Get().ToHashtable()

            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

            $isParentChanged = $currentInstance.Ensure -eq 'Absent'
            $parentNames = @{}
            foreach ($propertyName in @('ParentBuilding', 'ParentFloor', 'ParentSection'))
            {
                $parentNames[$propertyName] = $currentInstance.$propertyName
                if ($boundParameters.ContainsKey($propertyName))
                {
                    $parentNames[$propertyName] = $boundParameters.$propertyName
                    if ("$($currentInstance.$propertyName)" -ne $boundParameters.$propertyName)
                    {
                        $isParentChanged = $true
                    }
                    $boundParameters.Remove($propertyName) | Out-Null
                }
            }

            $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters
            $boundParameters.Remove('EmailAddress') | Out-Null
            $boundParameters.Add('@odata.type', '#microsoft.graph.room')

            if ($this.Ensure -eq 'Present' -and $isParentChanged)
            {
                $boundParameters.Add('parentId', $this.FindParentId($parentNames.ParentBuilding, $parentNames.ParentFloor, $this.ParentSection))
            }

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating new Microsoft Places room {$($this.EmailAddress)}"

                # The endpoint rejects some of the properties on creation.
                $createParameters = @{
                    '@odata.type' = '#microsoft.graph.room'
                    displayName   = $this.DisplayName
                    emailAddress  = $this.EmailAddress
                    parentId      = $boundParameters.parentId
                }
                New-MgBetaPlace -BodyParameter $createParameters -ErrorAction Stop | Out-Null
            }

            if ($this.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating Microsoft Places room {$($this.EmailAddress)}"

                Update-MgBetaPlace -PlaceId $this.EmailAddress -BodyParameter $boundParameters -ErrorAction Stop | Out-Null
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing Microsoft Places room {$($this.EmailAddress)}"

                # The endpoint accepts only the identifier for a removal.
                $place = Get-MgBetaPlaceAsRoom -PlaceId $this.EmailAddress -ErrorAction Stop
                Remove-MgBetaPlace -PlaceId $place.Id -ErrorAction Stop | Out-Null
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
            [array] $exportedInstances = Get-MgBetaPlaceAsRoom -All -ErrorAction Stop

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
                    EmailAddress = $exportedInstance.EmailAddress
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
                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -NoEscape @('Address', 'GeoCoordinates')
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

    hidden [System.Collections.Hashtable] GetParent([System.String] $Id)
    {
        if ([System.String]::IsNullOrEmpty($Id))
        {
            return @{}
        }

        if (-not $this.ResourceCache['Parents'].ContainsKey($Id))
        {
            $parent = @{}
            $place = Get-MgBetaPlaceAsSection -PlaceId $Id -ErrorAction Stop
            if ($place.'@odata.type' -eq '#microsoft.graph.section')
            {
                $parent.Section = $place.DisplayName
                $place = Get-MgBetaPlaceAsFloor -PlaceId $place.ParentId -ErrorAction Stop
            }
            $parent.Floor = $place.DisplayName
            $parent.Building = (Get-MgBetaPlaceAsBuilding -PlaceId $place.ParentId -ErrorAction Stop).DisplayName
            $this.ResourceCache['Parents'][$Id] = $parent
        }

        return $this.ResourceCache['Parents'][$Id]
    }

    hidden [System.String] FindParentId([System.String] $BuildingName, [System.String] $FloorName, [System.String] $SectionName)
    {
        if ([System.String]::IsNullOrEmpty($SectionName))
        {
            [array] $candidates = Get-MgBetaPlaceAsFloor -All -ErrorAction Stop |
                Where-Object -Property DisplayName -EQ $FloorName
        }
        else
        {
            [array] $candidates = Get-MgBetaPlaceAsSection -All -ErrorAction Stop |
                Where-Object -Property DisplayName -EQ $SectionName
        }

        foreach ($candidate in $candidates)
        {
            $parent = $this.GetParent($candidate.Id)
            if ($parent.Floor -eq $FloorName -and $parent.Building -eq $BuildingName)
            {
                return $candidate.Id
            }
        }

        throw "The parent of the room {$($this.EmailAddress)} with the building {$BuildingName}, the floor {$FloorName} and the section {$SectionName} was not found. Microsoft Graph only lists floors and sections when the Microsoft Places setting EnableBuildings is turned on."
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
