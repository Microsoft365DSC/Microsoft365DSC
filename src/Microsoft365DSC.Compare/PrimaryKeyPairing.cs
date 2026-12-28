using System;
using System.Collections;
using System.Collections.Generic;
using System.Linq;
using System.Text;

namespace Microsoft365DSC.Compare
{
    /// <summary>
    /// Aligns the elements of two complex arrays by the primary keys their CIM class declares.
    /// A drift is then reported against the element that carries it, not against the element
    /// that shares its index.
    /// </summary>
    internal static class PrimaryKeyPairing
    {
        private const char KeySeparator = (char)31;
        private static readonly string NullKeyMarker = ((char)1).ToString();

        /// <summary>
        /// Returns the names that pair the elements, or none when the scalar keys of a class
        /// that also declares mandatory arrays or complex values do not identify an element.
        /// </summary>
        public static List<string> KeysFor(ClassDefinition definition, object[] desired, object[] current)
        {
            List<string> keys = definition.PairingKeys;
            if (keys.Count == definition.Mandatory.Names.Count || (AreUnique(desired, keys) && AreUnique(current, keys)))
            {
                return keys;
            }

            return [];
        }

        private static bool AreUnique(object[] items, List<string> keys)
        {
            HashSet<string> seen = new(StringComparer.OrdinalIgnoreCase);
            foreach (object item in items)
            {
                if (item is Hashtable hash && !seen.Add(PrimaryKeyOf(hash, keys)))
                {
                    return false;
                }
            }

            return true;
        }

        public static bool CanPair(object[] items, List<string> primaryKeyNames)
        {
            foreach (object item in items)
            {
                if (item is not Hashtable hash)
                {
                    return false;
                }

                foreach (string primaryKey in primaryKeyNames)
                {
                    if (!hash.ContainsKey(primaryKey) || hash[primaryKey] is null)
                    {
                        return false;
                    }
                }
            }

            return true;
        }

        public static (
            List<(Hashtable desired, Hashtable? matched, int desiredIndex)> pairs,
            List<(Hashtable extra, int currentIndex)> extras)
            Pair(
                object[] desired,
                object[] current,
                List<string> primaryKeyNames,
                Func<Hashtable, Hashtable, int, bool> areEqual)
        {
            Dictionary<string, List<int>> currentByKey = new(StringComparer.OrdinalIgnoreCase);
            for (int j = 0; j < current.Length; j++)
            {
                if (current[j] is not Hashtable currentHash)
                {
                    continue;
                }

                string key = PrimaryKeyOf(currentHash, primaryKeyNames);
                if (!currentByKey.TryGetValue(key, out List<int> indexes))
                {
                    indexes = [];
                    currentByKey[key] = indexes;
                }

                indexes.Add(j);
            }

            List<(Hashtable desired, Hashtable? matched, int desiredIndex)> pairs = [];
            bool[] consumed = new bool[current.Length];

            // Elements that share a key are paired with an equal one first. The desired element with the
            // most properties chooses first because it fits the fewest current elements.
            Dictionary<int, int> equalPairs = [];
            IEnumerable<IGrouping<string, int>> desiredByKey = Enumerable.Range(0, desired.Length)
                .Where(index => desired[index] is Hashtable)
                .GroupBy(index => PrimaryKeyOf((Hashtable)desired[index], primaryKeyNames), StringComparer.OrdinalIgnoreCase);
            foreach (IGrouping<string, int> group in desiredByKey)
            {
                if (!currentByKey.TryGetValue(group.Key, out List<int> candidates) || (candidates.Count < 2 && group.Count() < 2))
                {
                    continue;
                }

                foreach (int i in group.OrderByDescending(index => ((Hashtable)desired[index]).Count))
                {
                    int j = candidates.FindIndex(index => !consumed[index] && areEqual((Hashtable)desired[i], (Hashtable)current[index], i));
                    if (j >= 0)
                    {
                        equalPairs[i] = candidates[j];
                        consumed[candidates[j]] = true;
                    }
                }
            }

            for (int i = 0; i < desired.Length; i++)
            {
                if (desired[i] is not Hashtable desiredHash)
                {
                    continue;
                }

                Hashtable? match = null;
                if (equalPairs.TryGetValue(i, out int equalIndex))
                {
                    match = (Hashtable)current[equalIndex];
                }
                else if (currentByKey.TryGetValue(PrimaryKeyOf(desiredHash, primaryKeyNames), out List<int> candidates))
                {
                    int j = candidates.FindIndex(index => !consumed[index]);
                    if (j >= 0)
                    {
                        consumed[candidates[j]] = true;
                        match = (Hashtable)current[candidates[j]];
                    }
                }

                pairs.Add((desiredHash, match, i));
            }

            List<(Hashtable extra, int currentIndex)> extras = [];
            for (int j = 0; j < current.Length; j++)
            {
                if (!consumed[j] && current[j] is Hashtable extraHash)
                {
                    extras.Add((extraHash, j));
                }
            }

            return (pairs, extras);
        }

        public static HashSet<string> SkippedKeys(
            List<string> primaryKeyNames,
            HashSet<string>? includedSet,
            bool isIntunePolicyAssignment)
        {
            HashSet<string> skipped = new(StringComparer.OrdinalIgnoreCase);
            foreach (string primaryKey in primaryKeyNames)
            {
                if (isIntunePolicyAssignment && string.Equals(primaryKey, "dataType", StringComparison.OrdinalIgnoreCase))
                {
                    continue;
                }

                if (includedSet is not null && includedSet.Contains(primaryKey))
                {
                    continue;
                }

                skipped.Add(primaryKey);
            }

            return skipped;
        }

        private static string PrimaryKeyOf(Hashtable hash, List<string> primaryKeyNames)
        {
            if (primaryKeyNames.Count == 1)
            {
                return GetStringValue(hash, primaryKeyNames[0]) ?? NullKeyMarker;
            }

            StringBuilder builder = new();
            foreach (string primaryKey in primaryKeyNames)
            {
                if (builder.Length > 0)
                {
                    builder.Append(KeySeparator);
                }

                builder.Append(GetStringValue(hash, primaryKey) ?? NullKeyMarker);
            }

            return builder.ToString();
        }

        private static string? GetStringValue(Hashtable hash, string key)
        {
            if (hash is null || !hash.ContainsKey(key))
            {
                return null;
            }

            return hash[key]?.ToString();
        }
    }
}
