using module ..\_Base\M365DSCResourceBase.psm1
using module ..\_Base\M365DSCComplexTypes.psm1

[DscResource()]
class IntuneDeviceCoManagementAuthority : M365DSCIntuneResourceBase
{
    [DscProperty()]
    [System.ComponentModel.Description('Represents the assignment to the Intune policy.')]
    [MSFT_DeviceManagementConfigurationPolicyAssignments[]] $Assignments

    [DscProperty()]
    [System.ComponentModel.Description('CoManagement Authority configuration ConfigurationManagerAgentCommandLineArgument')]
    [System.String] $ConfigurationManagerAgentCommandLineArgument

    [DscProperty()]
    [System.ComponentModel.Description('The description of the device enrollment configuration')]
    [System.String] $Description

    [DscProperty(Key)]
    [System.ComponentModel.Description('The display name of the device enrollment configuration')]
    [System.String] $DisplayName

    [DscProperty()]
    [System.ComponentModel.Description('The unique identifier for an entity. Read-only.')]
    [System.String] $Id

    [DscProperty()]
    [System.ComponentModel.Description('CoManagement Authority configuration InstallConfigurationManagerAgent')]
    [System.Nullable[System.Boolean]] $InstallConfigurationManagerAgent

    [DscProperty()]
    [System.ComponentModel.Description('CoManagement Authority configuration ManagedDeviceAuthority')]
    [System.Nullable[System.Int32]] $ManagedDeviceAuthority

    [DscProperty()]
    [System.ComponentModel.Description('Priority is used when a user exists in multiple groups that are assigned enrollment configuration. Users are subject only to the configuration with the lowest priority value.')]
    [System.Nullable[System.Int32]] $Priority

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the policy exists, absent ensures it is removed.')]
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

    [IntuneDeviceCoManagementAuthority] Get()
    {
        Write-Verbose -Message "Getting configuration of the Intune Co-Management Settings with Id {$($this.Id)} and DisplayName {$($this.DisplayName)}"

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
                    $getValue = Get-MgBetaDeviceManagementDeviceEnrollmentConfiguration -DeviceEnrollmentConfigurationId $this.Id `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue -and -not [System.String]::IsNullOrEmpty($this.DisplayName))
                {
                    $getValue = Get-MgBetaDeviceManagementDeviceEnrollmentConfiguration `
                        -All `
                        -Filter "displayName eq '$($this.DisplayName -replace "'", "''")' and deviceEnrollmentConfigurationType eq 'deviceComanagementAuthorityConfiguration'" `
                        -ErrorAction SilentlyContinue
                }

                if ($null -eq $getValue)
                {
                    Write-Verbose -Message "Could not find the Intune Co-Management Settings with Id {$($this.Id)} and DisplayName {$($this.DisplayName)}"
                    return $this.AsResult($nullResult)
                }

