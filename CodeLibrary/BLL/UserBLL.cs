using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using GearGuruWeb.Common;
using GearGuruWeb.DAL;
using GearGuruWeb.Models;

namespace GearGuruWeb.BLL
{
    /// <summary>
    /// Business logic for authentication, profile management and the technician roster.
    /// Encapsulates rules (password hashing, uniqueness, first-run seeding) on top of UserDAL.
    /// </summary>
    public class UserBLL
    {
        private readonly UserDAL _dal = new UserDAL();

        /// <summary>Validates credentials and returns the authenticated user, or null.</summary>
        public UserAccount Authenticate(string email, string plainTextPassword)
        {
            var user = _dal.GetByEmail(email);
            if (user == null || !user.IsActive) return null;
            if (!PasswordHasher.Verify(plainTextPassword, user.PasswordHash)) return null;
            _dal.UpdateLastLogin(user.UserId);
            return user;
        }

        public UserAccount GetById(int userId)
        {
            return _dal.GetById(userId);
        }

        public UserAccount GetByEmail(string email)
        {
            return _dal.GetByEmail(email);
        }

        public bool EmailExists(string email)
        {
            return _dal.GetByEmail(email) != null;
        }

        public int Register(UserAccount user, string plainTextPassword)
        {
            if (EmailExists(user.Email))
                throw new InvalidOperationException("An account with this email already exists.");

            user.PasswordHash = PasswordHasher.Hash(plainTextPassword);
            return _dal.Insert(user);
        }

        public void UpdateProfile(UserAccount user)
        {
            _dal.UpdateProfile(user);
        }

        public void ChangePassword(int userId, string currentPassword, string newPassword)
        {
            var user = _dal.GetById(userId);
            if (user == null) throw new InvalidOperationException("User not found.");
            if (!PasswordHasher.Verify(currentPassword, user.PasswordHash))
                throw new InvalidOperationException("Current password is incorrect.");

            _dal.ChangePassword(userId, PasswordHasher.Hash(newPassword));
        }

        /// <summary>Returns every user account across all three roles, for the admin User Management tab.</summary>
        public List<UserAccount> GetAllUsers()
        {
            var list = new List<UserAccount>();
            foreach (var role in new[] { "Admin", "Technician", "User" })
            {
                var table = _dal.GetAllByRole(role);
                foreach (DataRow row in table.Rows)
                {
                    list.Add(new UserAccount
                    {
                        UserId = Convert.ToInt32(row["UserId"]),
                        FullName = row["FullName"].ToString(),
                        Email = row["Email"].ToString(),
                        Role = row["Role"].ToString(),
                        EmployeeCode = row["EmployeeCode"] == DBNull.Value ? null : row["EmployeeCode"].ToString(),
                        IsActive = Convert.ToBoolean(row["IsActive"]),
                        LastLoginAt = row["LastLoginAt"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(row["LastLoginAt"])
                    });
                }
            }
            return list.OrderBy(u => u.FullName).ToList();
        }

        public List<TeamMember> GetTeam()
        {
            var table = _dal.GetTeam();
            var list = new List<TeamMember>();
            foreach (DataRow row in table.Rows)
            {
                list.Add(new TeamMember
                {
                    UserId = Convert.ToInt32(row["UserId"]),
                    EmployeeCode = row["EmployeeCode"] == DBNull.Value ? null : row["EmployeeCode"].ToString(),
                    FullName = row["FullName"].ToString(),
                    Role = row["Role"].ToString(),
                    Specialization = row["Specialization"] == DBNull.Value ? null : row["Specialization"].ToString(),
                    TechStatus = row["TechStatus"] == DBNull.Value ? "Available" : row["TechStatus"].ToString(),
                    Email = row["Email"].ToString(),
                    Phone = row["Phone"] == DBNull.Value ? null : row["Phone"].ToString(),
                    TasksActive = Convert.ToInt32(row["TasksActive"])
                });
            }
            return list;
        }

        public void UpdateTechnicianStatus(int userId, string status)
        {
            _dal.UpdateTechStatus(userId, status);
        }

        /// <summary>
        /// First-run seeding: if the Users table is empty, creates one demo account per role
        /// with a properly PBKDF2-hashed password (run once from Global.asax Application_Start).
        /// Default password for every seeded account is "GearGuru@123".
        /// </summary>
        public void SeedDemoUsersIfEmpty()
        {
            if (EmailExists("admin@gearguru.in")) return;

            const string demoPassword = "GearGuru@123";

            Register(new UserAccount
            {
                FullName = "Raj Vaja", Email = "admin@gearguru.in", Role = "Admin",
                Phone = "+91 98250 00001", Department = "Facilities Management", EmployeeCode = "ADM-001"
            }, demoPassword);

            Register(new UserAccount
            {
                FullName = "Om Hirapara", Email = "om.tech@gearguru.in", Role = "Technician",
                Phone = "+91 98250 00002", EmployeeCode = "T001", Specialization = "Electrical Systems", TechStatus = "Available"
            }, demoPassword);

            Register(new UserAccount
            {
                FullName = "Aarav Shah", Email = "aarav.tech@gearguru.in", Role = "Technician",
                Phone = "+91 98250 00003", EmployeeCode = "T002", Specialization = "Mechanical Systems", TechStatus = "On Task"
            }, demoPassword);

            Register(new UserAccount
            {
                FullName = "Meera Joshi", Email = "meera.tech@gearguru.in", Role = "Technician",
                Phone = "+91 98250 00004", EmployeeCode = "T003", Specialization = "HVAC Systems", TechStatus = "Available"
            }, demoPassword);

            Register(new UserAccount
            {
                FullName = "Priya Mehta", Email = "priya.user@gearguru.in", Role = "User",
                Phone = "+91 98250 00005", Department = "Production Floor"
            }, demoPassword);

            Register(new UserAccount
            {
                FullName = "Karan Patel", Email = "karan.user@gearguru.in", Role = "User",
                Phone = "+91 98250 00006", Department = "Warehouse"
            }, demoPassword);
        }
    }
}
