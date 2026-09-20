using System;

namespace GearGuruWeb.Models
{
    /// <summary>
    /// Represents any authenticated account in the system (Admin, Technician, or User).
    /// Base entity for role-specific behaviour via the Role property.
    /// </summary>
    public class UserAccount
    {
        public int UserId { get; set; }
        public string FullName { get; set; }
        public string Email { get; set; }
        public string PasswordHash { get; set; }
        public string Role { get; set; }              // Admin | Technician | User
        public string Phone { get; set; }
        public string Department { get; set; }
        public string Location { get; set; }
        public string Bio { get; set; }
        public string EmployeeCode { get; set; }
        public string Specialization { get; set; }
        public string TechStatus { get; set; }         // Available | On Task | Off Duty
        public bool IsActive { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime? LastLoginAt { get; set; }

        public string FirstName
        {
            get { return string.IsNullOrEmpty(FullName) ? "" : FullName.Split(' ')[0]; }
        }

        public string Initials
        {
            get
            {
                if (string.IsNullOrWhiteSpace(FullName)) return "?";
                var parts = FullName.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
                string result = "";
                foreach (var p in parts)
                {
                    if (result.Length >= 2) break;
                    result += p[0];
                }
                return result.ToUpper();
            }
        }

        public bool IsAdmin { get { return Role == "Admin"; } }
        public bool IsTechnician { get { return Role == "Technician"; } }
        public bool IsEndUser { get { return Role == "User"; } }
    }
}
