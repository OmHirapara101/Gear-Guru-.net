using System.Collections.Generic;

namespace GearGuruWeb.Common
{
    /// <summary>
    /// Encapsulates the badge colour scheme for every Status / Priority value used across
    /// the app (Request Status, Equipment Status, Priority, Technician availability).
    /// A single dictionary lookup drives the CSS classes applied to every status badge,
    /// so colours are defined in exactly one place.
    /// </summary>
    public static class StatusColorMap
    {
        public class ColorSet
        {
            public string BackgroundCss { get; set; }
            public string TextCss { get; set; }
            public string DotCss { get; set; }
            public string HexBackground { get; set; }
            public string HexText { get; set; }
            public string HexDot { get; set; }
        }

        private static readonly Dictionary<string, ColorSet> Map = new Dictionary<string, ColorSet>
        {
            // Request statuses
            { "Pending",            new ColorSet { BackgroundCss = "badge-amber",  TextCss = "badge-amber-text",  DotCss = "dot-amber",  HexBackground = "#FFFBEB", HexText = "#B45309", HexDot = "#FBBF24" } },
            { "Assigned",           new ColorSet { BackgroundCss = "badge-blue",   TextCss = "badge-blue-text",   DotCss = "dot-blue",   HexBackground = "#EFF6FF", HexText = "#1D4ED8", HexDot = "#3B82F6" } },
            { "In Progress",        new ColorSet { BackgroundCss = "badge-violet", TextCss = "badge-violet-text", DotCss = "dot-violet", HexBackground = "#F5F3FF", HexText = "#6D28D9", HexDot = "#8B5CF6" } },
            { "Completed",          new ColorSet { BackgroundCss = "badge-green",  TextCss = "badge-green-text",  DotCss = "dot-green",  HexBackground = "#F0FDF4", HexText = "#15803D", HexDot = "#22C55E" } },
            { "Rejected",           new ColorSet { BackgroundCss = "badge-red",    TextCss = "badge-red-text",    DotCss = "dot-red",    HexBackground = "#FEF2F2", HexText = "#B91C1C", HexDot = "#EF4444" } },

            // Equipment statuses
            { "Active",             new ColorSet { BackgroundCss = "badge-green",  TextCss = "badge-green-text",  DotCss = "dot-green",  HexBackground = "#F0FDF4", HexText = "#15803D", HexDot = "#22C55E" } },
            { "Under Maintenance",  new ColorSet { BackgroundCss = "badge-amber",  TextCss = "badge-amber-text",  DotCss = "dot-amber",  HexBackground = "#FFFBEB", HexText = "#B45309", HexDot = "#FBBF24" } },
            { "Inactive",           new ColorSet { BackgroundCss = "badge-slate",  TextCss = "badge-slate-text",  DotCss = "dot-slate",  HexBackground = "#F1F5F9", HexText = "#475569", HexDot = "#94A3B8" } },

            // Technician availability
            { "Available",          new ColorSet { BackgroundCss = "badge-green",  TextCss = "badge-green-text",  DotCss = "dot-green",  HexBackground = "#F0FDF4", HexText = "#15803D", HexDot = "#22C55E" } },
            { "On Task",            new ColorSet { BackgroundCss = "badge-blue",   TextCss = "badge-blue-text",   DotCss = "dot-blue",   HexBackground = "#EFF6FF", HexText = "#1D4ED8", HexDot = "#3B82F6" } },
            { "Off Duty",           new ColorSet { BackgroundCss = "badge-slate",  TextCss = "badge-slate-text",  DotCss = "dot-slate",  HexBackground = "#F1F5F9", HexText = "#475569", HexDot = "#94A3B8" } },

            // Priority
            { "Low",                new ColorSet { BackgroundCss = "badge-slate",  TextCss = "badge-slate-text",  DotCss = "dot-slate",  HexBackground = "#F1F5F9", HexText = "#475569", HexDot = "#94A3B8" } },
            { "Medium",             new ColorSet { BackgroundCss = "badge-amber",  TextCss = "badge-amber-text",  DotCss = "dot-amber",  HexBackground = "#FFFBEB", HexText = "#B45309", HexDot = "#FBBF24" } },
            { "High",               new ColorSet { BackgroundCss = "badge-orange", TextCss = "badge-orange-text", DotCss = "dot-orange", HexBackground = "#FFF7ED", HexText = "#C2410C", HexDot = "#F97316" } },
            { "Critical",           new ColorSet { BackgroundCss = "badge-red",    TextCss = "badge-red-text",    DotCss = "dot-red",    HexBackground = "#FEF2F2", HexText = "#B91C1C", HexDot = "#EF4444" } },
        };

        private static readonly ColorSet Fallback =
            new ColorSet { BackgroundCss = "badge-slate", TextCss = "badge-slate-text", DotCss = "dot-slate", HexBackground = "#F1F5F9", HexText = "#475569", HexDot = "#94A3B8" };

        /// <summary>Returns the ColorSet for a given Status/Priority value, or a neutral fallback.</summary>
        public static ColorSet Get(string statusOrPriority)
        {
            if (string.IsNullOrEmpty(statusOrPriority)) return Fallback;
            ColorSet set;
            return Map.TryGetValue(statusOrPriority, out set) ? set : Fallback;
        }

        /// <summary>Convenience: returns "badge-blue badge-blue-text" style combined CSS class string.</summary>
        public static string GetCssClass(string statusOrPriority)
        {
            var c = Get(statusOrPriority);
            return c.BackgroundCss + " " + c.TextCss;
        }
    }
}
