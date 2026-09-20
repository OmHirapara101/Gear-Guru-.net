using System.Data;
using System.Data.SqlClient;

namespace GearGuruWeb.DAL
{
    /// <summary>Data access for in-app notifications.</summary>
    public class NotificationDAL
    {
        public DataTable GetByUser(int userId, int topN)
        {
            return DbHelper.ExecuteTable("sp_Notification_GetByUser",
                DbHelper.Param("@UserId", userId), DbHelper.Param("@TopN", topN));
        }

        public void Insert(int userId, string message)
        {
            DbHelper.ExecuteNonQuery("sp_Notification_Insert",
                DbHelper.Param("@UserId", userId), DbHelper.Param("@Message", message));
        }

        public void MarkAllRead(int userId)
        {
            DbHelper.ExecuteNonQuery("sp_Notification_MarkAllRead", DbHelper.Param("@UserId", userId));
        }

        public int GetUnreadCount(int userId)
        {
            var outputParam = DbHelper.OutputParam("@Count", SqlDbType.Int);
            using (var conn = new SqlConnection(System.Configuration.ConfigurationManager
                       .ConnectionStrings["GearGuruConnection"].ConnectionString))
            using (var cmd = new SqlCommand("sp_Notification_UnreadCount", conn) { CommandType = CommandType.StoredProcedure })
            {
                cmd.Parameters.Add(DbHelper.Param("@UserId", userId));
                cmd.Parameters.Add(outputParam);
                conn.Open();
                cmd.ExecuteNonQuery();
                return outputParam.Value == System.DBNull.Value ? 0 : (int)outputParam.Value;
            }
        }
    }
}
