[CmdletBinding()]
param(
)
$M365DSCTestFolder = Join-Path -Path $PSScriptRoot `
    -ChildPath '..\..\Unit' `
    -Resolve
$CmdletModule = (Join-Path -Path $M365DSCTestFolder `
        -ChildPath '\Stubs\Microsoft365.psm1' `
        -Resolve)
$GenericStubPath = (Join-Path -Path $M365DSCTestFolder `
        -ChildPath '\Stubs\Generic.psm1' `
        -Resolve)
Import-Module -Name (Join-Path -Path $M365DSCTestFolder `
        -ChildPath '\UnitTestHelper.psm1' `
        -Resolve)

$Global:DscHelper = New-M365DscUnitTestHelper -StubModule $CmdletModule `
    -DscResource 'EXOMailboxSettings' -GenericStubModule $GenericStubPath
Describe -Name $Global:DscHelper.DescribeHeader -Fixture {
    InModuleScope -ModuleName $Global:DscHelper.ModuleName -ScriptBlock {
        Invoke-Command -ScriptBlock $Global:DscHelper.InitializeScript -NoNewScope

        BeforeAll {
            $secpasswd = ConvertTo-SecureString (New-Guid | Out-String) -AsPlainText -Force
            $Credential = New-Object System.Management.Automation.PSCredential ('tenantadmin@onmicrosoft.com', $secpasswd)

            Mock -ModuleName M365DSCUtil -CommandName Confirm-M365DSCDependencies -MockWith {
            }

            Mock -CommandName New-M365DSCConnection -ModuleName '_Shared' -MockWith {
                return 'Credentials'
            }

            Mock -CommandName Set-Mailbox -MockWith {
            }

            Mock -CommandName Get-Mailbox -MockWith {
                return @(
                    @{
                        Name                                 = 'John.Smith'
                        AuditEnabled                         = $true
                        AuditAdmin                           = @('Update', 'Create')
                        AuditOwner                           = @('Update')
                        DefaultAuditSet                      = @('Owner')
                        IssueWarningQuota                    = '49 GB (52,613,349,376 bytes)'
                        LitigationHoldDuration               = '30.00:00:00'
                        LitigationHoldEnabled                = $true
                        RejectMessagesFromSendersOrMembers   = @('d1c43071-85e2-4ade-a8eb-f92d322d83c0')
                        ForwardingAddress                    = 'd1c43071-85e2-4ade-a8eb-f92d322d83c0'
                        ForwardingSmtpAddress                = 'smtp:john@fabrikam.com'
                        GrantSendOnBehalfTo                  = @('d1c43071-85e2-4ade-a8eb-f92d322d83c0')
                        HiddenFromAddressListsEnabled        = $true
                        MailTip                              = "<html>`r`n<body>`r`nOn leave`r`n</body>`r`n</html>`r`n"
                        MaxSendSize                          = '35 MB (36,700,160 bytes)'
                        CustomAttribute1                     = 'Finance'
                        ExtensionCustomAttribute1            = @('Zurich', 'Bern')
                        EmailAddresses                       = @('SMTP:john@contoso.com', 'smtp:john.smith@contoso.com', 'SIP:john@contoso.com')
                        MailTipTranslations                  = @("default:<html>`r`n<body>`r`nOn leave`r`n</body>`r`n</html>`r`n", "DE:<html>`r`n<body>`r`nAbwesend`r`n</body>`r`n</html>`r`n")
                        ModeratedBy                          = @('d1c43071-85e2-4ade-a8eb-f92d322d83c0')
                        ModerationEnabled                    = $true
                        RulesQuota                           = '128 KB (131,072 bytes)'
                        ArchiveName                          = @('Archive')
                        BypassModerationFromSendersOrMembers = @('d1c43071-85e2-4ade-a8eb-f92d322d83c0')
                        StartDateForRetentionHold            = [System.DateTime]::new(2030, 1, 1, 0, 0, 0, [System.DateTimeKind]::Utc)
                    }
                )
            }

            Mock -ModuleName M365DSCUtil -CommandName Get-Recipient -MockWith {
                return @{
                    PrimarySmtpAddress = 'JaneDoe@contoso.com'
                }
            }

            Mock -CommandName Get-MailboxRegionalConfiguration -MockWith {
                return @{
                    TimeZone   = 'Eastern Standard Time'
                    DateFormat = 'M/d/yyyy'
                    Language   = @{
                        Name = 'en-US'
                    }
                }
            }

            Mock -CommandName Set-MailboxRegionalConfiguration -MockWith {
            }

            # Mock Write-M365DSCHost to hide output during the tests
            Mock -CommandName Get-M365DSCExportCachedCollection -MockWith {
                switch ($Collection)
                {
                    'exoMailboxes'
                    {
                        return @(Get-Mailbox -ResultSize 'Unlimited')
                    }
                    'exoUsers'
                    {
                        return @(Get-User -ResultSize 'Unlimited')
                    }
                }
            }
            Mock -CommandName Write-M365DSCHost -MockWith {
            }
            $Script:exportedInstances =$null
            $Script:ExportMode = $false
        }

        Context -Name 'Specified TimeZone is Invalid' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName = 'Admin@contoso.com'
                    TimeZone    = 'Non-Existing'
                    Ensure      = 'Present'
                    Credential  = $Credential
                }
            }

            It 'Should return the current TimeZone from the Get method' {
                ((New-M365DSCResourceInstance -ResourceName 'EXOMailboxSettings' -Property $testParams).Get().ToHashtable()).TimeZone | Should -Be 'Eastern Standard Time'
            }

            It 'Should return False from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOMailboxSettings' -Property $testParams).Test() | Should -Be $False
            }
        }

        Context -Name 'Specified Parameters are all valid' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName                          = 'Admin@contoso.com'
                    TimeZone                             = 'Eastern Standard Time'
                    Locale                               = 'en-US'
                    AuditEnabled                         = $true
                    AuditAdmin                           = @('Create', 'Update')
                    AuditDelegate                        = @('None')
                    DefaultAuditSet                      = @('Owner')
                    IssueWarningQuota                    = '49GB'
                    LitigationHoldDuration               = '30.00:00:00'
                    LitigationHoldEnabled                = $true
                    RejectMessagesFromSendersOrMembers   = @('JaneDoe@contoso.com')
                    DateFormat                           = 'M/d/yyyy'
                    ForwardingAddress                    = 'JaneDoe@contoso.com'
                    ForwardingSmtpAddress                = 'john@fabrikam.com'
                    GrantSendOnBehalfTo                  = @('JaneDoe@contoso.com')
                    HiddenFromAddressListsEnabled        = $true
                    MailTip                              = 'On leave'
                    MaxSendSize                          = '35MB'
                    CustomAttribute1                     = 'Finance'
                    ExtensionCustomAttribute1            = @('Bern', 'Zurich')
                    EmailAddresses                       = @('john.smith@contoso.com')
                    MailTipTranslations                  = @('DE:Abwesend')
                    ModeratedBy                          = @('JaneDoe@contoso.com')
                    ModerationEnabled                    = $true
                    RulesQuota                           = '128KB'
                    ArchiveName                          = 'Archive'
                    BypassModerationFromSendersOrMembers = @('JaneDoe@contoso.com')
                    StartDateForRetentionHold            = '2030-01-01T01:00:00+01:00'
                    Ensure                               = 'Present'
                    Credential                           = $Credential
                }
            }

            It 'Should return True from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOMailboxSettings' -Property $testParams).Test() | Should -Be $True
            }
        }

        Context -Name 'Mailbox settings are NOT in the desired state' -Fixture {
            BeforeAll {
                $testParams = @{
                    DisplayName                          = 'Admin@contoso.com'
                    AuditEnabled                         = $false # Drift
                    AuditAdmin                           = @('Create') # Drift
                    DefaultAuditSet                      = @('Delegate', 'Owner') # Drift
                    IssueWarningQuota                    = '40 GB' # Drift
                    LitigationHoldDuration               = 'Unlimited' # Drift
                    LitigationHoldEnabled                = $true
                    RejectMessagesFromSendersOrMembers   = @() # Drift
                    DateFormat                           = 'yyyy-MM-dd' # Drift
                    ForwardingAddress                    = '' # Drift
                    ForwardingSmtpAddress                = 'jane@fabrikam.com' # Drift
                    HiddenFromAddressListsEnabled        = $false # Drift
                    CustomAttribute1                     = '' # Drift
                    EmailAddresses                       = @('j.smith@contoso.com') # Drift
                    BypassModerationFromSendersOrMembers = @() # Drift
                    StartDateForRetentionHold            = '' # Drift
                    Ensure                               = 'Present'
                    Credential                           = $Credential
                }
            }

            It 'Should return False from the Test method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOMailboxSettings' -Property $testParams).Test() | Should -Be $False
            }

            It 'Should update the configured settings from the Set method' {
                (New-M365DSCResourceInstance -ResourceName 'EXOMailboxSettings' -Property $testParams).Set()
                Should -Invoke -CommandName Set-MailboxRegionalConfiguration -Exactly 1 -ParameterFilter { $DateFormat -eq 'yyyy-MM-dd' -and -not $PesterBoundParameters.ContainsKey('Language') }
                Should -Invoke -CommandName Set-Mailbox -Exactly 1 -ParameterFilter { $DefaultAuditSet.Count -eq 2 -and -not $PesterBoundParameters.ContainsKey('AuditAdmin') }
                Should -Invoke -CommandName Set-Mailbox -Exactly 1 -ParameterFilter {
                    $AuditEnabled -eq $false -and
                    $AuditAdmin -eq 'Create' -and
                    $IssueWarningQuota -eq '40 GB' -and
                    $LitigationHoldDuration -eq 'Unlimited' -and
                    -not $PesterBoundParameters.ContainsKey('LitigationHoldEnabled') -and
                    $PesterBoundParameters.ContainsKey('RejectMessagesFrom') -and
                    $PesterBoundParameters.ContainsKey('RejectMessagesFromDLMembers') -and
                    -not $PesterBoundParameters.ContainsKey('RejectMessagesFromSendersOrMembers') -and
                    $HiddenFromAddressListsEnabled -eq $false -and
                    $null -eq $ForwardingAddress -and
                    $ForwardingSmtpAddress -eq 'jane@fabrikam.com' -and
                    $CustomAttribute1 -eq '' -and
                    $BypassModerationFromSendersOrMembers['Remove'] -eq 'd1c43071-85e2-4ade-a8eb-f92d322d83c0' -and
                    $PesterBoundParameters.ContainsKey('StartDateForRetentionHold') -and
                    $null -eq $StartDateForRetentionHold -and
                    ($EmailAddresses -join ',') -ceq 'SMTP:john@contoso.com,SIP:john@contoso.com,j.smith@contoso.com' -and
                    -not $PesterBoundParameters.ContainsKey('MaxSendSize')
                }
            }
        }

        Context -Name 'ReverseDSC Tests' -Fixture {
            BeforeAll {
                $Global:CurrentModeIsExport = $true
                $Global:PartialExportFileName = "$(New-Guid).partial.ps1"
                $testParams = @{
                    Credential = $Credential
                }
            }

            It 'Should Reverse Engineer resource from the Export method' {
                $result = Invoke-M365DSCResourceMethod -ResourceName 'EXOMailboxSettings' -MethodName 'Export' -Parameters $testParams
                $result | Should -Not -BeNullOrEmpty
                $result | Should -Match 'AuditAdmin'
                $result | Should -Not -Match 'AuditOwner'
                $result | Should -Match 'LitigationHoldDuration'
                Should -Invoke -CommandName Get-Mailbox -Exactly 1
            }

            It 'Should export the user principal name of a mailbox with a GUID as identity' {
                Mock -CommandName Get-Mailbox -MockWith {
                    return @(
                        @{
                            Name                   = 'John.Smith'
                            Identity               = 'd1c43071-85e2-4ade-a8eb-f92d322d83c0'
                            UserPrincipalName      = 'john.smith@contoso.com'
                            LitigationHoldDuration = 'Unlimited'
                            LitigationHoldEnabled  = $false
                        }
                    )
                }

                $result = Invoke-M365DSCResourceMethod -ResourceName 'EXOMailboxSettings' -MethodName 'Export' -Parameters $testParams
                $result | Should -Match "DisplayName\s+= `"john\.smith@contoso\.com`""
                $result | Should -Not -Match 'LitigationHoldDuration'
                Should -Invoke -CommandName Get-Mailbox -Exactly 1
            }
        }
    }
}

Invoke-Command -ScriptBlock $Global:DscHelper.CleanupScript -NoNewScope
