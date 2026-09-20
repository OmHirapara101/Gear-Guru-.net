namespace GearGuruWeb.Models
{
    public class AdminDashboardStats
    {
        public int TotalEquipment { get; set; }
        public int EquipmentUnderMaintenance { get; set; }
        public int OpenRequests { get; set; }
        public int CriticalOpen { get; set; }
        public int ActiveTechnicians { get; set; }
        public int TechniciansOnTask { get; set; }
        public int CompletedThisMonth { get; set; }
    }

    public class TechDashboardStats
    {
        public int TotalAssigned { get; set; }
        public int ActiveTasks { get; set; }
        public int Completed { get; set; }
    }

    public class UserDashboardStats
    {
        public int TotalRequests { get; set; }
        public int Pending { get; set; }
        public int InProgress { get; set; }
        public int Completed { get; set; }
    }
}
