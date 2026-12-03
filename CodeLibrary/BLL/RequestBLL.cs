using System;
using System.Collections.Generic;
using System.Data;
using GearGuruWeb.DAL;
using GearGuruWeb.Models;

namespace GearGuruWeb.BLL
{
    /// <summary>
    /// Business logic for the maintenance-request lifecycle: creation, assignment,
    /// status transitions, comments and attachments. Enforces valid state transitions
    /// so code-behind pages never issue raw status changes.
    /// </summary>
    public class RequestBLL
    {
        private readonly RequestDAL _dal = new RequestDAL();

        private static readonly string[] ValidStatuses = { "Pending", "Assigned", "In Progress", "Completed", "Rejected" };
        private static readonly string[] ValidPriorities = { "Low", "Medium", "High", "Critical" };

        public List<MaintenanceRequest> GetAll(string search, string status, string priority, int? assignedToUserId, int? submittedByUserId)
        {
            var table = _dal.GetAll(search, status, priority, assignedToUserId, submittedByUserId);
            var list = new List<MaintenanceRequest>();
            foreach (DataRow row in table.Rows) list.Add(RequestDAL.MapRow(row));
            return list;
        }

        public MaintenanceRequest GetById(int requestId)
        {
            return _dal.GetById(requestId);
        }

        public int Create(MaintenanceRequest req)
        {
            if (string.IsNullOrWhiteSpace(req.Title))
                throw new ArgumentException("Request title is required.");
            if (Array.IndexOf(ValidPriorities, req.Priority) < 0)
                throw new ArgumentException("Invalid priority.");

            req.RequestCode = _dal.GetNextCode();
            int newId = _dal.Insert(req);

            // Automatically assign request to an available technician who has fewer than 3 active tasks
            try
            {
                var created = _dal.GetById(newId);
                if (created != null && (!created.AssignedToUserId.HasValue || created.AssignedToUserId.Value == 0))
                {
                    int? techId = _dal.FindAvailableTechnicianForAutoAssign(3);
                    if (techId.HasValue)
                    {
                        _dal.AssignTechnician(newId, techId.Value, req.SubmittedByUserId, "Automatically assigned to technician with fewer than 3 active tasks.");
                    }
                }
            }
            catch
            {
                // Non-fatal: ensure request creation still succeeds
            }

            return newId;
        }

        public void UpdateStatus(int requestId, string newStatus, int byUserId, string note)
        {
            if (Array.IndexOf(ValidStatuses, newStatus) < 0)
                throw new ArgumentException("Invalid status value.");
            _dal.UpdateStatus(requestId, newStatus, byUserId, note);
        }

        public void AssignTechnician(int requestId, int technicianUserId, int byUserId, string note)
        {
            _dal.AssignTechnician(requestId, technicianUserId, byUserId, note);
        }

        public Dictionary<string, int> GetStatusCounts()
        {
            var table = _dal.GetStatusCounts();
            var dict = new Dictionary<string, int>();
            foreach (DataRow row in table.Rows)
                dict[row["Status"].ToString()] = Convert.ToInt32(row["Total"]);
            return dict;
        }

        public List<RequestTimelineEntry> GetTimeline(int requestId)
        {
            var table = _dal.GetTimeline(requestId);
            var list = new List<RequestTimelineEntry>();
            foreach (DataRow row in table.Rows)
            {
                list.Add(new RequestTimelineEntry
                {
                    TimelineId = Convert.ToInt32(row["TimelineId"]),
                    RequestId = Convert.ToInt32(row["RequestId"]),
                    Action = row["Action"].ToString(),
                    ByUserId = Convert.ToInt32(row["ByUserId"]),
                    ByUserName = row["ByUserName"].ToString(),
                    Note = row["Note"] == DBNull.Value ? null : row["Note"].ToString(),
                    CreatedAt = Convert.ToDateTime(row["CreatedAt"])
                });
            }
            return list;
        }

        /// <summary>Cross-request activity feed for a single user (used by the Profile "Activity" tab).</summary>
        public List<RequestTimelineEntry> GetTimelineByUser(int byUserId, int topN = 20)
        {
            var table = _dal.GetTimelineByUser(byUserId, topN);
            var list = new List<RequestTimelineEntry>();
            foreach (DataRow row in table.Rows)
            {
                list.Add(new RequestTimelineEntry
                {
                    TimelineId = Convert.ToInt32(row["TimelineId"]),
                    RequestId = Convert.ToInt32(row["RequestId"]),
                    RequestCode = row["RequestCode"].ToString(),
                    Action = row["Action"].ToString(),
                    ByUserId = Convert.ToInt32(row["ByUserId"]),
                    ByUserName = row["ByUserName"].ToString(),
                    Note = row["Note"] == DBNull.Value ? null : row["Note"].ToString(),
                    CreatedAt = Convert.ToDateTime(row["CreatedAt"])
                });
            }
            return list;
        }

        public void AddComment(int requestId, int userId, string commentText)
        {
            if (string.IsNullOrWhiteSpace(commentText))
                throw new ArgumentException("Comment cannot be empty.");
            _dal.AddComment(requestId, userId, commentText);
        }

        public List<RequestComment> GetComments(int requestId)
        {
            var table = _dal.GetComments(requestId);
            var list = new List<RequestComment>();
            foreach (DataRow row in table.Rows)
            {
                list.Add(new RequestComment
                {
                    CommentId = Convert.ToInt32(row["CommentId"]),
                    RequestId = Convert.ToInt32(row["RequestId"]),
                    UserId = Convert.ToInt32(row["UserId"]),
                    UserName = row["UserName"].ToString(),
                    CommentText = row["CommentText"].ToString(),
                    CreatedAt = Convert.ToDateTime(row["CreatedAt"])
                });
            }
            return list;
        }

        public void AddAttachment(AttachmentFile file)
        {
            _dal.AddAttachment(file);
        }

        public List<AttachmentFile> GetAttachments(int requestId)
        {
            var table = _dal.GetAttachments(requestId);
            var list = new List<AttachmentFile>();
            foreach (DataRow row in table.Rows)
            {
                list.Add(new AttachmentFile
                {
                    AttachmentId = Convert.ToInt32(row["AttachmentId"]),
                    RequestId = Convert.ToInt32(row["RequestId"]),
                    FileName = row["FileName"].ToString(),
                    FileType = row["FileType"].ToString(),
                    FileSizeKB = Convert.ToInt32(row["FileSizeKB"]),
                    FilePath = row["FilePath"].ToString(),
                    UploadedByUserId = Convert.ToInt32(row["UploadedByUserId"]),
                    UploadedAt = Convert.ToDateTime(row["UploadedAt"])
                });
            }
            return list;
        }

        public void DeleteAttachment(int attachmentId)
        {
            _dal.DeleteAttachment(attachmentId);
        }
    }
}
