using System;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;

/// <summary>Full detail view of a single maintenance request: info, timeline, comments, attachments.</summary>
public partial class Admin_RequestDetails : System.Web.UI.Page
{
    private readonly RequestBLL _requestBll = new RequestBLL();

    private int RequestId
    {
        get { return Convert.ToInt32(Request.QueryString["id"]); }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        lnkAssign.HRef = "AssignTechnician.aspx?id=" + RequestId;
        lnkUpdateStatus.HRef = "UpdateStatus.aspx?id=" + RequestId;
        lnkUpload.HRef = "UploadAttachments.aspx?id=" + RequestId;

        if (!IsPostBack) BindRequest();
    }

    private void BindRequest()
    {
        var req = _requestBll.GetById(RequestId);
        if (req == null)
        {
            Response.Redirect("~/Admin/Requests.aspx");
            return;
        }

        litCode.Text = req.RequestCode;
        litTitle.Text = req.Title;
        litDescription.Text = req.Description;
        litEquipment.Text = req.EquipmentName;
        litLocation.Text = req.Location;
        litSubmittedBy.Text = req.SubmittedByName;
        litAssignedTo.Text = req.AssignedToName ?? "Unassigned";

        litPriority.Text = req.Priority;
        litStatus.Text = req.Status;
        var pColor = StatusColorMap.Get(req.Priority);
        spanPriority.Attributes["class"] = "badge " + pColor.BackgroundCss + " " + pColor.TextCss;
        dotPriority.Attributes["class"] = "dot " + pColor.DotCss;
        var sColor = StatusColorMap.Get(req.Status);
        spanStatus.Attributes["class"] = "badge " + sColor.BackgroundCss + " " + sColor.TextCss;
        dotStatus.Attributes["class"] = "dot " + sColor.DotCss;

        rptTimeline.DataSource = _requestBll.GetTimeline(RequestId);
        rptTimeline.DataBind();

        rptComments.DataSource = _requestBll.GetComments(RequestId);
        rptComments.DataBind();

        var attachments = _requestBll.GetAttachments(RequestId);
        rptAttachments.DataSource = attachments;
        rptAttachments.DataBind();
        lblNoAttachments.Visible = attachments.Count == 0;
    }

    protected void btnAddComment_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;
        _requestBll.AddComment(RequestId, SessionHelper.CurrentUserId, txtComment.Text.Trim());
        txtComment.Text = "";
        BindRequest();
    }
}
