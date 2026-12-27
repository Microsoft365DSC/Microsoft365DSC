using module ..\_Base\M365DSCResourceBase.psm1

[DscResource()]
class TeamsOnlinePSTNGateway : M365DSCResourceBase
{
    [DscProperty(Key)]
    [System.ComponentModel.Description('Identity of the online PSTN gateway.')]
    [System.String] $Identity

    [DscProperty()]
    [System.ComponentModel.Description('Possible values are: None, Always, OnlyForLocalUsers. By setting ''Always'' mode you indicate that your network is fully routable. If a user usually in site ''Seattle'', travels to site ''Tallinn'' and tries to use SBC located in Seattle we will try to deliver the traffic to Seattle assuming that there is connection between Tallinn and Seattle offices. With ''OnlyForLocalUsers'' you indicate that there is no direct connection between sites. In example above, the traffic will not be send directly from Tallinn to Seattle.')]
    [ValidateSet('None', 'Always', 'OnlyForLocalUsers')]
    [System.String] $BypassMode

    [DscProperty()]
    [System.ComponentModel.Description('Free-format string to describe the gateway.')]
    [System.String] $Description

    [DscProperty()]
    [System.ComponentModel.Description('Used to enable this SBC for outbound calls. Can be used to temporarily remove the SBC from service while it is being updated or during maintenance. Note if the parameter is not set the SBC will be created as disabled (default value -Enabled $false).')]
    [System.Nullable[System.Boolean]] $Enabled

    [DscProperty()]
    [System.ComponentModel.Description('If Direct Routing receives any 4xx or 6xx SIP error code in response to an outgoing Invite the call is considered completed by default. (Outgoing in this context is a call from a Teams client to the PSTN with traffic flow: Teams Client -> Direct Routing -> SBC -> Telephony network). Setting the SIP codes in this parameter forces Direct Routing on receiving the specified codes try another SBC (if another SBC exists in the voice routing policy of the user). Find more information in the ''Reference'' section of ''Phone System Direct Routing'' documentation. Setting this parameter overwrites the default values, so if you want to include the default values, please add them to string.')]
    [System.String] $FailoverResponseCodes

    [DscProperty()]
    [System.ComponentModel.Description('When set to 10 (default value), outbound calls that are not answered by the gateway within 10 seconds are routed to the next available trunk; if there are no additional trunks, then the call is automatically dropped. In an organization with slow networks and slow gateway responses, that could potentially result in calls being dropped unnecessarily. The default value is 10.')]
    [System.Nullable[System.Int32]] $FailoverTimeSeconds

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether call history information will be forwarded to the SBC. If enabled, the Office 365 PSTN Proxy sends two headers: History-info and Referred-By. The default value is False ($False).')]
    [System.Nullable[System.Boolean]] $ForwardCallHistory

    [DscProperty()]
    [System.ComponentModel.Description('Indicates whether the P-Asserted-Identity (PAI) header will be forwarded along with the call. The PAI header provides a way to verify the identity of the caller. The default value is False ($False). Setting this parameter to $true will render the from header anonymous, in accordance of RFC5379 and RFC3325.')]
    [System.Nullable[System.Boolean]] $ForwardPai

    [DscProperty()]
    [System.ComponentModel.Description('Allows an LBR enabled user working from a network site outside the corporate network or a network site on the corporate network not configured using a tenant network site to make outbound PSTN calls or receive inbound PSTN calls via an LBR enabled gateway. The default value is False.')]
    [System.Nullable[System.Boolean]] $GatewayLbrEnabledUserOverride

    [DscProperty()]
    [System.ComponentModel.Description('PSTN Gateway Site Id.')]
    [System.String] $GatewaySiteId

    [DscProperty()]
    [System.ComponentModel.Description('Used to enable this SBC to report assigned site location. Site location is used for Location Based Routing. When this parameter is enabled ($True), the SBC will report the site name as defined by the tenant administrator. On an incoming call to a Teams user the value of the site assigned to the SBC is compared with the value of the site assigned to the user to make a routing decision. The parameter is mandatory for enabling Location Based Routing feature. The default value is False ($False).')]
    [System.Nullable[System.Boolean]] $GatewaySiteLbrEnabled

    [DscProperty()]
    [System.ComponentModel.Description('Creates an ordered list of Teams translation rules, that apply to PSTN number on inbound direction.')]
    [System.String[]] $InboundPstnNumberTranslationRules

    [DscProperty()]
    [System.ComponentModel.Description('Assigns an ordered list of Teams translation rules, that apply to Teams numbers on inbound direction.')]
    [System.String[]] $InboundTeamsNumberTranslationRules

