using System;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;

/// <summary>Moves a maintenance request to a new lifecycle status and records the reason.</summary>
public partial class Admin_UpdateStatus : System.Web.UI.Page
{
    private readonly RequestBLL _requestBll = new RequestBLL();

    private int RequestId { get { return Convert.ToInt32(Request.QueryString["id"]); } }

    protected void Page_Load(object sender, EventArgs e)
    {
        lnkCancel.HRef = "RequestDetails.aspx?id=" + RequestId;

        if (!IsPostBack)
        {
            var req = _requestBll.GetById(RequestId);
            if (req == null) { Response.Redirect("~/Admin/Requests.aspx"); return; }

            litCode.Text = req.RequestCode;
            litTitle.Text = req.Title;
            litCurrentStatus.Text = req.Status;
            var c = StatusColorMap.Get(req.Status);
            spanCurrentStatus.Attributes["class"] = "badge " + c.BackgroundCss + " " + c.TextCss;
            dotCurrentStatus.Attributes["class"] = "dot " + c.DotCss;
            ddlNewStatus.SelectedValue = req.Status;
        }
    }

    protected void btnUpdate_Click(object sender, EventArgs e)
    {
        try
        {
            _requestBll.UpdateStatus(RequestId, ddlNewStatus.SelectedValue, SessionHelper.CurrentUserId, txtNote.Text.Trim());
            Response.Redirect("~/Admin/RequestDetails.aspx?id=" + RequestId);
        }
        catch (Exception ex)
        {
            lblError.Text = ex.Message;
            lblError.Visible = true;
        }
    }
}
