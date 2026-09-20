using System;

namespace GearGuruWeb.Models
{
    /// <summary>
    /// Represents a maintenance request raised against a piece of Equipment,
    /// moving through the lifecycle: Pending -> Assigned -> In Progress -> Completed / Rejected.
    /// </summary>
    public class MaintenanceRequest
    {
        public int RequestId { get; set; }
        public string RequestCode { get; set; }
        public string Title { get; set; }
        public int EquipmentId { get; set; }
        public string EquipmentName { get; set; }
        public string EquipmentCode { get; set; }
        public string EquipmentCategory { get; set; }
        public DateTime? EquipmentLastServiceDate { get; set; }
        public string EquipmentSerialNumber { get; set; }
        public string Location { get; set; }
        public string Priority { get; set; }            // Low | Medium | High | Critical
        public string Status { get; set; }               // Pending | Assigned | In Progress | Completed | Rejected
        public string Description { get; set; }
        public int SubmittedByUserId { get; set; }
        public string SubmittedByName { get; set; }
        public int? AssignedToUserId { get; set; }
        public string AssignedToName { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime UpdatedAt { get; set; }
        public DateTime? ResolvedAt { get; set; }

        public bool IsUnassigned { get { return !AssignedToUserId.HasValue; } }
        public bool IsClosed { get { return Status == "Completed" || Status == "Rejected"; } }
    }
}
