using System;

namespace GearGuruWeb.Models
{
    /// <summary>A file (photo, report, document) attached to a maintenance request.</summary>
    public class AttachmentFile
    {
        public int AttachmentId { get; set; }
        public int RequestId { get; set; }
        public string FileName { get; set; }
        public string FileType { get; set; }     // PDF | Image | Excel | File
        public int FileSizeKB { get; set; }
        public string FilePath { get; set; }
        public int UploadedByUserId { get; set; }
        public DateTime UploadedAt { get; set; }

        public string DisplaySize
        {
            get { return FileSizeKB > 1024 ? Math.Round(FileSizeKB / 1024.0, 1) + " MB" : FileSizeKB + " KB"; }
        }

        public string IconClass
        {
            get
            {
                switch (FileType)
                {
                    case "PDF": return "icon-pdf";
                    case "Image": return "icon-image";
                    case "Excel": return "icon-excel";
                    default: return "icon-file";
                }
            }
        }
    }
}
