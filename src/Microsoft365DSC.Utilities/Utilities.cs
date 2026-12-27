using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using System.Management.Automation;

namespace Microsoft365DSC.Utilities
{
    public static class Utilities
    {
        /// <summary>
        /// The property names every resource carries for authentication. Callers build their own
        /// set from these so each keeps its own string comparer.
        /// </summary>
        public static IReadOnlyList<string> AuthenticationPropertyNames { get; } =
        [
            "Credential", "ApplicationId", "ApplicationSecret", "TenantId", "CertificateThumbprint",
            "CertificatePath", "CertificatePassword", "ManagedIdentity", "AccessTokens"
        ];

        /// <summary>
        /// The property names whose values are masked in logs and reports.
        /// </summary>
        public static IReadOnlyList<string> SecretPropertyNames { get; } =
        [
            "AccessTokens", "AdDomainPassword", "ApplicationSecret", "AuthPassword",
            "AzureOperationalInsightsWorkspaceKey", "CertificatePassword", "CertificatePath",
            "CertificateThumbprint", "ClientSecret", "CommunityString", "Credential", "Password",
            "PreSharedKey", "PrivPassword", "SdnApiToken", "ZoneRedundancyPreSharedKey"
        ];

        /// <summary>
        /// The authentication properties an exported configuration sets for each connection mode.
        /// </summary>
        public static IReadOnlyDictionary<string, IReadOnlyList<string>> ConnectionModePropertyNames { get; } =
            new Dictionary<string, IReadOnlyList<string>>(StringComparer.OrdinalIgnoreCase)
            {
                ["ServicePrincipalWithThumbprint"] = ["ApplicationId", "CertificateThumbprint", "TenantId"],
                ["ServicePrincipalWithSecret"] = ["ApplicationId", "ApplicationSecret", "TenantId"],
                ["ServicePrincipalWithPath"] = ["ApplicationId", "CertificatePath", "CertificatePassword", "TenantId"],
                ["CredentialsWithTenantId"] = ["Credential", "TenantId"],
                ["CredentialsWithApplicationId"] = ["Credential", "ApplicationId"],
                ["Credentials"] = ["Credential"],
                ["ManagedIdentity"] = ["ManagedIdentity", "TenantId"],
                ["AccessTokens"] = ["AccessTokens", "TenantId"]
            };

        private static readonly HashSet<string> AuthenticationPropertySet =
            new(AuthenticationPropertyNames, StringComparer.OrdinalIgnoreCase);

        private static readonly HashSet<string> SecretPropertySet =
            new(SecretPropertyNames, StringComparer.OrdinalIgnoreCase);

        public static bool IsAuthenticationProperty(string name)
        {
            return AuthenticationPropertySet.Contains(name);
        }

        /// <summary>
        /// Whether the value of a property must be masked in logs and reports.
        /// </summary>
        /// <param name="name">The name of a property, or the path of a nested property such as
        /// <c>Settings[0].Password</c>.</param>
        /// <returns><c>true</c> when the property contains a secret.</returns>
        public static bool IsSecretProperty(string name)
        {
            if (string.IsNullOrEmpty(name))
            {
                return false;
            }

            return SecretPropertySet.Contains(name.Substring(name.LastIndexOf('.') + 1));
        }

        public static string NormalizeLineEndings(string text)
        {
            return text.IndexOf('\r') < 0 ? text : text.Replace("\r\n", "\n");
        }

        /// <summary>
        /// The characters that cannot appear in a DSC instance name without escaping. The
        /// smart quotes are listed by code point because this file is written in ASCII.
        /// </summary>
        private static readonly char[] UnsupportedInstanceNameCharacters =
        [
            '<', '>', ':', '"', '/', '\\', '|', '?', '*', '\'', '[', ']', '(', ')', '`', '$', ' ',
            (char)0x2019, (char)0x201C, (char)0x201D, (char)0x201E, (char)0x201F
        ];

        /// <summary>
        /// Replaces every character that would need escaping inside a DSC instance name with
        /// an underscore.
        /// </summary>
        /// <param name="input">The value to turn into an instance name segment.</param>
        /// <returns>A value that renders the same wherever it is written.</returns>
        public static string RemoveSpecialCharacters(string input)
        {
            if (string.IsNullOrEmpty(input) || input.IndexOfAny(UnsupportedInstanceNameCharacters) < 0)
            {
                return input;
            }

            char[] characters = input.ToCharArray();
            for (int i = 0; i < characters.Length; i++)
            {
                if (Array.IndexOf(UnsupportedInstanceNameCharacters, characters[i]) >= 0)
                {
                    characters[i] = '_';
                }
            }

            return new string(characters);
        }

        /// <summary>
        /// Method to update special characters in strings.
        /// This method handles the conversion of special characters similar to Update-M365DSCSpecialCharacters.
        /// This function updates special characters in a string to be escaped in a DSC configuration.
        /// The function replaces the following characters:
        ///     - 0x201C = “
        ///     - 0x201D = ”
        ///     - 0x201E = „
        /// </summary>
        /// <param name="input">The input string to process</param>
        /// <returns>The processed string with special characters updated</returns>
        public static string UpdateSpecialCharacters(string input)
        {
            input = input.Replace(((char)0x201C).ToString(), "`" + ((char)0x201C).ToString());
            input = input.Replace(((char)0x201D).ToString(), "`" + ((char)0x201D).ToString());
            input = input.Replace(((char)0x201E).ToString(), "`" + ((char)0x201E).ToString());
            return input;
        }

        public static List<Hashtable> FilterHashtablesByResourceAndKey(IEnumerable<object> hashtables, string resourceName, string key, string? keyValue)
        {
            List<Hashtable> results = [];
            foreach (Hashtable entry in hashtables.Cast<Hashtable>())
            {
                if (entry["ResourceName"]?.ToString() == resourceName &&
                    entry[key]?.ToString() == keyValue)
                {
                    results.Add(entry);
                }
            }
            return results;
        }

        public static Array UnwrapArray(Array array)
        {
            object[] unwrapped = new object[array.Length];
            for (int i = 0; i < array.Length; i++)
            {
                object? item = array.GetValue(i);
                unwrapped[i] = item is PSObject psObject ? psObject.BaseObject : item;
            }
            return unwrapped;
        }

        public static List<string> UnwrapArrayToStrings(Array array)
        {
            List<string> results = [];
            foreach (object item in array)
            {
                object? innerItem = item;
                if (item is PSObject psObject)
                    innerItem = psObject.BaseObject;

                if (innerItem is string str)
                    results.Add(str);
                else
                    results.Add(innerItem.ToString());
            }
            return results;
        }
    }
}
