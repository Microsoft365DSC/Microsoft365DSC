using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class PlacesDesk : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('The name of the building that contains the desk.')]
    [System.String] $Building

    [DscProperty()]
    [System.ComponentModel.Description('The name of the display device (for example, monitor or projector) that is available at the desk.')]
    [System.String] $DisplayDeviceName

    [DscProperty(Key)]
    [System.ComponentModel.Description('The name that is associated with the desk.')]
    [System.String] $DisplayName

    [DscProperty(Key)]
    [System.ComponentModel.Description('The name of the floor that contains the desk.')]
    [System.String] $Floor

    [DscProperty()]
    [System.ComponentModel.Description('Specifies the desk location in latitude, longitude, and (optionally) altitude coordinates.')]
    [MSFT_MicrosoftGraphOutlookGeoCoordinates] $GeoCoordinates

    [DscProperty()]
    [System.ComponentModel.Description('A state that indicates whether the desk is height adjustable. The possible values are: enabled, disabled.')]
    [ValidateSet('enabled', 'disabled')]
    [System.String] $HeightAdjustableState

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for the desk.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the desk is wheelchair accessible.')]
    [System.Nullable[System.Boolean]] $IsWheelChairAccessible

    [DscProperty()]
    [System.ComponentModel.Description('User-defined description of the desk.')]
    [System.String] $Label

    [DscProperty()]
    [System.ComponentModel.Description('The mode of the desk. The supported modes are assigned, reservable, drop-in and unavailable.')]
    [MSFT_MicrosoftGraphPlaceMode] $Mode

    [DscProperty()]
    [System.ComponentModel.Description('The phone number of the desk.')]
    [System.String] $Phone

    [DscProperty(Key)]
    [System.ComponentModel.Description('The name of the section that contains the desk.')]
    [System.String] $Section

    [DscProperty()]
    [System.ComponentModel.Description('Custom tags that are associated with the desk for categorization or filtering.')]
    [System.String[]] $Tags

    [DscProperty()]
    [System.ComponentModel.Description('Specify if the desk should exist.')]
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

    PlacesDesk() : base()
    {
        $this.ResourceCache['Sections'] = @{}
    }

    [PlacesDesk] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [PlacesDesk]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of Microsoft Places desk {$($this.DisplayName)}"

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
                    $getValue = Get-MgBetaPlaceAsDesk -PlaceId $this.Id `
                        -ErrorAction SilentlyContinue |
                        Where-Object -Property '@odata.type' -EQ '#microsoft.graph.desk'
                }

                if ($null -eq $getValue)
                {
                    [array] $desks = Get-MgBetaPlaceAsDesk -All -ErrorAction Stop |
                        Where-Object -Property DisplayName -EQ $this.DisplayName
                    foreach ($desk in $desks)
                    {
                        $parent = $this.GetSection($desk.ParentId)
                        if ($parent.DisplayName -eq $this.Section -and $parent.Floor -eq $this.Floor -and $parent.Building -eq $this.Building)
                        {
                            $getValue = $desk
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
                Write-Verbose -Message "No Microsoft Places desk with DisplayName {$($this.DisplayName)} was found"
                return $this.AsResult($nullResult)
            }

            Write-Verbose -Message "Found Microsoft Places desk with DisplayName {$($this.DisplayName)}"

            $parent = $this.GetSection($getValue.ParentId)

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

            $currentHeightAdjustableState = $getValue.HeightAdjustableState
            if ($currentHeightAdjustableState -eq 'unknown')
            {
                $currentHeightAdjustableState = $null
            }

            $result = @{
                Building               = $parent.Building
                DisplayDeviceName      = $getValue.DisplayDeviceName
                DisplayName            = $getValue.DisplayName
                Floor                  = $parent.Floor
                GeoCoordinates         = $complexGeoCoordinates
                HeightAdjustableState  = $currentHeightAdjustableState
                Id                     = $getValue.Id
                IsWheelChairAccessible = $getValue.IsWheelChairAccessible
                Label                  = $getValue.Label
                Mode                   = $complexMode
                Phone                  = $getValue.Phone
                Section                = $parent.DisplayName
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

        Write-Verbose -Message "Setting configuration of Microsoft Places desk {$($this.DisplayName)}"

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
            $boundParameters.Remove('Section') | Out-Null
            $boundParameters.Add('@odata.type', '#microsoft.graph.desk')

            if ($this.Ensure -eq 'Present' -and ($currentInstance.Ensure -eq 'Absent' -or $currentInstance.Section -ne $this.Section -or $currentInstance.Floor -ne $this.Floor -or $currentInstance.Building -ne $this.Building))
            {
                $parentSection = $null
                [array] $sections = Get-MgBetaPlaceAsSection -All -ErrorAction Stop |
                    Where-Object -Property DisplayName -EQ $this.Section
                foreach ($candidate in $sections)
                {
                    $parent = $this.GetSection($candidate.Id)
                    if ($parent.Floor -eq $this.Floor -and $parent.Building -eq $this.Building)
                    {
                        $parentSection = $candidate
                        break
                    }
                }
                if ($null -eq $parentSection)
                {
                    throw "The section {$($this.Section)} on the floor {$($this.Floor)} in the building {$($this.Building)} of the desk {$($this.DisplayName)} was not found. Microsoft Graph only lists sections when the Microsoft Places setting EnableBuildings is turned on."
                }
                $boundParameters.Add('parentId', $parentSection.Id)
            }

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating new Microsoft Places desk {$($this.DisplayName)}"

                New-MgBetaPlace -BodyParameter $boundParameters -ErrorAction Stop | Out-Null
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating Microsoft Places desk {$($this.DisplayName)}"

                Update-MgBetaPlace -PlaceId $currentInstance.Id -BodyParameter $boundParameters -ErrorAction Stop | Out-Null
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing Microsoft Places desk {$($this.DisplayName)}"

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
            [array] $exportedInstances = Get-MgBetaPlaceAsDesk -All -ErrorAction Stop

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

                $parent = $this.GetSection($exportedInstance.ParentId)
                $Params = @{
                    Id          = $exportedInstance.Id
                    Building    = $parent.Building
                    DisplayName = $exportedInstance.DisplayName
                    Floor       = $parent.Floor
                    Section     = $parent.DisplayName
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
                    -NoEscape @('GeoCoordinates', 'Mode')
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

    hidden [System.Collections.Hashtable] GetSection([System.String] $Id)
    {
        if (-not $this.ResourceCache['Sections'].ContainsKey($Id))
        {
            $place = Get-MgBetaPlaceAsSection -PlaceId $Id -ErrorAction Stop
            $parentFloor = Get-MgBetaPlaceAsFloor -PlaceId $place.ParentId -ErrorAction Stop
            $this.ResourceCache['Sections'][$Id] = @{
                Building    = (Get-MgBetaPlaceAsBuilding -PlaceId $parentFloor.ParentId -ErrorAction Stop).DisplayName
                DisplayName = $place.DisplayName
                Floor       = $parentFloor.DisplayName
            }
        }

        return $this.ResourceCache['Sections'][$Id]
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
