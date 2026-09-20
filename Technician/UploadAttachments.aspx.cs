using System;
using System.IO;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;
using GearGuruWeb.Models;

/// <summary>Technician uploads before/after photos or service reports against a task.</summary>
public partial class Technician_UploadAttachments : System.Web.UI.Page
{
    private readonly RequestBLL _requestBll = new RequestBLL();

    private int RequestId { get { return Convert.ToInt32(Request.QueryString["id"]); } }

    protected void Page_Load(object sender, EventArgs e)
    {
        lnkBack.HRef = "RequestDetails.aspx?id=" + RequestId;
        if (!IsPostBack)
        {
            var req = _requestBll.GetById(RequestId);
            if (req == null) { Response.Redirect("~/Technician/MyTasks.aspx"); return; }
            litCode.Text = req.RequestCode;
            litTitle.Text = req.Title;
            BindAttachments();
        }
    }

    private void BindAttachments()
    {
        var list = _requestBll.GetAttachments(RequestId);
        rptAttachments.DataSource = list;
        rptAttachments.DataBind();
        lblNone.Visible = list.Count == 0;
    }

    protected void cvFile_ServerValidate(object source, System.Web.UI.WebControls.ServerValidateEventArgs args)
    {
        args.IsValid = fileUpload.HasFile;
    }

    protected void btnUpload_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;
        try
        {
            string extension = Path.GetExtension(fileUpload.FileName).ToLowerInvariant();
            string fileType = "File";
            if (extension == ".pdf") fileType = "PDF";
            else if (extension == ".jpg" || extension == ".jpeg" || extension == ".png") fileType = "Image";
            else if (extension == ".xls" || extension == ".xlsx") fileType = "Excel";

            string uploadFolder = Server.MapPath("~/App_Data/Uploads/");
            if (!Directory.Exists(uploadFolder)) Directory.CreateDirectory(uploadFolder);

            string uniqueName = Guid.NewGuid().ToString("N") + extension;
            fileUpload.SaveAs(Path.Combine(uploadFolder, uniqueName));

            _requestBll.AddAttachment(new AttachmentFile
            {
                RequestId = RequestId,
                FileName = fileUpload.FileName,
                FileType = fileType,
                FileSizeKB = fileUpload.PostedFile.ContentLength / 1024,
                FilePath = "~/App_Data/Uploads/" + uniqueName,
                UploadedByUserId = SessionHelper.CurrentUserId
            });

            lblSuccess.Text = "File uploaded successfully.";
            lblSuccess.Visible = true;
            BindAttachments();
        }
        catch (Exception ex)
        {
            lblError.Text = "Upload failed: " + ex.Message;
            lblError.Visible = true;
        }
    }
}
