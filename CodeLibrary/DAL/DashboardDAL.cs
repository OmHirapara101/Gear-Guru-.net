using System;
using System.Data;
using GearGuruWeb.Models;

namespace GearGuruWeb.DAL
{
    /// <summary>Data access for role-specific dashboard statistics.</summary>
    public class DashboardDAL
    {
        public AdminDashboardStats GetAdminStats()
        {
            var table = DbHelper.ExecuteTable("sp_Dashboard_AdminStats");
            if (table.Rows.Count == 0) return new AdminDashboardStats();
            var row = table.Rows[0];
            return new AdminDashboardStats
            {
                TotalEquipment = Convert.ToInt32(row["TotalEquipment"]),
                EquipmentUnderMaintenance = Convert.ToInt32(row["EquipmentUnderMaintenance"]),
                OpenRequests = Convert.ToInt32(row["OpenRequests"]),
                CriticalOpen = Convert.ToInt32(row["CriticalOpen"]),
                ActiveTechnicians = Convert.ToInt32(row["ActiveTechnicians"]),
                TechniciansOnTask = Convert.ToInt32(row["TechniciansOnTask"]),
                CompletedThisMonth = Convert.ToInt32(row["CompletedThisMonth"])
            };
        }

        public TechDashboardStats GetTechStats(int technicianUserId)
        {
            var table = DbHelper.ExecuteTable("sp_Dashboard_TechStats", DbHelper.Param("@TechnicianUserId", technicianUserId));
            if (table.Rows.Count == 0) return new TechDashboardStats();
            var row = table.Rows[0];
            return new TechDashboardStats
            {
                TotalAssigned = Convert.ToInt32(row["TotalAssigned"]),
                ActiveTasks = Convert.ToInt32(row["ActiveTasks"]),
                Completed = Convert.ToInt32(row["Completed"])
            };
        }

        public UserDashboardStats GetUserStats(int submittedByUserId)
        {
            var table = DbHelper.ExecuteTable("sp_Dashboard_UserStats", DbHelper.Param("@SubmittedByUserId", submittedByUserId));
            if (table.Rows.Count == 0) return new UserDashboardStats();
            var row = table.Rows[0];
            return new UserDashboardStats
            {
                TotalRequests = Convert.ToInt32(row["TotalRequests"]),
                Pending = Convert.ToInt32(row["Pending"]),
                InProgress = Convert.ToInt32(row["InProgress"]),
                Completed = Convert.ToInt32(row["Completed"])
            };
        }
    }
}
