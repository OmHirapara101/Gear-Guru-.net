using System;
using System.Web.UI.WebControls;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;

/// <summary>Assigns a technician to a maintenance request and logs the assignment on the timeline.</summary>
public partial class Admin_AssignTechnician : System.Web.UI.Page
{
    private readonly RequestBLL _requestBll = new RequestBLL();
    private readonly TeamBLL _teamBll = new TeamBLL();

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

            var techs = _teamBll.GetAllTechnicians();
            ddlTechnician.Items.Add(new ListItem("-- Select a technician --", ""));
            foreach (var t in techs) ddlTechnician.Items.Add(new ListItem(t.FullName + " (" + t.Specialization + ")", t.UserId.ToString()));

            rptTechCards.DataSource = techs;
            rptTechCards.DataBind();
        }
    }

    protected void btnAssign_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;
        try
        {
            _requestBll.AssignTechnician(RequestId, Convert.ToInt32(ddlTechnician.SelectedValue), SessionHelper.CurrentUserId, txtNote.Text.Trim());
            Response.Redirect("~/Admin/RequestDetails.aspx?id=" + RequestId);
        }
        catch (Exception ex)
        {
            lblError.Text = ex.Message;
            lblError.Visible = true;
        }
    }

    protected string GetCss(object v) { return StatusColorMap.GetCssClass(v.ToString()); }
}