    [DscProperty()]
    [System.ComponentModel.Description('Specifies how the SBC handles SIP INVITE requests with a Replaces header. Possible values are: OptimisticallySupported, ForceUnsupported, ForceSupported')]
    [ValidateSet('OptimisticallySupported', 'ForceUnsupported', 'ForceSupported')]
    [System.String] $InviteWithReplaces

    [DscProperty()]
    [System.ComponentModel.Description('Possible values are: IPv4, IPv6. When ''IPv6'' is set, the SBC must use IPv6 for both signaling and media. Note: IPv6 is supported only for non-media bypass scenarios.')]
    [ValidateSet('IPv4', 'IPv6')]
    [System.String] $IPAddressVersion

    [DscProperty()]
    [System.ComponentModel.Description('Used by the alerting system. When any value is set, the alerting system will generate an alert to the tenant administrator when the number of concurrent sessions is 90% or higher than this value. If the parameter is not set, alerts are not generated. However, the monitoring system will report the number of concurrent sessions every 24 hours.')]
    [System.Nullable[System.Int32]] $MaxConcurrentSessions

    [DscProperty()]
    [System.ComponentModel.Description('Parameter indicates if the SBC supports Media Bypass and the administrator wants to use it for this SBC.')]
    [System.Nullable[System.Boolean]] $MediaBypass

    [DscProperty()]
    [System.ComponentModel.Description('Allows selecting path for media manually. Direct Routing assigns a datacenter for media path based on the public IP of the SBC. We always select closest to the SBC datacenter. However, in some cases a public IP from for example a US range can be assigned to an SBC located in Europe. In this case we will be using not optimal media path. We only recommend setting this parameter if the call logs clearly indicate that automatic assignment of the datacenter for media path does not assign the closest to the SBC datacenter.')]
    [System.String] $MediaRelayRoutingLocationOverride

    [DscProperty()]
    [System.ComponentModel.Description('Assigns an ordered list of Teams translation rules, that apply to PSTN number on outbound direction.')]
    [System.String[]] $OutboundPstnNumberTranslationRules

    [DscProperty()]
    [System.ComponentModel.Description('Assigns an ordered list of Teams translation rules, that apply to Teams numbers on outbound direction.')]
    [System.String[]] $OutboundTeamsNumberTranslationRules

    [DscProperty()]
    [System.ComponentModel.Description('Enables PIDF-LO support on the PSTN Gateway. If turned on the .xml body payload is sent to the SBC with the location details of the user.')]
    [System.Nullable[System.Boolean]] $PidfLoSupported

    [DscProperty()]
    [System.ComponentModel.Description('The FQDN of the proxy SBC. Used in Local Media Optimization configurations.')]
    [System.String] $ProxySbc

    [DscProperty()]
    [System.ComponentModel.Description('Defines if an SBC will or will not send SIP Options messages. If disabled, the SBC will be excluded from the Monitoring and Alerting system. We highly recommend that you enable SIP Options. The default value is True.')]
    [System.Nullable[System.Boolean]] $SendSipOptions

    [DscProperty()]
    [System.ComponentModel.Description('Listening port used for communicating with Direct Routing services by using the Transport Layer Security (TLS) protocol. Must be value between 1 and 65535.')]
    [System.Nullable[System.Int32]] $SipSignalingPort

    [DscProperty()]
    [System.ComponentModel.Description('Present ensures the instance exists, absent ensures it is removed.')]
    [ValidateSet('Present', 'Absent')]
    [System.String] $Ensure

    [DscProperty()]
    [System.ComponentModel.Description('Credentials of the Teams Admin')]
    [System.Management.Automation.PSCredential] $Credential

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID application to authenticate with.')]
    [System.String] $ApplicationId

    [DscProperty()]
    [System.ComponentModel.Description('Id of the Entra ID tenant used for authentication.')]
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

    [System.String] $Filter = '*'

