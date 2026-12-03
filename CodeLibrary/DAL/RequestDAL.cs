using System;
using System.Data;
using System.Data.SqlClient;
using GearGuruWeb.Models;

namespace GearGuruWeb.DAL
{
    /// <summary>Data access for MaintenanceRequests, their timeline, comments and attachments.</summary>
    public class RequestDAL
    {
        public DataTable GetAll(string search, string status, string priority, int? assignedToUserId, int? submittedByUserId)
        {
            return DbHelper.ExecuteTable("sp_Request_GetAll",
                DbHelper.Param("@Search", string.IsNullOrWhiteSpace(search) ? null : search),
                DbHelper.Param("@Status", status),
                DbHelper.Param("@Priority", priority),
                DbHelper.Param("@AssignedToUserId", (object)assignedToUserId ?? DBNull.Value),
                DbHelper.Param("@SubmittedByUserId", (object)submittedByUserId ?? DBNull.Value));
        }

        public MaintenanceRequest GetById(int requestId)
        {
            var table = DbHelper.ExecuteTable("sp_Request_GetById", DbHelper.Param("@RequestId", requestId));
            return table.Rows.Count == 0 ? null : MapRow(table.Rows[0]);
        }

        public string GetNextCode()
        {
            var outputParam = DbHelper.OutputParam("@NextCode", SqlDbType.NVarChar, 20);
            using (var conn = new SqlConnection(System.Configuration.ConfigurationManager
                       .ConnectionStrings["GearGuruConnection"].ConnectionString))
            using (var cmd = new SqlCommand("sp_Request_NextCode", conn) { CommandType = CommandType.StoredProcedure })
            {
                cmd.Parameters.Add(outputParam);
                conn.Open();
                cmd.ExecuteNonQuery();
                return outputParam.Value.ToString();
            }
        }

        public int? FindAvailableTechnicianForAutoAssign(int maxActiveTasks = 3)
        {
            string query = @"
                SELECT TOP 1 u.UserId
                FROM dbo.Users u
                LEFT JOIN dbo.MaintenanceRequests r 
                    ON r.AssignedToUserId = u.UserId 
                   AND r.IsDeleted = 0 
                   AND r.Status IN ('Assigned', 'In Progress')
                WHERE u.Role = 'Technician' 
                  AND u.IsActive = 1 
                  AND ISNULL(u.TechStatus, 'Available') <> 'Off Duty'
                GROUP BY u.UserId, u.TechStatus
                HAVING COUNT(r.RequestId) < @MaxTasks
                ORDER BY COUNT(r.RequestId) ASC, 
                         CASE WHEN ISNULL(u.TechStatus, 'Available') = 'Available' THEN 0 ELSE 1 END, 
                         u.UserId ASC;";

            using (var conn = new SqlConnection(System.Configuration.ConfigurationManager
                       .ConnectionStrings["GearGuruConnection"].ConnectionString))
            using (var cmd = new SqlCommand(query, conn))
            {
                cmd.Parameters.Add(new SqlParameter("@MaxTasks", SqlDbType.Int) { Value = maxActiveTasks });
                conn.Open();
                object result = cmd.ExecuteScalar();
                if (result != null && result != DBNull.Value)
                {
                    return Convert.ToInt32(result);
                }
                return null;
            }
        }

        public int Insert(MaintenanceRequest req)
        {
            var outputParam = DbHelper.OutputParam("@NewRequestId", SqlDbType.Int);
            using (var conn = new SqlConnection(System.Configuration.ConfigurationManager
                       .ConnectionStrings["GearGuruConnection"].ConnectionString))
            using (var cmd = new SqlCommand("sp_Request_Insert", conn) { CommandType = CommandType.StoredProcedure })
            {
                cmd.Parameters.Add(DbHelper.Param("@RequestCode", req.RequestCode));
                cmd.Parameters.Add(DbHelper.Param("@Title", req.Title));
                cmd.Parameters.Add(DbHelper.Param("@EquipmentId", req.EquipmentId));
                cmd.Parameters.Add(DbHelper.Param("@Location", req.Location));
                cmd.Parameters.Add(DbHelper.Param("@Priority", req.Priority));
                cmd.Parameters.Add(DbHelper.Param("@Description", req.Description));
                cmd.Parameters.Add(DbHelper.Param("@SubmittedByUserId", req.SubmittedByUserId));
                cmd.Parameters.Add(outputParam);
                conn.Open();
                cmd.ExecuteNonQuery();
                return (int)outputParam.Value;
            }
        }

        public void UpdateStatus(int requestId, string newStatus, int byUserId, string note)
        {
            DbHelper.ExecuteNonQuery("sp_Request_UpdateStatus",
                DbHelper.Param("@RequestId", requestId),
                DbHelper.Param("@NewStatus", newStatus),
                DbHelper.Param("@ByUserId", byUserId),
                DbHelper.Param("@Note", note));
        }

