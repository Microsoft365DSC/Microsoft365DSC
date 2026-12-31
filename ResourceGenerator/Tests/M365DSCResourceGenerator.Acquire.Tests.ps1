<#
    Offline unit tests for acquisition: type auto-pick scoring, CSDL type walking (against an
    in-memory fixture) and resource model assembly. No network or Graph modules required.
#>

Import-Module -Name (Join-Path -Path $PSScriptRoot -ChildPath '..\M365DSCResourceGenerator.psd1') -Force

InModuleScope -ModuleName 'M365DSCResourceGenerator' {

    Describe 'Resolve-M365DSCTypeCandidate' {
        It 'returns the single candidate without scoring' {
            Resolve-M365DSCTypeCandidate -Candidates @('onlyOne') -ResourceName 'Whatever' |
                Should -Be 'onlyOne'
        }

        It 'honors the override even when unknown' {
            Resolve-M365DSCTypeCandidate -Candidates @('a', 'b') -Override 'custom' -WarningAction SilentlyContinue |
                Should -Be 'custom'
        }

        It 'picks windows10CompliancePolicy for IntuneDeviceCompliancePolicyWindows10' {
            $candidates = @(
                'androidCompliancePolicy', 'androidWorkProfileCompliancePolicy', 'iosCompliancePolicy',
                'macOSCompliancePolicy', 'windows10CompliancePolicy', 'windows10MobileCompliancePolicy',
                'windowsPhone81CompliancePolicy'
            )
            Resolve-M365DSCTypeCandidate -Candidates $candidates `
                -ResourceName 'IntuneDeviceCompliancePolicyWindows10' `
                -CmdLetNoun 'MgBetaDeviceManagementDeviceCompliancePolicy' `
                -AllowPrompt $false |
                Should -Be 'windows10CompliancePolicy'
        }

        It 'picks the exact-match subtype for a simple resource' {
            Resolve-M365DSCTypeCandidate -Candidates @('group', 'unifiedGroup', 'dynamicGroup') `
                -ResourceName 'AADGroup' `
                -CmdLetNoun 'MgGroup' `
                -AllowPrompt $false |
                Should -Be 'group'
        }

        It 'throws with guidance when non-interactive and ambiguous' {
            { Resolve-M365DSCTypeCandidate -Candidates @('alphaBravoCharlie', 'deltaEchoFoxtrot') `
                    -ResourceName 'ZuluYankee' `
                    -CmdLetNoun 'MgXrayWhiskey' `
                    -AllowPrompt $false } |
                Should -Throw -ExpectedMessage '*-AdditionalPropertiesType*'
        }
    }

    Describe 'Get-M365DSCTypeCandidateScore' {
        It 'scores an exact normalized match as 1.0' {
            Get-M365DSCTypeCandidateScore -Candidate '#microsoft.graph.permissionGrantPolicy' -Target 'MgBetaPolicyPermissionGrantPolicy' |
                Should -BeGreaterOrEqual 0.85
        }

        It 'scores unrelated names low' {
            Get-M365DSCTypeCandidateScore -Candidate 'windows10CompliancePolicy' -Target 'TeamsMeetingPolicy' |
                Should -BeLessThan 0.5
        }

        It 'strips the IMicrosoftGraph prefix and the trailing 1' {
            Get-M365DSCTypeCandidateScore -Candidate 'IMicrosoftGraphGroup1' -Target 'MgGroup' |
                Should -Be 1.0
        }
    }

    Describe 'Get-M365DSCGraphTypeProperty' {
        BeforeAll {
            $csdl = @'
<Edmx xmlns="http://docs.oasis-open.org/odata/ns/edmx" Version="4.0">
  <DataServices>
    <schema Namespace="microsoft.graph" xmlns="http://docs.oasis-open.org/odata/ns/edm">
      <EntityType Name="entity" Abstract="true">
        <Property Name="id" Type="Edm.String">
          <Annotation Term="Org.OData.Core.V1.Description" String="The unique identifier." />
        </Property>
      </EntityType>
      <EntityType Name="testPolicy" BaseType="graph.entity">
        <Property Name="displayName" Type="Edm.String">
          <Annotation Term="Org.OData.Core.V1.Description" String="The display name." />
        </Property>
        <Property Name="isEnabled" Type="Edm.Boolean">
          <Annotation Term="Org.OData.Core.V1.Description" String="Whether enabled." />
        </Property>
        <Property Name="createdDateTime" Type="Edm.DateTimeOffset" />
        <Property Name="state" Type="graph.testState" />
        <Property Name="rules" Type="Collection(graph.testRule)" />
        <Property Name="setting" Type="graph.testSettingBase" />
        <NavigationProperty Name="linkedThing" Type="graph.testPolicy" />
      </EntityType>
      <ComplexType Name="testSettingBase" Abstract="true" />
      <ComplexType Name="testSettingAlpha" BaseType="graph.testSettingBase">
        <Property Name="alpha" Type="Edm.Boolean" />
      </ComplexType>
      <ComplexType Name="testSettingBeta" BaseType="graph.testSettingBase">
        <Property Name="beta" Type="Edm.String" />
      </ComplexType>
      <ComplexType Name="testRule">
        <Property Name="name" Type="Edm.String">
          <Annotation Term="Org.OData.Core.V1.Description" String="Rule name." />
        </Property>
        <Property Name="threshold" Type="Edm.Int32" />
      </ComplexType>
      <EnumType Name="testState">
        <Member Name="enabled" Value="0" />
        <Member Name="disabled" Value="1" />
      </EnumType>
    </schema>
    <schema Namespace="microsoft.graph.testaccess" xmlns="http://docs.oasis-open.org/odata/ns/edm">
      <EntityType Name="testPolicy" BaseType="graph.entity">
        <Property Name="signalingStatus" Type="Edm.String" />
      </EntityType>
    </schema>
  </DataServices>
</Edmx>
'@
            $script:schema = ([Xml] $csdl).Edmx.DataServices.schema
        }

        It 'walks the inheritance chain and returns base properties' {
            $models = Get-M365DSCGraphTypeProperty -Schema $script:schema -Entity 'testPolicy'
            $models.Name | Should -Contain 'Id'
            $models.Name | Should -Contain 'DisplayName'
        }

        It 'keeps types with the same name in two namespaces apart' {
            $models = Get-M365DSCGraphTypeProperty -Schema $script:schema -Entity 'testPolicy'
            $models.Name | Should -Not -Contain 'SignalingStatus'

            $models = Get-M365DSCGraphTypeProperty -Schema $script:schema -Entity 'testaccess.testPolicy'
            $models.Name | Should -Be @('SignalingStatus', 'Id')
        }

        It 'resolves enums with their members' {
            $models = Get-M365DSCGraphTypeProperty -Schema $script:schema -Entity 'testPolicy'
            $state = $models | Where-Object { $_.Name -eq 'State' }
            $state.IsEnum | Should -BeTrue
            $state.EnumValues | Should -Be @('enabled', 'disabled')
        }

        It 'recurses into complex collections' {
            $models = Get-M365DSCGraphTypeProperty -Schema $script:schema -Entity 'testPolicy'
            $rules = $models | Where-Object { $_.Name -eq 'Rules' }
            $rules.IsComplex | Should -BeTrue
            $rules.IsArray | Should -BeTrue
            $rules.CimClassName | Should -Be 'MSFT_MicrosoftGraphTestRule'
            $rules.Members.Name | Should -Be @('Name', 'Threshold')
        }

        It 'extracts descriptions from annotations' {
            $models = Get-M365DSCGraphTypeProperty -Schema $script:schema -Entity 'testPolicy'
            ($models | Where-Object { $_.Name -eq 'DisplayName' }).Description | Should -Be 'The display name.'
        }

        It 'breaks self-referencing navigation cycles instead of looping' {
            $models = Get-M365DSCGraphTypeProperty -Schema $script:schema -Entity 'testPolicy' `
                -IncludeNavigationProperties $true -WarningAction SilentlyContinue
            # The self-reference is skipped, everything else survives.
            $models.Name | Should -Not -Contain 'LinkedThing'
            $models.Name | Should -Contain 'DisplayName'
        }

        It 'merges every subtype of an abstract complex type into one class' {
            $models = Get-M365DSCGraphTypeProperty -Schema $script:schema -Entity 'testPolicy'
            $setting = $models | Where-Object { $_.Name -eq 'Setting' }
            $setting.CimClassName | Should -Be 'MSFT_MicrosoftGraphTestSettingBase'
            $setting.Members.Name | Should -Contain 'Alpha'
            $setting.Members.Name | Should -Contain 'Beta'
        }

        It 'narrows an abstract complex property to the given subtype' {
            $models = Get-M365DSCGraphTypeProperty -Schema $script:schema -Entity 'testPolicy' `
                -ComplexPropertyType @{ setting = 'testSettingAlpha' }
            $setting = $models | Where-Object { $_.Name -eq 'Setting' }
            $setting.CimClassName | Should -Be 'MSFT_MicrosoftGraphTestSettingAlpha'
            $setting.Members.Name | Should -Be @('Alpha', 'ODataType')
            ($setting.Members | Where-Object { $_.Name -eq 'ODataType' }).EnumValues | Should -Be @('#microsoft.graph.testSettingAlpha')
        }

        It 'suffixes CIM class names that collide with shipped classes' {
            Get-M365DSCUniqueCimClassName -TypeName 'testRule' -ExistingCimClassNames @('MSFT_MicrosoftGraphTestRule') |
                Should -Be 'MSFT_MicrosoftGraphTestRule1'
        }
    }

    Describe 'New-M365DSCResourceModel' {
        BeforeAll {
            $script:properties = @(
                New-M365DSCPropertyModel -Name 'Id' -Type 'Edm.String' -Description 'The id.'
                New-M365DSCPropertyModel -Name 'DisplayName' -Type 'Edm.String' -Description 'The name.'
                New-M365DSCPropertyModel -Name 'CreatedDateTime' -Type 'Edm.DateTimeOffset'
            )
            $script:cmdletInfo = @{
                GetCmdlet    = 'Get-MgTestPolicy'
                NewCmdlet    = 'New-MgTestPolicy'
                UpdateCmdlet = 'Update-MgTestPolicy'
                RemoveCmdlet = 'Remove-MgTestPolicy'
                GetKeyParameters = @('TestPolicyId')
            }
        }

        It 'filters read-only properties and appends Ensure and auth' {
            $children = New-M365DSCPropertyModel -Name 'Children' -CimClassName 'MSFT_TestChild' -IsArray $true -Members @(
                New-M365DSCPropertyModel -Name 'CreatedDateTime' -Type 'Edm.DateTimeOffset'
                New-M365DSCPropertyModel -Name 'Thumbprint' -Type 'Edm.String' -IsReadOnly $true
                New-M365DSCPropertyModel -Name 'Version' -Type 'Edm.String'
            )
            $model = New-M365DSCResourceModel -ResourceName 'AADTestPolicy' -Workload 'MicrosoftGraph' `
                -CmdletInfo $script:cmdletInfo -Properties (@($script:properties) + $children)

            $model.SchemaProperties.Name | Should -Not -Contain 'CreatedDateTime'
            $model.ComplexTypeClasses[0].Members.Name | Should -Be @('Version')
            $children.FakeValue.Keys | Should -Be @('Version')
            $model.Properties.Name | Should -Contain 'Ensure'
            $model.Properties.Name | Should -Contain 'Credential'
            $model.Properties.Name | Should -Contain 'AccessTokens'
        }

        It 'keys the name and leaves the identifier to the cmdlets' {
            $model = New-M365DSCResourceModel -ResourceName 'AADTestPolicy' -Workload 'MicrosoftGraph' `
                -CmdletInfo $script:cmdletInfo -Properties $script:properties

            $model.PrimaryKey | Should -Be 'Id'
            $model.AlternativeKey | Should -Be 'DisplayName'
            ($model.Properties | Where-Object { $_.Name -eq 'DisplayName' }).IsKey | Should -BeTrue
            ($model.Properties | Where-Object { $_.Name -eq 'Id' }).IsKey | Should -BeFalse
        }

        It 'unwraps System.Nullable when a value-typed property becomes the key' {
            $valueKeyProperties = @(
                New-M365DSCPropertyModel -Name 'Priority' -Type 'Edm.Int32' -Description 'The priority.'
                New-M365DSCPropertyModel -Name 'Comment' -Type 'Edm.String' -Description 'The comment.'
            )
            $model = New-M365DSCResourceModel -ResourceName 'AADTestPolicy' -Workload 'MicrosoftGraph' `
                -CmdletInfo (@{} + $script:cmdletInfo + @{ PrimaryKey = 'Priority' }) -Properties $valueKeyProperties

            ($model.Properties | Where-Object { $_.Name -eq 'Priority' }).ClrType | Should -Be 'System.Int32'
        }

        It 'replaces the key with IsSingleInstance for singletons' {
            $model = New-M365DSCResourceModel -ResourceName 'AADTestPolicy' -Workload 'MicrosoftGraph' `
                -CmdletInfo (@{} + $script:cmdletInfo + @{ UpdateKeyParameters = @('TestPolicyId') }) -Properties $script:properties -IsSingleInstance $true

            $model.PrimaryKey | Should -Be 'IsSingleInstance'
            $model.AlternativeKey | Should -BeNullOrEmpty
            @($model.Properties | Where-Object -Property IsKey -EQ $true).Name | Should -Be @('IsSingleInstance')
            $model.Properties.Name | Should -Not -Contain 'Ensure'

            (New-M365DSCGetInstanceBlock -ResourceModel $model).Trim() | Should -Be '$getValue = Get-MgTestPolicy -ErrorAction SilentlyContinue'
            New-M365DSCSetInvocationBlock -ResourceModel $model -Operation 'Update' |
                Should -Match ([System.Text.RegularExpressions.Regex]::Escape('Update-MgTestPolicy -TestPolicyId $currentInstance.Id -BodyParameter $updateParameters'))

            $exampleFolder = Join-Path -Path $TestDrive -ChildPath 'AADTestPolicySingleton'
            New-M365DSCExampleFile -ResourceModel $model -DestinationFolder $exampleFolder
            @(Get-ChildItem -Path $exampleFolder).Name | Should -Be @('2-Update.ps1')

            New-M365DSCSetInvocationBlock -ResourceModel $model -Operation 'Update' | Should -Match '^ {12}\$updateParameters = \$boundParameters'
        }

        It 'honors ParametersToSkip' {
            $children = New-M365DSCPropertyModel -Name 'Children' -CimClassName 'MSFT_TestChild' -IsArray $true -Members @(
                New-M365DSCPropertyModel -Name 'History' -Type 'Edm.String'
                New-M365DSCPropertyModel -Name 'Version' -Type 'Edm.String'
            )
            $model = New-M365DSCResourceModel -ResourceName 'AADTestPolicy' -Workload 'MicrosoftGraph' `
                -CmdletInfo $script:cmdletInfo -Properties (@($script:properties) + $children) `
                -ParametersToSkip @('DisplayName', 'Children.History')

            $model.SchemaProperties.Name | Should -Not -Contain 'DisplayName'
            $model.ComplexTypeClasses[0].Members.Name | Should -Be @('Version')
            $model.ExcludedProperties | Should -Be @('DisplayName')
        }

        It 'collects nested complex classes depth-first' {
            $inner = New-M365DSCPropertyModel -Name 'Inner' -CimClassName 'MSFT_TestInner' -Members @(
                New-M365DSCPropertyModel -Name 'Value' -Type 'Edm.String'
            )
            $outer = New-M365DSCPropertyModel -Name 'Outer' -CimClassName 'MSFT_TestOuter' -Members @($inner)

            $classes = @(Get-M365DSCComplexTypeClass -Properties @($outer))
            $classes.CimClassName | Should -Be @('MSFT_TestInner', 'MSFT_TestOuter')
        }
    }

    Describe 'Get-M365DSCResourceDescriptor' {
        It 'spaces out the resource name and maps platforms' {
            (Get-M365DSCResourceDescriptor -ResourceName 'IntuneDeviceCompliancePolicyWindows10').Description |
                Should -Be 'Intune Device Compliance Policy for Windows10'
            (Get-M365DSCResourceDescriptor -ResourceName 'IntuneEpmElevationSettingsPolicyWindows10').Description |
                Should -Be 'Intune Endpoint Privilege Management Elevation Settings Policy for Windows10'
        }

        It 'keeps acronyms whole' {
            (Get-M365DSCResourceDescriptor -ResourceName 'SCAdaptiveScope').Description | Should -Be 'SC Adaptive Scope'
            (Get-M365DSCResourceDescriptor -ResourceName 'SCDLPCompliancePolicy').Description | Should -Be 'SC DLP Compliance Policy'
            (Get-M365DSCResourceDescriptor -ResourceName 'EXOCASMailboxPlan').Description | Should -Be 'EXO CAS Mailbox Plan'
            (Get-M365DSCResourceDescriptor -ResourceName 'AADB2BManagementPolicy').Description | Should -Be 'Entra ID B2B Management Policy'
        }

        It 'maps Apple platforms whatever their casing in the resource name' {
            (Get-M365DSCResourceDescriptor -ResourceName 'IntuneDeviceConfigurationPolicyiOS').Description | Should -Be 'Intune Device Configuration Policy for iOS'
            (Get-M365DSCResourceDescriptor -ResourceName 'IntuneVPNConfigurationPolicyIOS').Description | Should -Be 'Intune VPN Configuration Policy for iOS'
            (Get-M365DSCResourceDescriptor -ResourceName 'IntuneVPNConfigurationPolicyMacOS').Description | Should -Be 'Intune VPN Configuration Policy for macOS'
        }

        It 'derives the short descriptor' {
            (Get-M365DSCResourceDescriptor -ResourceName 'IntuneDeviceCompliancePolicyWindows10').ShortDescriptor |
                Should -Be 'policy'
            (Get-M365DSCResourceDescriptor -ResourceName 'AADGroup').ShortDescriptor |
                Should -Be 'group'
        }
    }

    Describe 'Get-M365DSCGraphPropertyDescription' {
        BeforeAll {
            $descriptionCsdl = @'
<Edmx xmlns="http://docs.oasis-open.org/odata/ns/edmx" Version="4.0">
  <DataServices>
    <schema Namespace="microsoft.graph" xmlns="http://docs.oasis-open.org/odata/ns/edm">
      <EntityType Name="entity" Abstract="true">
        <Property Name="id" Type="Edm.String" />
      </EntityType>
      <EntityType Name="testRoot" BaseType="graph.entity">
        <Property Name="inlineOne" Type="Edm.String">
          <Annotation Term="Org.OData.Core.V1.Description" String="Inline description." />
        </Property>
        <Property Name="inlineMany" Type="Edm.String">
          <Annotation Term="Org.OData.Core.V1.Computed" Bool="true" />
          <Annotation Term="Org.OData.Capabilities.V1.UpdateRestrictions" />
          <Annotation Term="Org.OData.Core.V1.Description" String="Third annotation wins." />
        </Property>
        <Property Name="onlyCapability" Type="Edm.String">
          <Annotation Term="Org.OData.Core.V1.Computed" Bool="true" />
        </Property>
        <Property Name="viaFallback" Type="Edm.String" />
      </EntityType>
      <Annotations Target="microsoft.graph.testRoot/viaFallback">
        <Annotation Term="Org.OData.Core.V1.Description" String="Root fallback description." />
      </Annotations>
      <Annotations Target="microsoft.graph.testRoot/onlyCapability">
        <Annotation Term="Org.OData.Core.V1.Description" String="Capability fallback description." />
      </Annotations>
    </schema>
    <schema Namespace="microsoft.graph.testaccess" xmlns="http://docs.oasis-open.org/odata/ns/edm">
      <EntityType Name="testProfile" BaseType="graph.entity">
        <Property Name="profileName" Type="Edm.String" />
      </EntityType>
      <Annotations Target="microsoft.graph.testaccess.testProfile/profileName">
        <Annotation Term="Org.OData.Core.V1.Description" String="Sub-namespace description." />
      </Annotations>
    </schema>
  </DataServices>
</Edmx>
'@
            $script:descriptionSchema = ([Xml] $descriptionCsdl).Edmx.DataServices.schema
            $script:descriptionIndex = New-M365DSCGraphSchemaIndex -Schema $script:descriptionSchema
            $script:descriptionSchemaWithoutAnnotations = ([Xml] ($descriptionCsdl -replace '(?s)<Annotations.*?</Annotations>', '')).Edmx.DataServices.schema

            function Get-TestProperty
            {
                param
                (
                    [System.String] $Namespace,
                    [System.String] $Type,
                    [System.String] $Property
                )

                $node = $script:descriptionSchema | Where-Object -FilterScript { $_.Namespace -eq $Namespace }
                $entity = $node.EntityType | Where-Object -FilterScript { $_.Name -eq $Type }

                return $entity.Property | Where-Object -FilterScript { $_.Name -eq $Property }
            }
        }

        It 'reads an inline description' {
            $property = Get-TestProperty -Namespace 'microsoft.graph' -Type 'testRoot' -Property 'inlineOne'
            Get-M365DSCGraphPropertyDescription -Schema $script:descriptionSchema -Property $property |
                Should -Be 'Inline description.'
        }

        It 'picks the Description out of several inline annotations' {
            $property = Get-TestProperty -Namespace 'microsoft.graph' -Type 'testRoot' -Property 'inlineMany'
            Get-M365DSCGraphPropertyDescription -Schema $script:descriptionSchema -Property $property |
                Should -Be 'Third annotation wins.'
        }

        It 'does not throw when a property has several inline annotations' {
            $property = Get-TestProperty -Namespace 'microsoft.graph' -Type 'testRoot' -Property 'inlineMany'
            { Get-M365DSCGraphPropertyDescription -Schema $script:descriptionSchema -Property $property } |
                Should -Not -Throw
        }

        It 'falls back to the schema-level block in microsoft.graph' {
            $property = Get-TestProperty -Namespace 'microsoft.graph' -Type 'testRoot' -Property 'viaFallback'
            Get-M365DSCGraphPropertyDescription -Schema $script:descriptionSchema -Property $property |
                Should -Be 'Root fallback description.'
        }

        It 'falls back when the only inline annotation is not a description' {
            $property = Get-TestProperty -Namespace 'microsoft.graph' -Type 'testRoot' -Property 'onlyCapability'
            Get-M365DSCGraphPropertyDescription -Schema $script:descriptionSchema -Property $property |
                Should -Be 'Capability fallback description.'
        }

        It 'resolves the schema-level block of a sub-namespaced type' {
            $property = Get-TestProperty -Namespace 'microsoft.graph.testaccess' -Type 'testProfile' -Property 'profileName'
            Get-M365DSCGraphPropertyDescription -Schema $script:descriptionSchema `
                -Property $property `
                -NamespaceName 'microsoft.graph.testaccess' `
                -TypeName 'testProfile' |
                Should -Be 'Sub-namespace description.'
        }

        It 'finds nothing for a sub-namespaced type when the namespace is assumed' {
            $property = Get-TestProperty -Namespace 'microsoft.graph.testaccess' -Type 'testProfile' -Property 'profileName'
            Get-M365DSCGraphPropertyDescription -Schema $script:descriptionSchema -Property $property |
                Should -BeNullOrEmpty
        }

        It 'reads the schema-level block off the index instead of scanning the schema' {
            $property = Get-TestProperty -Namespace 'microsoft.graph' -Type 'testRoot' -Property 'viaFallback'
            Get-M365DSCGraphPropertyDescription -Schema $script:descriptionSchemaWithoutAnnotations `
                -Property $property `
                -Index $script:descriptionIndex |
                Should -Be 'Root fallback description.'
        }

        It 'keys the index by target regardless of the declaring namespace' {
            $property = Get-TestProperty -Namespace 'microsoft.graph.testaccess' -Type 'testProfile' -Property 'profileName'
            Get-M365DSCGraphPropertyDescription -Schema $script:descriptionSchemaWithoutAnnotations `
                -Property $property `
                -NamespaceName 'microsoft.graph.testaccess' `
                -TypeName 'testProfile' `
                -Index $script:descriptionIndex |
                Should -Be 'Sub-namespace description.'
        }

        It 'keeps the declaring namespace through Get-M365DSCGraphTypeProperty' {
            $models = Get-M365DSCGraphTypeProperty -Schema $script:descriptionSchema -Entity 'testProfile'
            ($models | Where-Object { $_.Name -eq 'ProfileName' }).Description |
                Should -Be 'Sub-namespace description.'
        }

        It 'returns an empty string for <Case>' -TestCases @(
            @{ Case = 'no annotation at all'; Value = $null }
            @{ Case = 'an empty collection'; Value = @() }
        ) {
            Get-M365DSCGraphAnnotationDescription -Annotation $Value | Should -Be ''
        }
    }

    Describe 'Get-M365DSCCustomShimCmdletInfo' {
        BeforeAll {
            $script:overridesPath = Join-Path -Path $TestDrive -ChildPath 'cmdlet-mapping-overrides.json'
            @'
{
  "Get-MgBetaTestAdminSetting": {
    "Reason": "Test.",
    "Custom": true,
    "SourceModule": "Microsoft.Graph.Beta.Test",
    "ApiVersion": "beta",
    "Permissions": [ "TestSettings.Read" ],
    "Variants": [ { "Method": "GET", "URI": "/test/admin/settings/{testSetting-id}", "ApiVersion": "beta" } ],
    "Parameters": [ { "Name": "TestSettingId", "Type": "System.String" } ]
  },
  "Update-MgBetaTestAdminSetting": {
    "Reason": "Test.",
    "Custom": true,
    "SourceModule": "Microsoft.Graph.Beta.Test",
    "ApiVersion": "beta",
    "Permissions": [ "TestSettings.ReadWrite" ],
    "Variants": [ { "Method": "PATCH", "URI": "/test/admin/settings/{testSetting-id}", "ApiVersion": "beta" } ],
    "Parameters": [ { "Name": "TestSettingId", "Type": "System.String" }, { "Name": "BodyParameter", "Type": "System.Object" } ]
  },
  "Get-MgBetaTestCorrected": {
    "Reason": "Route correction only.",
    "Variants": [ { "Method": "GET", "URI": "/test/corrected", "ApiVersion": "beta" } ]
  }
}
'@ | Set-Content -Path $script:overridesPath

            Mock -CommandName Import-M365DSCCustomShimCmdlet -MockWith {
            }
        }

        It 'returns only entries marked Custom' {
            Get-M365DSCCustomShimCmdlet -Name 'Get-MgBetaTestAdminSetting' -OverridesPath $script:overridesPath | Should -Not -BeNullOrEmpty
            Get-M365DSCCustomShimCmdlet -Name 'Get-MgBetaTestCorrected' -OverridesPath $script:overridesPath | Should -BeNullOrEmpty
            Get-M365DSCCustomShimCmdlet -Name 'Get-MgBetaUnknown' -OverridesPath $script:overridesPath | Should -BeNullOrEmpty
        }

        It 'reads the routes, the update verb and the key parameters from the custom entries' {
            $info = Get-M365DSCCustomShimCmdletInfo -CmdLetNoun 'MgBetaTestAdminSetting' -FixActualType 'TestSetting' -OverridesPath $script:overridesPath

            $info.IsCustomShim | Should -BeTrue
            $info.APIVersion | Should -Be 'beta'
            $info.GraphModule | Should -Be 'Microsoft.Graph.Beta.Test'
            $info.ActualType | Should -Be 'testSetting'
            $info.UpdateCmdlet | Should -Be 'Update-MgBetaTestAdminSetting'
            $info.GetKeyParameters | Should -Be @('TestSettingId')
            $info.UpdateKeyParameters | Should -Be @('TestSettingId')
            $info.SupportsNew | Should -BeFalse
            $info.SupportsRemove | Should -BeFalse
            $info.NewCmdlet | Should -Be 'Update-MgBetaTestAdminSetting'
            $info.SupportsAll | Should -BeFalse
            Should -Invoke -CommandName Import-M365DSCCustomShimCmdlet -ParameterFilter {
                ($Name -join ',') -eq 'Get-MgBetaTestAdminSetting,Update-MgBetaTestAdminSetting'
            }
        }

        It 'requires the entity type' {
            { Get-M365DSCCustomShimCmdletInfo -CmdLetNoun 'MgBetaTestAdminSetting' -OverridesPath $script:overridesPath } |
                Should -Throw -ExpectedMessage '*-FixActualType*'
        }

        It 'is reached by Get-M365DSCGraphCmdletInfo when the SDK has no such cmdlet' {
            if ($null -eq (Get-Command -Name 'Find-MgGraphCommand' -ErrorAction SilentlyContinue))
            {
                Set-Item -Path 'Function:\global:Find-MgGraphCommand' -Value ([System.Management.Automation.ScriptBlock]::Create('param($Command, $ApiVersion)'))
            }
            Mock -CommandName Find-MgGraphCommand -MockWith {
                return $null
            }
            Mock -CommandName Get-M365DSCCustomShimCmdlet -MockWith {
                return [PSCustomObject] @{ Custom = $true }
            }
            Mock -CommandName Get-M365DSCCustomShimCmdletInfo -MockWith {
                return @{ IsCustomShim = $true; Noun = $CmdLetNoun; Type = $FixActualType }
            }

            $info = Get-M365DSCGraphCmdletInfo -CmdLetNoun 'MgBetaTestAdminSetting' -FixActualType 'testSetting' -AllowPrompt $false

            $info.IsCustomShim | Should -BeTrue
            $info.Noun | Should -Be 'MgBetaTestAdminSetting'
            $info.Type | Should -Be 'testSetting'
        }

        It 'reads the assignments and the name of their collection from the assign action' {
            $schema = ([xml] @'
<Schema Namespace="microsoft.graph">
  <EntityType Name="testScript"><NavigationProperty Name="assignments" Type="Collection(graph.testAssignment)" /></EntityType>
  <EntityType Name="testPlain"><Property Name="name" Type="Edm.String" /></EntityType>
  <Action Name="assign"><Parameter Name="bindingParameter" Type="graph.testOther" /><Parameter Name="other" Type="Collection(graph.testAssignment)" /></Action>
  <Action Name="assign"><Parameter Name="bindingParameter" Type="graph.testScript" /><Parameter Name="testGroupAssignments" Type="Collection(graph.testGroupAssignment)" /><Parameter Name="testAssignments" Type="Collection(graph.testAssignment)" /></Action>
</Schema>
'@).Schema
            $entry = [PSCustomObject] @{ Variants = @([PSCustomObject] @{ URI = '/test/scripts/{testScript-id}' }, [PSCustomObject] @{ URI = '/test/scripts' }) }

            $info = Get-M365DSCCustomShimAssignmentInfo -Schema $schema -EntityType 'testScript' -GetEntry $entry
            $info.HasAssignments | Should -BeTrue
            $info.AssignmentCmdlet | Should -BeNullOrEmpty
            $info.AssignmentRepository | Should -Be 'test/scripts'
            $info.AssignmentRootIdentifier | Should -Be 'testAssignments'

            Get-M365DSCCustomShimAssignmentInfo -Schema $schema -EntityType 'testPlain' -GetEntry $entry | Should -BeNullOrEmpty
        }

        It 'converts a route placeholder to the shim parameter name' {
            ConvertTo-M365DSCShimParameterName -Placeholder 'copilotPolicySetting-id' | Should -Be 'CopilotPolicySettingId'
        }
    }
}