                if ($getValue -is [System.Array])
                {
                    throw "Found multiple co-management settings with DisplayName {$($this.DisplayName)}, make sure that the name is unique."
                }
            }
            else
            {
                $getValue = $this.ExportedInstance
            }

            Write-Verbose -Message "Found the Intune Co-Management Settings with Id {$($getValue.Id)}"

            $result = @{
                ConfigurationManagerAgentCommandLineArgument = $getValue.configurationManagerAgentCommandLineArgument
                Description                                  = $getValue.Description
                DisplayName                                  = $getValue.DisplayName
                Id                                           = $getValue.Id
                InstallConfigurationManagerAgent             = $getValue.installConfigurationManagerAgent
                ManagedDeviceAuthority                       = $getValue.managedDeviceAuthority
                Priority                                     = $getValue.Priority
                Ensure                                       = 'Present'
            }

            $assignmentResult = Get-M365DSCIntuneAssignments -Instance $getValue -ScriptBlock {
                Get-MgBetaDeviceManagementDeviceEnrollmentConfigurationAssignment -DeviceEnrollmentConfigurationId $getValue.Id -ErrorAction SilentlyContinue
            }
            $result.Add('Assignments', $assignmentResult)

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
        Write-Verbose -Message "Setting configuration of the Intune Co-Management Settings with Id {$($this.Id)} and DisplayName {$($this.DisplayName)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        try
        {
            $null = $this.Connect('MicrosoftGraph')

            if ($this.Ensure -eq 'Present')
            {
                Assert-M365DSCIntuneNoExcludedGroup -DisplayName $this.DisplayName -Assignments $this.Assignments
            }

            $currentInstance = $this.Get().ToHashtable()
            $boundParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

            $boundParameters = Rename-M365DSCCimInstanceParameter -Properties $boundParameters
            $boundParameters.Remove('Id') | Out-Null
            $boundParameters.Remove('Assignments') | Out-Null
            $boundParameters.Remove('Priority') | Out-Null
            $boundParameters.Add('@odata.type', '#microsoft.graph.deviceComanagementAuthorityConfiguration')

            if ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Absent')
            {
                Write-Verbose -Message "Creating the Intune Co-Management Settings with DisplayName {$($this.DisplayName)}"

                $createParameters = $boundParameters

                $createdInstance = New-MgBetaDeviceManagementDeviceEnrollmentConfiguration -BodyParameter $createParameters

                $this.UpdateAssignments($createdInstance.Id)
                $this.UpdatePriority($createdInstance.Id, $createdInstance.Priority)
            }
            elseif ($this.Ensure -eq 'Present' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Updating the Intune Co-Management Settings with Id {$($currentInstance.Id)} and DisplayName {$($this.DisplayName)}"

                $updateParameters = $boundParameters

                Update-MgBetaDeviceManagementDeviceEnrollmentConfiguration -DeviceEnrollmentConfigurationId $currentInstance.Id -BodyParameter $updateParameters | Out-Null

                if ($this.GetBoundParameters().ContainsKey('Assignments'))
                {
                    $this.UpdateAssignments($currentInstance.Id)
                }

                $this.UpdatePriority($currentInstance.Id, $currentInstance.Priority)
            }
            elseif ($this.Ensure -eq 'Absent' -and $currentInstance.Ensure -eq 'Present')
            {
                Write-Verbose -Message "Removing the Intune Co-Management Settings with Id {$($currentInstance.Id)} and DisplayName {$($this.DisplayName)}"

                Remove-MgBetaDeviceManagementDeviceEnrollmentConfiguration -DeviceEnrollmentConfigurationId $currentInstance.Id | Out-Null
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

    hidden [System.Object[]] GetExportInstances()
    {
        return Get-M365DSCExportCachedCollection -Collection 'deviceEnrollmentConfigurations' `
            -ODataType 'microsoft.graph.deviceComanagementAuthorityConfiguration' `
            -Filter $this.Filter
    }

    hidden [void] UpdateAssignments([System.String] $SettingsId)
    {
        $assignmentsHash = ConvertTo-IntunePolicyAssignment -IncludeDeviceFilter:$true -Assignments $this.Assignments
        Update-DeviceConfigurationPolicyAssignment `
            -DeviceConfigurationPolicyId $SettingsId `
            -Targets $assignmentsHash `
            -Repository 'deviceManagement/deviceEnrollmentConfigurations' `
            -RootIdentifier 'enrollmentConfigurationAssignments'
    }

    hidden [void] UpdatePriority([System.String] $SettingsId, [System.Int32] $CurrentPriority)
    {
        if ($this.GetBoundParameters().ContainsKey('Priority') -and $this.Priority -ne $CurrentPriority)
        {
            Set-MgBetaDeviceManagementDeviceEnrollmentConfigurationPriority -DeviceEnrollmentConfigurationId $SettingsId -Priority $this.Priority | Out-Null
        }
    }
}