    [TeamsOnlinePSTNGateway] Get()
    {
        if ($this.RequiresPowerShellCore())
        {
            $remote = [TeamsOnlinePSTNGateway]::new()
            $remote.FromHashtable($this.InvokeInPowerShellCore('Get'))
            return $remote
        }

        Write-Verbose -Message "Getting configuration of the Teams Online PSTN Gateway with Identity {$($this.Identity)}"

        try
        {
            $nullReturn = $this.GetBoundParameters()
            $nullReturn.Ensure = 'Absent'

            if (-not $this.ExportedInstance -or $this.ExportedInstance.Identity.Replace('Tag:', '') -ne $this.Identity)
            {
                $null = $this.Connect('MicrosoftTeams')

                Confirm-M365DSCDependencies

                $this.AddTelemetry('Get')

                $instance = Get-CsOnlinePSTNGateway -Identity $this.Identity `
                    -ErrorAction 'SilentlyContinue'
            }
            else
            {
                $instance = $this.ExportedInstance
            }

            if ($null -eq $instance)
            {
                Write-Verbose -Message "Could not find the Teams Online PSTN Gateway with Identity {$($this.Identity)}"
                return $this.AsResult($nullReturn)
            }

            Write-Verbose -Message "Found the Teams Online PSTN Gateway with Identity {$($this.Identity)}"
            $result = @{
                Identity                            = $this.Identity
                BypassMode                          = $instance.BypassMode
                Description                         = $instance.Description
                Enabled                             = $instance.Enabled
                FailoverResponseCodes               = $instance.FailoverResponseCodes
                FailoverTimeSeconds                 = $instance.FailoverTimeSeconds
                ForwardCallHistory                  = $instance.ForwardCallHistory
                ForwardPai                          = $instance.ForwardPai
                GatewayLbrEnabledUserOverride       = $instance.GatewayLbrEnabledUserOverride
                GatewaySiteId                       = $instance.GatewaySiteId
                GatewaySiteLbrEnabled               = $instance.GatewaySiteLbrEnabled
                InboundPstnNumberTranslationRules   = [System.String[]] $instance.InboundPstnNumberTranslationRules
                InboundTeamsNumberTranslationRules  = [System.String[]] $instance.InboundTeamsNumberTranslationRules
                InviteWithReplaces                  = $instance.InviteWithReplaces
                IPAddressVersion                    = $instance.IPAddressVersion
                MaxConcurrentSessions               = $instance.MaxConcurrentSessions
                MediaBypass                         = $instance.MediaBypass
                MediaRelayRoutingLocationOverride   = $instance.MediaRelayRoutingLocationOverride
                OutboundPstnNumberTranslationRules  = [System.String[]] $instance.OutboundPstnNumberTranslationRules
                OutboundTeamsNumberTranslationRules = [System.String[]] $instance.OutboundTeamsNumberTranslationRules
                PidfLoSupported                     = $instance.PidfLoSupported
                ProxySbc                            = $instance.ProxySbc
                SendSipOptions                      = $instance.SendSipOptions
                SipSignalingPort                    = $instance.SipSignalingPort
                Ensure                              = 'Present'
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

        Write-Verbose -Message "Setting configuration of the Teams Online PSTN Gateway with Identity {$($this.Identity)}"

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Set')

        $currentValues = $this.Get().ToHashtable()
        $setParameters = Remove-M365DSCAuthenticationParameter -BoundParameters $this.GetBoundParameters()

        if ($this.Ensure -eq 'Present' -and $currentValues.Ensure -eq 'Absent')
        {
            Write-Verbose -Message "Creating the Teams Online PSTN Gateway with Identity {$($this.Identity)}"
            New-CsOnlinePSTNGateway @setParameters | Out-Null
        }
        elseif ($this.Ensure -eq 'Present' -and $currentValues.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Updating the Teams Online PSTN Gateway with Identity {$($this.Identity)}"
            Set-CsOnlinePSTNGateway @setParameters | Out-Null
        }
        elseif ($this.Ensure -eq 'Absent' -and $currentValues.Ensure -eq 'Present')
        {
            Write-Verbose -Message "Removing the Teams Online PSTN Gateway with Identity {$($this.Identity)}"
            Remove-CsOnlinePSTNGateway -Identity $this.Identity | Out-Null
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

        $ConnectionMode = $this.Connect('MicrosoftTeams')

        Confirm-M365DSCDependencies

        $this.AddTelemetry('Export')

        try
        {
            [array] $instances = Get-CsOnlinePSTNGateway -Filter $this.Filter -ErrorAction Stop

            $i = 1
            $dscContent = [System.Text.StringBuilder]::new()
            if ($instances.Length -eq 0)
            {
                Write-M365DSCHost -Message $Global:M365DSCEmojiGreenCheckMark -CommitWrite
            }
            else
            {
                Write-M365DSCHost -Message "`r`n" -DeferWrite
            }

            foreach ($instance in $instances)
            {
                if ($null -ne $Global:M365DSCExportResourceInstancesCount)
                {
                    $Global:M365DSCExportResourceInstancesCount++
                }

                Write-M365DSCHost -Message "    |---[$i/$($instances.Count)] $($instance.Identity)" -DeferWrite

                $params = @{
                    Identity = $instance.Identity.Replace('Tag:', '')
                }

                $this.ExportedInstance = $instance
                $Results = $this.GetForExport($params)
                $currentDSCBlock = Get-M365DSCExportContentForResource -ResourceName $this.GetResourceName() `
                    -ConnectionMode $ConnectionMode `
                    -ModulePath $this.GetModulePath() `
                    -Results $Results `
                    -Credential $this.Credential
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