        public void AssignTechnician(int requestId, int technicianUserId, int byUserId, string note)
        {
            DbHelper.ExecuteNonQuery("sp_Request_AssignTechnician",
                DbHelper.Param("@RequestId", requestId),
                DbHelper.Param("@TechnicianUserId", technicianUserId),
                DbHelper.Param("@ByUserId", byUserId),
                DbHelper.Param("@Note", note));
        }

        public DataTable GetStatusCounts()
        {
            return DbHelper.ExecuteTable("sp_Request_StatusCounts");
        }

        public DataTable GetTimeline(int requestId)
        {
            return DbHelper.ExecuteTable("sp_Timeline_GetByRequest", DbHelper.Param("@RequestId", requestId));
        }

        public DataTable GetTimelineByUser(int byUserId, int topN)
        {
            return DbHelper.ExecuteTable("sp_Timeline_GetByUser", DbHelper.Param("@ByUserId", byUserId), DbHelper.Param("@TopN", topN));
        }

        public void AddComment(int requestId, int userId, string commentText)
        {
            DbHelper.ExecuteNonQuery("sp_Comment_Insert",
                DbHelper.Param("@RequestId", requestId),
                DbHelper.Param("@UserId", userId),
                DbHelper.Param("@CommentText", commentText));
        }

        public DataTable GetComments(int requestId)
        {
            return DbHelper.ExecuteTable("sp_Comment_GetByRequest", DbHelper.Param("@RequestId", requestId));
        }

        public void AddAttachment(AttachmentFile file)
        {
            DbHelper.ExecuteNonQuery("sp_Attachment_Insert",
                DbHelper.Param("@RequestId", file.RequestId),
                DbHelper.Param("@FileName", file.FileName),
                DbHelper.Param("@FileType", file.FileType),
                DbHelper.Param("@FileSizeKB", file.FileSizeKB),
                DbHelper.Param("@FilePath", file.FilePath),
                DbHelper.Param("@UploadedByUserId", file.UploadedByUserId));
        }

        public DataTable GetAttachments(int requestId)
        {
            return DbHelper.ExecuteTable("sp_Attachment_GetByRequest", DbHelper.Param("@RequestId", requestId));
        }

        public void DeleteAttachment(int attachmentId)
        {
            DbHelper.ExecuteNonQuery("sp_Attachment_Delete", DbHelper.Param("@AttachmentId", attachmentId));
        }

        public static MaintenanceRequest MapRow(DataRow row)
        {
            var req = new MaintenanceRequest
            {
                RequestId = Convert.ToInt32(row["RequestId"]),
                RequestCode = row["RequestCode"].ToString(),
                Title = row["Title"].ToString(),
                EquipmentId = Convert.ToInt32(row["EquipmentId"]),
                EquipmentName = row["EquipmentName"].ToString(),
                Location = row["Location"] == DBNull.Value ? null : row["Location"].ToString(),
                Priority = row["Priority"].ToString(),
                Status = row["Status"].ToString(),
                Description = row["Description"] == DBNull.Value ? null : row["Description"].ToString(),
                SubmittedByUserId = Convert.ToInt32(row["SubmittedByUserId"]),
                SubmittedByName = row["SubmittedByName"].ToString(),
                AssignedToUserId = row["AssignedToUserId"] == DBNull.Value ? (int?)null : Convert.ToInt32(row["AssignedToUserId"]),
                AssignedToName = row["AssignedToName"] == DBNull.Value ? null : row["AssignedToName"].ToString(),
                CreatedAt = Convert.ToDateTime(row["CreatedAt"]),
                UpdatedAt = Convert.ToDateTime(row["UpdatedAt"]),
                ResolvedAt = row["ResolvedAt"] == DBNull.Value ? (DateTime?)null : Convert.ToDateTime(row["ResolvedAt"])
            };
            if (row.Table.Columns.Contains("EquipmentCode") && row["EquipmentCode"] != DBNull.Value)
                req.EquipmentCode = row["EquipmentCode"].ToString();
            if (row.Table.Columns.Contains("EquipmentCategory") && row["EquipmentCategory"] != DBNull.Value)
                req.EquipmentCategory = row["EquipmentCategory"].ToString();
            if (row.Table.Columns.Contains("LastServiceDate") && row["LastServiceDate"] != DBNull.Value)
                req.EquipmentLastServiceDate = Convert.ToDateTime(row["LastServiceDate"]);
            if (row.Table.Columns.Contains("SerialNumber") && row["SerialNumber"] != DBNull.Value)
                req.EquipmentSerialNumber = row["SerialNumber"].ToString();
            return req;
        }
    }
}
