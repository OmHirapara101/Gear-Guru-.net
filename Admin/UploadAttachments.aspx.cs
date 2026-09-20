using System;
using System.IO;
using System.Web.UI.WebControls;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;
using GearGuruWeb.Models;

/// <summary>
/// Standalone attachments screen: pick which request to attach files to (or arrive
/// pre-selected via ?id=), then upload and browse that request's attachments.
/// </summary>
public partial class Admin_UploadAttachments : System.Web.UI.Page
{
    private readonly RequestBLL _requestBll = new RequestBLL();

    private int SelectedRequestId
    {
        get { return ViewState["SelectedRequestId"] == null ? 0 : (int)ViewState["SelectedRequestId"]; }
        set { ViewState["SelectedRequestId"] = value; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            BindRequestDropdown();

            int queryId;
            if (int.TryParse(Request.QueryString["id"], out queryId) && queryId > 0)
                SelectedRequestId = queryId;
            else if (ddlRequest.Items.Count > 0)
                SelectedRequestId = Convert.ToInt32(ddlRequest.Items[0].Value);

            if (SelectedRequestId > 0) ddlRequest.SelectedValue = SelectedRequestId.ToString();
            BindAttachments();
        }
    }

    private void BindRequestDropdown()
    {
        ddlRequest.Items.Clear();
        foreach (var req in _requestBll.GetAll(null, "All", "All", null, null))
            ddlRequest.Items.Add(new ListItem(req.RequestCode + " - " + req.Title, req.RequestId.ToString()));
    }

    private void BindAttachments()
    {
        if (SelectedRequestId <= 0) return;
        var list = _requestBll.GetAttachments(SelectedRequestId);
        litFileCount.Text = list.Count.ToString();
        rptAttachments.DataSource = list;
        rptAttachments.DataBind();
        lblNone.Visible = list.Count == 0;
    }

    protected void ddlRequest_SelectedIndexChanged(object sender, EventArgs e)
    {
        SelectedRequestId = Convert.ToInt32(ddlRequest.SelectedValue);
        BindAttachments();
    }

    protected void cvFile_ServerValidate(object source, ServerValidateEventArgs args)
    {
        args.IsValid = fileUpload.HasFile;
    }

    protected void btnUpload_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;
        if (SelectedRequestId <= 0)
        {
            lblError.Text = "Select a request first.";
            lblError.Visible = true;
            return;
        }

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
                RequestId = SelectedRequestId,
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
