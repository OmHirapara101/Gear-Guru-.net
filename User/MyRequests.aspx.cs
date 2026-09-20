using System;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;
using GearGuruWeb.Models;

/// <summary>
/// End-user's own requests: list with status filter, plus an inline "New Request"
/// panel (toggled server-side via Panel.Visible - no client script) for submitting
/// new maintenance requests against a piece of equipment.
/// </summary>
public partial class User_MyRequests : System.Web.UI.Page
{
    private readonly RequestBLL _requestBll = new RequestBLL();
    private readonly EquipmentBLL _equipmentBll = new EquipmentBLL();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            BindEquipmentList();
            BindGrid();

            if (Request.QueryString["new"] == "1")
            {
                pnlNewRequest.Visible = true;
            }
        }
    }

    private void BindEquipmentList()
    {
        ddlEquipment.Items.Clear();
        ddlEquipment.Items.Add(new System.Web.UI.WebControls.ListItem("-- Select equipment --", ""));
        foreach (var eq in _equipmentBll.GetAll(null, "All", "All"))
        {
            ddlEquipment.Items.Add(new System.Web.UI.WebControls.ListItem(eq.Name + " (" + eq.EquipmentCode + ")", eq.EquipmentId.ToString()));
        }
    }

    private void BindGrid()
    {
        var list = _requestBll.GetAll(null, ddlFilterStatus.SelectedValue, "All", null, SessionHelper.CurrentUserId);
        rptRequests.DataSource = list;
        rptRequests.DataBind();
        lblEmpty.Visible = list.Count == 0;
    }

    protected void btnShowNew_Click(object sender, EventArgs e)
    {
        BindEquipmentList();
        pnlNewRequest.Visible = true;
    }

    protected void btnCancelNew_Click(object sender, EventArgs e)
    {
        pnlNewRequest.Visible = false;
        BindGrid();
    }

    protected void btnFilter_Click(object sender, EventArgs e)
    {
        BindGrid();
    }

    protected void btnSubmit_Click(object sender, EventArgs e)
    {
        BindEquipmentList(); // repopulate in case of postback validation failure
        ddlEquipment.SelectedValue = Request.Form[ddlEquipment.UniqueID];

        if (!Page.IsValid) { pnlNewRequest.Visible = true; return; }

        try
        {
            var req = new MaintenanceRequest
            {
                Title = txtTitle.Text.Trim(),
                EquipmentId = Convert.ToInt32(ddlEquipment.SelectedValue),
                Location = txtLocation.Text.Trim(),
                Priority = ddlPriority.SelectedValue,
                Description = txtDescription.Text.Trim(),
                SubmittedByUserId = SessionHelper.CurrentUserId
            };
            int newId = _requestBll.Create(req);
            Response.Redirect("~/User/RequestDetails.aspx?id=" + newId);
        }
        catch (Exception ex)
        {
            lblError.Text = ex.Message;
            lblError.Visible = true;
            pnlNewRequest.Visible = true;
        }
    }

    protected string GetCss(object v) { return StatusColorMap.GetCssClass(v.ToString()); }
    protected string GetDot(object v) { return StatusColorMap.Get(v.ToString()).DotCss; }
}
