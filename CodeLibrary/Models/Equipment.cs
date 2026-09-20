using System;

namespace GearGuruWeb.Models
{
    /// <summary>Represents a physical maintainable asset.</summary>
    public class Equipment
    {
        public int EquipmentId { get; set; }
        public string EquipmentCode { get; set; }
        public string Name { get; set; }
        public string Category { get; set; }
        public string Location { get; set; }
        public string Status { get; set; }             // Active | Under Maintenance | Inactive
        public string SerialNumber { get; set; }
        public string Manufacturer { get; set; }
        public string Model { get; set; }
        public DateTime? PurchaseDate { get; set; }
        public DateTime? WarrantyExpiry { get; set; }
        public DateTime? LastServiceDate { get; set; }
        public int? AssignedToUserId { get; set; }
        public string AssignedToName { get; set; }
        public string Notes { get; set; }
        public DateTime CreatedAt { get; set; }

        public bool IsUnderMaintenance { get { return Status == "Under Maintenance"; } }
    }
}
