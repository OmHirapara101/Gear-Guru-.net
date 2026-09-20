using System;
using System.Data;
using System.Data.SqlClient;
using GearGuruWeb.Models;

namespace GearGuruWeb.DAL
{
    /// <summary>Data access for the Users table (authentication, profile, technician roster).</summary>
    public class UserDAL
    {
        public UserAccount GetByEmail(string email)
        {
            var table = DbHelper.ExecuteTable("sp_User_GetByEmail", DbHelper.Param("@Email", email));
            return table.Rows.Count == 0 ? null : MapRow(table.Rows[0]);
        }

        public UserAccount GetById(int userId)
        {
            var table = DbHelper.ExecuteTable("sp_User_GetById", DbHelper.Param("@UserId", userId));
            return table.Rows.Count == 0 ? null : MapRow(table.Rows[0]);
        }

        public DataTable GetAllByRole(string role)
        {
            return DbHelper.ExecuteTable("sp_User_GetAllByRole", DbHelper.Param("@Role", role));
        }

        public int Insert(UserAccount user)
        {
            var outputParam = DbHelper.OutputParam("@NewUserId", SqlDbType.Int);
            using (var conn = new SqlConnection(System.Configuration.ConfigurationManager
                       .ConnectionStrings["GearGuruConnection"].ConnectionString))
            using (var cmd = new SqlCommand("sp_User_Insert", conn) { CommandType = CommandType.StoredProcedure })
            {
                cmd.Parameters.Add(DbHelper.Param("@FullName", user.FullName));
                cmd.Parameters.Add(DbHelper.Param("@Email", user.Email));
                cmd.Parameters.Add(DbHelper.Param("@PasswordHash", user.PasswordHash));
                cmd.Parameters.Add(DbHelper.Param("@Role", user.Role));
                cmd.Parameters.Add(DbHelper.Param("@Phone", user.Phone));
                cmd.Parameters.Add(DbHelper.Param("@Department", user.Department));
                cmd.Parameters.Add(DbHelper.Param("@EmployeeCode", user.EmployeeCode));
                cmd.Parameters.Add(DbHelper.Param("@Specialization", user.Specialization));
                cmd.Parameters.Add(DbHelper.Param("@TechStatus", user.TechStatus));
                cmd.Parameters.Add(outputParam);
                conn.Open();
                cmd.ExecuteNonQuery();
                return (int)outputParam.Value;
            }
        }

        public void UpdateProfile(UserAccount user)
        {
            DbHelper.ExecuteNonQuery("sp_User_UpdateProfile",
                DbHelper.Param("@UserId", user.UserId),
                DbHelper.Param("@FullName", user.FullName),
                DbHelper.Param("@Email", user.Email),
                DbHelper.Param("@Phone", user.Phone),
                DbHelper.Param("@Department", user.Department),
                DbHelper.Param("@Location", user.Location),
                DbHelper.Param("@Bio", user.Bio),
                DbHelper.Param("@Specialization", user.Specialization));
        }

        public void ChangePassword(int userId, string newHash)
        {
            DbHelper.ExecuteNonQuery("sp_User_ChangePassword",
                DbHelper.Param("@UserId", userId), DbHelper.Param("@NewPasswordHash", newHash));
        }

        public void UpdateLastLogin(int userId)
        {
            DbHelper.ExecuteNonQuery("sp_User_UpdateLastLogin", DbHelper.Param("@UserId", userId));
        }

        public DataTable GetTeam()
        {
            return DbHelper.ExecuteTable("sp_Team_GetAll");
        }

        public void UpdateTechStatus(int userId, string status)
        {
            DbHelper.ExecuteNonQuery("sp_Team_UpdateStatus",
                DbHelper.Param("@UserId", userId), DbHelper.Param("@TechStatus", status));
        }

        private UserAccount MapRow(DataRow row)
        {
            return new UserAccount
            {
                UserId = Convert.ToInt32(row["UserId"]),
                FullName = row["FullName"].ToString(),
                Email = row["Email"].ToString(),
                PasswordHash = row["PasswordHash"].ToString(),
                Role = row["Role"].ToString(),
                Phone = row["Phone"] == DBNull.Value ? null : row["Phone"].ToString(),
                Department = row["Department"] == DBNull.Value ? null : row["Department"].ToString(),
                Location = row["Location"] == DBNull.Value ? null : row["Location"].ToString(),
                Bio = row["Bio"] == DBNull.Value ? null : row["Bio"].ToString(),
                EmployeeCode = row["EmployeeCode"] == DBNull.Value ? null : row["EmployeeCode"].ToString(),
                Specialization = row["Specialization"] == DBNull.Value ? null : row["Specialization"].ToString(),
                TechStatus = row["TechStatus"] == DBNull.Value ? null : row["TechStatus"].ToString(),
                IsActive = Convert.ToBoolean(row["IsActive"]),
                CreatedAt = Convert.ToDateTime(row["CreatedAt"]),
                LastLoginAt = row["LastLoginAt"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(row["LastLoginAt"])
            };
        }
    }
}
