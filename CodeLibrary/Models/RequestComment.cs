using System;

namespace GearGuruWeb.Models
{
    /// <summary>A user comment posted against a maintenance request.</summary>
    public class RequestComment
    {
        public int CommentId { get; set; }
        public int RequestId { get; set; }
        public int UserId { get; set; }
        public string UserName { get; set; }
        public string CommentText { get; set; }
        public DateTime CreatedAt { get; set; }
    }
}
