using System;
using System.Collections;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Runtime.CompilerServices;

namespace Microsoft365DSC.Compare
{
    /// <summary>
    /// Decides which properties identify one instance of a resource, so two configurations can be
    /// paired instance by instance before their values are compared.
    /// </summary>
    public static class ResourceKeyResolver
    {
        private static readonly HashSet<string> DisplayNameResources = new(StringComparer.OrdinalIgnoreCase)
        {
            "AADGroup", "IntuneDeviceEnrollmentPlatformRestriction", "TeamsChannel", "TeamsTeam"
        };

        private static readonly ConditionalWeakTable<SchemaIndex, KeyNameCache> Caches = new();

        /// <summary>
        /// Resolves the key property names for a parsed resource instance.
        /// </summary>
        /// <param name="resource">A parsed resource, including its ResourceName.</param>
        /// <param name="schema">The deserialized SchemaDefinition.json.</param>
        /// <returns>The key property names, or an empty array when the resource declares none.</returns>
        public static string[] Resolve(Hashtable resource, IEnumerable<object> schema)
        {
            if (resource is null)
            {
                throw new ArgumentNullException(nameof(resource));
            }

            return Resolve(resource["ResourceName"]?.ToString(), schema);
        }

        /// <summary>
        /// Resolves the key property names for a resource type.
        /// </summary>
        /// <param name="resourceName">The resource name without the MSFT_ prefix.</param>
        /// <param name="schema">The deserialized SchemaDefinition.json.</param>
        /// <returns>The key property names, or an empty array when the resource declares none.</returns>
        public static string[] Resolve(string? resourceName, IEnumerable<object> schema)
        {
            return [.. Resolve(resourceName, SchemaIndex.For(schema))];
        }

        internal static string[] Resolve(string? resourceName, SchemaIndex schema)
        {
            if (string.IsNullOrEmpty(resourceName))
            {
                return [];
            }

            return Caches.GetValue(schema, static index => new KeyNameCache(index)).Get(resourceName!);
        }

        private static string[] ResolveUncached(string resourceName, SchemaIndex schema)
        {
            if (!schema.TryGetResource(resourceName, out ClassDefinition definition))
            {
                return [];
            }

            MandatoryParameters mandatory = definition.Mandatory;

            if (mandatory.Contains("IsSingleInstance"))
            {
                return ["IsSingleInstance"];
            }

            if (mandatory.Contains("DisplayName") && DisplayNameResources.Contains(resourceName))
            {
                return ResolveDisplayNameResource(resourceName, definition);
            }

            if (mandatory.Contains("Identity"))
            {
                return ["Identity"];
            }

            if (mandatory.Contains("Name"))
            {
                return ["Name"];
            }

            if (mandatory.Contains("Url"))
            {
                return ["Url"];
            }

            if (mandatory.Contains("Organization"))
            {
                return ["Organization"];
            }

            if (mandatory.Contains("CDNType"))
            {
                return ["CDNType"];
            }

            if (Is(resourceName, "SCComplianceSearchAction") && mandatory.Contains("Action"))
            {
                return ["SearchName", "Action"];
            }

            if (Is(resourceName, "SCAuditConfigurationPolicy") && mandatory.Contains("Workload"))
            {
                return ["Workload"];
            }

            if (Is(resourceName, "SPOSiteDesign") && mandatory.Contains("Title"))
            {
                return ["Title"];
            }

            if (mandatory.Contains("SiteDesignTitle"))
            {
                return ["SiteDesignTitle"];
            }

            if (Is(resourceName, "SPOStorageEntity") && mandatory.Contains("Key"))
            {
                return ["Key"];
            }

            if (mandatory.Contains("Usage"))
            {
                return ["Usage"];
            }

            if (mandatory.Contains("OrgWideAccount"))
            {
                return ["OrgWideAccount"];
            }

            if (Is(resourceName, "EXOTenantAllowBlockListItems"))
            {
                List<string> names = [];
                foreach (string name in mandatory.Names)
                {
                    if (!string.Equals(name, "Action", StringComparison.OrdinalIgnoreCase))
                    {
                        names.Add(name);
                    }
                }

                return [.. names];
            }

            return [.. mandatory.Names];
        }

        private static string[] ResolveDisplayNameResource(string resourceName, ClassDefinition definition)
        {
            if (Is(resourceName, "AADGroup") && definition.TryGetParameter("MailNickname", out _))
            {
                return ["DisplayName", "MailNickname"];
            }

            if (Is(resourceName, "IntuneDeviceEnrollmentPlatformRestriction") && DeclaresRestriction(definition))
            {
                return ["ResourceInstanceName"];
            }

            if (Is(resourceName, "TeamsChannel") && definition.TryGetParameter("TeamName", out _))
            {
                return ["TeamName", "DisplayName"];
            }

            return ["DisplayName"];
        }

        private static bool DeclaresRestriction(ClassDefinition definition)
        {
            foreach (string name in definition.ParameterNames)
            {
                if (name.EndsWith("Restriction", StringComparison.OrdinalIgnoreCase))
                {
                    return true;
                }
            }

            return false;
        }

        private static bool Is(string resourceName, string expected) =>
            string.Equals(resourceName, expected, StringComparison.OrdinalIgnoreCase);

        private sealed class KeyNameCache
        {
            private readonly SchemaIndex _schema;
            private readonly ConcurrentDictionary<string, string[]> _names = new(StringComparer.OrdinalIgnoreCase);
            private readonly Func<string, string[]> _resolve;

            public KeyNameCache(SchemaIndex schema)
            {
                _schema = schema;
                _resolve = ResolveFromSchema;
            }

            public string[] Get(string resourceName)
            {
                return _names.GetOrAdd(resourceName, _resolve);
            }

            private string[] ResolveFromSchema(string resourceName)
            {
                return ResolveUncached(resourceName, _schema);
            }
        }
    }
}
