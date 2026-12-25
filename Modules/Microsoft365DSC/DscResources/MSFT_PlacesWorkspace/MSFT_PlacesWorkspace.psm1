using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class PlacesWorkspace : M365DSCResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('The physical address of the workspace, including the street, city, state, country or region, and postal code.')]
    [MSFT_MicrosoftGraphPhysicalAddress] $Address

    [DscProperty()]
    [System.ComponentModel.Description('The name or identifier of the building where the workspace is located.')]
    [System.String] $Building

    [DscProperty()]
    [System.ComponentModel.Description('The maximum number of individual desks within a workspace.')]
    [System.Nullable[System.Int32]] $Capacity

    [DscProperty()]
    [System.ComponentModel.Description('The name of the display device (for example, monitor or projector) that is available in the workspace.')]
    [System.String] $DisplayDeviceName

    [DscProperty()]
    [System.ComponentModel.Description('The name that is associated with the workspace. Required to create the workspace.')]
    [System.String] $DisplayName

    [DscProperty(Key)]
    [System.ComponentModel.Description('The email address that is associated with the workspace. This email address is used for booking.')]
    [System.String] $EmailAddress

    [DscProperty()]
    [System.ComponentModel.Description('A human-readable label for the floor, for example, Ground Floor.')]
    [System.String] $FloorLabel

    [DscProperty()]
    [System.ComponentModel.Description('The numeric floor level within the building. For example, 1 for first floor, 2 for second floor, and so on.')]
    [System.Nullable[System.Int32]] $FloorNumber

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the workspace location in latitude, longitude, and (optionally) altitude coordinates.')]
    [MSFT_MicrosoftGraphOutlookGeoCoordinates] $GeoCoordinates

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the workspace is wheelchair accessible.')]
    [System.Nullable[System.Boolean]] $IsWheelChairAccessible

    [DscProperty()]
    [System.ComponentModel.Description('User-defined description of the workspace.')]
    [System.String] $Label

    [DscProperty()]
    [System.ComponentModel.Description('The mode for a workspace. The supported modes are reservable, drop-in and unavailable.')]
    [MSFT_MicrosoftGraphPlaceMode] $Mode

    [DscProperty()]
    [System.ComponentModel.Description('A short, friendly name for the workspace, often used for easier identification or display in the UI.')]
    [System.String] $Nickname

    [DscProperty()]
    [System.ComponentModel.Description('The name of the Microsoft Places building that contains the workspace. Required to create the workspace.')]
    [System.String] $ParentBuilding

    [DscProperty()]
    [System.ComponentModel.Description('The name of the Microsoft Places floor that contains the workspace. Required to create the workspace.')]
    [System.String] $ParentFloor

    [DscProperty()]
    [System.ComponentModel.Description('The name of the Microsoft Places section that contains the workspace. Required to create the workspace.')]
    [System.String] $ParentSection

    [DscProperty()]
    [System.ComponentModel.Description('The phone number of the workspace.')]
    [System.String] $Phone

    [DscProperty()]
    [System.ComponentModel.Description('Custom tags that are associated with the workspace for categorization or filtering.')]
    [System.String[]] $Tags

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the workspace should exist.')]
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

    PlacesWorkspace() : base()
    {
        $this.ResourceCache['Parents'] = @{}
    }

    [PlacesWorkspace] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [PlacesWorkspace]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of Microsoft Places workspace {$($this.EmailAddress)}"

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            Confirm-M365DSCDependencies

            $this.AddTelemetry('Get')

            $nullResult = $this.GetBoundParameters()
            $nullResult.Ensure = 'Absent'

            if (-not $this.ExportedInstance -or $this.ExportedInstance.EmailAddress -ne $this.EmailAddress)
            {
                $getValue = Get-MgBetaPlaceAsWorkspace -PlaceId $this.EmailAddress `
                    -ErrorAction SilentlyContinue |
                    Where-Object -Property '@odata.type' -EQ '#microsoft.graph.workspace'

                if ($null -eq $getValue)
                {
                    $getValue = Get-MgBetaPlaceAsWorkspace -All -ErrorAction Stop |
                        Where-Object -Property EmailAddress -EQ $this.EmailAddress
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            if ($null -eq $getValue)
            {
                Write-Verbose -Message "No Microsoft Places workspace with EmailAddress {$($this.EmailAddress)} was found"
                return $this.AsResult($nullResult)
            }

            Write-Verbose -Message "Found Microsoft Places workspace with EmailAddress {$($this.EmailAddress)}"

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

            $complexMode = [ordered]@{}
            $complexMode.Add('AssignedUserEmailAddress', $getValue.Mode.assignedUserEmailAddress)
            $complexMode.Add('odataType', $getValue.Mode.'@odata.type')
            $complexMode.Add('Reason', $getValue.Mode.reason)
            if ($complexMode.values.Where({ $null -ne $_ }).Count -eq 0)
            {
                $complexMode = $null
            }

            $result = @{
                Address                = $complexAddress
                Building               = $getValue.Building
                Capacity               = $getValue.Capacity
                DisplayDeviceName      = $getValue.DisplayDeviceName
                DisplayName            = $getValue.DisplayName
                EmailAddress           = $getValue.EmailAddress
                FloorLabel             = $getValue.FloorLabel
                FloorNumber            = $getValue.FloorNumber
                GeoCoordinates         = $complexGeoCoordinates
                IsWheelChairAccessible = $getValue.IsWheelChairAccessible
                Label                  = $getValue.Label
                Mode                   = $complexMode
                Nickname               = $getValue.Nickname
                ParentBuilding         = $parent.Building
                ParentFloor            = $parent.Floor
                ParentSection          = $parent.Section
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

        Write-Verbose -Message "Setting configuration of Microsoft Places workspace {$($this.EmailAddress)}"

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
            $boundParameters.Add('@odata.type', '#microsoft.graph.workspace')

            if ($this.Ensure -eq 'Present' -and $isParentChanged)
            {
                $boundParameters.Add('parentId', $this.FindParentId($parentNames.ParentBuilding, $parentNames.ParentFloor, $parentNames.ParentSection))
            }

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating new Microsoft Places workspace {$($this.EmailAddress)}"

                # The endpoint rejects some of the properties on creation.
                $createParameters = @{
                    '@odata.type' = '#microsoft.graph.workspace'
                    displayName   = $this.DisplayName
                    emailAddress  = $this.EmailAddress
                    parentId      = $boundParameters.parentId
                }
                New-MgBetaPlace -BodyParameter $createParameters -ErrorAction Stop | Out-Null
            }

            if ($this.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating Microsoft Places workspace {$($this.EmailAddress)}"

                Update-MgBetaPlace -PlaceId $this.EmailAddress -BodyParameter $boundParameters -ErrorAction Stop | Out-Null
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing Microsoft Places workspace {$($this.EmailAddress)}"

                # The endpoint accepts only the identifier for a removal.
                $place = Get-MgBetaPlaceAsWorkspace -PlaceId $this.EmailAddress -ErrorAction Stop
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
            [array] $exportedInstances = Get-MgBetaPlaceAsWorkspace -All -ErrorAction Stop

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

                if ($null -ne $Results.Mode)
                {
                    $complexTypeStringResult = Get-M365DSCDRGComplexTypeToString `
                        -ComplexObject $Results.Mode `
                        -CIMInstanceName 'MSFT_MicrosoftGraphPlaceMode'
                    if (-not [System.String]::IsNullOrWhiteSpace($complexTypeStringResult))
                    {
                        $Results.Mode = $complexTypeStringResult
                    }
                    else
                    {
                        $Results.Remove('Mode') | Out-Null
                    }
                }
                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential `
                    -NoEscape @('Address', 'GeoCoordinates', 'Mode')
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
            $section = Get-MgBetaPlaceAsSection -PlaceId $Id -ErrorAction Stop
            $floor = Get-MgBetaPlaceAsFloor -PlaceId $section.ParentId -ErrorAction Stop
            $this.ResourceCache['Parents'][$Id] = @{
                Building = (Get-MgBetaPlaceAsBuilding -PlaceId $floor.ParentId -ErrorAction Stop).DisplayName
                Floor    = $floor.DisplayName
                Section  = $section.DisplayName
            }
        }

        return $this.ResourceCache['Parents'][$Id]
    }

    hidden [System.String] FindParentId([System.String] $BuildingName, [System.String] $FloorName, [System.String] $SectionName)
    {
        [array] $candidates = Get-MgBetaPlaceAsSection -All -ErrorAction Stop |
            Where-Object -Property DisplayName -EQ $SectionName
        foreach ($candidate in $candidates)
        {
            $parent = $this.GetParent($candidate.Id)
            if ($parent.Floor -eq $FloorName -and $parent.Building -eq $BuildingName)
            {
                return $candidate.Id
            }
        }

        throw "The section {$SectionName} on the floor {$FloorName} in the building {$BuildingName} of the workspace {$($this.EmailAddress)} was not found. Microsoft Graph only lists sections when the Microsoft Places setting EnableBuildings is turned on."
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

class MSFT_MicrosoftGraphPlaceMode
{
    [DscProperty()]
    [System.ComponentModel.Description('The email address of the user that the place is assigned to. Only applies to desks in the assigned mode.')]
    [System.String] $AssignedUserEmailAddress

    [DscProperty()]
    [System.ComponentModel.Description('The reason that marks the place as unavailable. Required for the unavailable mode.')]
    [System.String] $Reason

    [DscProperty()]
    [System.ComponentModel.Description('The type of the mode.')]
    [ValidateSet('#microsoft.graph.assignedPlaceMode', '#microsoft.graph.reservablePlaceMode', '#microsoft.graph.dropInPlaceMode', '#microsoft.graph.unavailablePlaceMode')]
    [System.String] $odataType
}
