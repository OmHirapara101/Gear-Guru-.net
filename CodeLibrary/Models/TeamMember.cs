namespace GearGuruWeb.Models
{
    /// <summary>
    /// Technician-focused projection of a UserAccount used on Teams/Assignment screens.
    /// Inherits shared identity fields from UserAccount and adds team-specific metrics.
    /// </summary>
    public class TeamMember : UserAccount
    {
        public int TasksActive { get; set; }
    }
}
