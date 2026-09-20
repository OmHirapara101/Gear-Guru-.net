using System;
using System.Collections.Generic;
using System.Data;
using GearGuruWeb.DAL;

namespace GearGuruWeb.BLL
{
    public class NotificationItem
    {
        public int NotificationId { get; set; }
        public int UserId { get; set; }
        public string Message { get; set; }
        public bool IsRead { get; set; }
        public DateTime CreatedAt { get; set; }
    }

    /// <summary>Business logic for in-app notifications shown in the TopNav bell icon.</summary>
    public class NotificationBLL
    {
        private readonly NotificationDAL _dal = new NotificationDAL();

        public List<NotificationItem> GetRecent(int userId, int topN = 10)
        {
            var table = _dal.GetByUser(userId, topN);
            var list = new List<NotificationItem>();
            foreach (DataRow row in table.Rows)
            {
                list.Add(new NotificationItem
                {
                    NotificationId = Convert.ToInt32(row["NotificationId"]),
                    UserId = Convert.ToInt32(row["UserId"]),
                    Message = row["Message"].ToString(),
                    IsRead = Convert.ToBoolean(row["IsRead"]),
                    CreatedAt = Convert.ToDateTime(row["CreatedAt"])
                });
            }
            return list;
        }

        public void Notify(int userId, string message)
        {
            _dal.Insert(userId, message);
        }

        public void MarkAllRead(int userId)
        {
            _dal.MarkAllRead(userId);
        }

        public int GetUnreadCount(int userId)
        {
            return _dal.GetUnreadCount(userId);
        }
    }
}
