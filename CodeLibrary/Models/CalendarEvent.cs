using System;

namespace GearGuruWeb.Models
{
    /// <summary>A scheduled maintenance / preventive-maintenance calendar entry.</summary>
    public class CalendarEvent
    {
        public int EventId { get; set; }
        public string EventCode { get; set; }
        public string Title { get; set; }
        public DateTime EventDate { get; set; }
        public int? RequestId { get; set; }
        public int? AssignedToUserId { get; set; }
        public string AssignedToName { get; set; }
        public string Priority { get; set; }
        public string EventType { get; set; }
    }
}
