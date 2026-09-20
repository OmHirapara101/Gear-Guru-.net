using System;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;

/// <summary>Read-only detail/tracking view for the end-user who submitted the request.</summary>
public partial class User_RequestDetails : System.Web.UI.Page
{
    private readonly RequestBLL _requestBll = new RequestBLL();

    private int RequestId { get { return Convert.ToInt32(Request.QueryString["id"]); } }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack) BindRequest();
    }

    private void BindRequest()
    {
        var req = _requestBll.GetById(RequestId);
        // Guard: users may only view their own requests.
        if (req == null || req.SubmittedByUserId != SessionHelper.CurrentUserId)
        {
            Response.Redirect("~/User/MyRequests.aspx");
            return;
        }

        litCode.Text = req.RequestCode;
        litTitle.Text = req.Title;
        litDescription.Text = req.Description;
        litEquipment.Text = req.EquipmentName;
        litLocation.Text = req.Location;
        litAssignedTo.Text = req.AssignedToName ?? "Not yet assigned";
        litCreatedAt.Text = req.CreatedAt.ToString("dd MMM yyyy");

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

        var attachments = _requestBll.GetAttachments(RequestId);
        rptAttachments.DataSource = attachments;
        rptAttachments.DataBind();
        lblNoAttachments.Visible = attachments.Count == 0;
    }
}
