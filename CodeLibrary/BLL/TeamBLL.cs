using System.Collections.Generic;
using GearGuruWeb.Models;

namespace GearGuruWeb.BLL
{
    /// <summary>Business logic for the technician team roster (thin wrapper delegating to UserBLL).</summary>
    public class TeamBLL
    {
        private readonly UserBLL _userBll = new UserBLL();

        public List<TeamMember> GetAllTechnicians()
        {
            return _userBll.GetTeam();
        }

        public void SetAvailability(int technicianUserId, string status)
        {
            _userBll.UpdateTechnicianStatus(technicianUserId, status);
        }
    }
}
