using System;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;

/// <summary>Technician updates the status of a task assigned to them, with a mandatory work note.</summary>
public partial class Technician_UpdateStatus : System.Web.UI.Page
{
    private readonly RequestBLL _requestBll = new RequestBLL();

    private int RequestId { get { return Convert.ToInt32(Request.QueryString["id"]); } }

    protected void Page_Load(object sender, EventArgs e)
    {
        lnkCancel.HRef = "RequestDetails.aspx?id=" + RequestId;
        if (!IsPostBack)
        {
            var req = _requestBll.GetById(RequestId);
            if (req == null) { Response.Redirect("~/Technician/MyTasks.aspx"); return; }
            litCode.Text = req.RequestCode;
            litTitle.Text = req.Title;
            litCurrentStatus.Text = req.Status;
            var c = StatusColorMap.Get(req.Status);
            spanCurrentStatus.Attributes["class"] = "badge " + c.BackgroundCss + " " + c.TextCss;
            dotCurrentStatus.Attributes["class"] = "dot " + c.DotCss;
        }
    }

    protected void btnUpdate_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;
        try
        {
            _requestBll.UpdateStatus(RequestId, ddlNewStatus.SelectedValue, SessionHelper.CurrentUserId, txtNote.Text.Trim());
            Response.Redirect("~/Technician/RequestDetails.aspx?id=" + RequestId);
        }
        catch (Exception ex)
        {
            lblError.Text = ex.Message;
            lblError.Visible = true;
        }
    }
}
