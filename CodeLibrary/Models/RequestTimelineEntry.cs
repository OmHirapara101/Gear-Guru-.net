using System;

namespace GearGuruWeb.Models
{
    /// <summary>A single audit/activity entry in a request's history.</summary>
    public class RequestTimelineEntry
    {
        public int TimelineId { get; set; }
        public int RequestId { get; set; }
        public string RequestCode { get; set; }
        public string Action { get; set; }
        public int ByUserId { get; set; }
        public string ByUserName { get; set; }
        public string Note { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}
