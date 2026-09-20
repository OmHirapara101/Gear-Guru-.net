using GearGuruWeb.DAL;
using GearGuruWeb.Models;

namespace GearGuruWeb.BLL
{
    /// <summary>Business logic for role-specific dashboard summary statistics.</summary>
    public class DashboardBLL
    {
        private readonly DashboardDAL _dal = new DashboardDAL();

        public AdminDashboardStats GetAdminStats() { return _dal.GetAdminStats(); }
        public TechDashboardStats GetTechStats(int technicianUserId) { return _dal.GetTechStats(technicianUserId); }
        public UserDashboardStats GetUserStats(int submittedByUserId) { return _dal.GetUserStats(submittedByUserId); }
    }
}
