using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.UI.WebControls;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;
using GearGuruWeb.Models;

/// <summary>
/// Admin view of all maintenance requests: status tabs, search/priority filters,
/// an inline "New Request" panel, and bulk technician assignment for selected rows.
/// </summary>
public partial class Admin_Requests : System.Web.UI.Page
{
    private readonly RequestBLL _requestBll = new RequestBLL();
    private readonly EquipmentBLL _equipmentBll = new EquipmentBLL();
    private readonly TeamBLL _teamBll = new TeamBLL();

    protected string CurrentStatus
    {
        get { return ViewState["CurrentStatus"] == null ? "All" : ViewState["CurrentStatus"].ToString(); }
        set { ViewState["CurrentStatus"] = value; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            BindEquipmentDropdown();
            BindStatusTabs();
            BindGrid();
        }
    }

    private void BindStatusTabs()
    {
        var counts = _requestBll.GetStatusCounts();
        int total = counts.Values.Sum();
        var tabs = new List<object>
        {
            new { Label = "All", Value = "All", Count = total },
            new { Label = "Pending", Value = "Pending", Count = counts.ContainsKey("Pending") ? counts["Pending"] : 0 },
            new { Label = "Assigned", Value = "Assigned", Count = counts.ContainsKey("Assigned") ? counts["Assigned"] : 0 },
            new { Label = "In Progress", Value = "In Progress", Count = counts.ContainsKey("In Progress") ? counts["In Progress"] : 0 },
            new { Label = "Completed", Value = "Completed", Count = counts.ContainsKey("Completed") ? counts["Completed"] : 0 },
            new { Label = "Rejected", Value = "Rejected", Count = counts.ContainsKey("Rejected") ? counts["Rejected"] : 0 }
        };
        rptStatusTabs.DataSource = tabs;
        rptStatusTabs.DataBind();
        litTotalCount.Text = total.ToString();
    }

    private void BindEquipmentDropdown()
    {
        ddlNewEquipment.Items.Clear();
        ddlNewEquipment.Items.Add(new ListItem("-- Select equipment --", ""));
        foreach (var eq in _equipmentBll.GetAll(null, "All", "All"))
            ddlNewEquipment.Items.Add(new ListItem(eq.Name + " (" + eq.EquipmentCode + ")", eq.EquipmentId.ToString()));
    }

    private void BindGrid()
    {
        var list = _requestBll.GetAll(txtSearch.Text.Trim(), CurrentStatus, ddlPriority.SelectedValue, null, null);
        rptRequests.DataSource = list;
        rptRequests.DataBind();
        lblEmpty.Visible = list.Count == 0;
    }

    protected void rptStatusTabs_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        if (e.CommandName == "SelectStatus")
        {
            CurrentStatus = e.CommandArgument.ToString();
            BindStatusTabs();
            BindGrid();
        }
    }

    protected void btnFilter_Click(object sender, EventArgs e)
    {
        BindGrid();
    }

    protected void btnClearFilters_Click(object sender, EventArgs e)
    {
        txtSearch.Text = "";
        ddlPriority.SelectedValue = "All";
        CurrentStatus = "All";
        BindStatusTabs();
        BindGrid();
    }

    protected void btnShowNew_Click(object sender, EventArgs e)
    {
        BindEquipmentDropdown();
        pnlNewRequest.Visible = true;
    }

    protected void btnCancelNew_Click(object sender, EventArgs e)
    {
        pnlNewRequest.Visible = false;
    }

    protected void btnSubmitNew_Click(object sender, EventArgs e)
    {
        BindEquipmentDropdown();
        ddlNewEquipment.SelectedValue = Request.Form[ddlNewEquipment.UniqueID];
        if (!Page.IsValid) { pnlNewRequest.Visible = true; return; }

        var req = new MaintenanceRequest
        {
            Title = txtNewTitle.Text.Trim(),
            EquipmentId = Convert.ToInt32(ddlNewEquipment.SelectedValue),
            Priority = ddlNewPriority.SelectedValue,
            Description = txtNewDescription.Text.Trim(),
            SubmittedByUserId = SessionHelper.CurrentUserId
        };
        int newId = _requestBll.Create(req);
        Response.Redirect("~/Admin/RequestDetails.aspx?id=" + newId);
    }

    protected void btnBulkAssign_Click(object sender, EventArgs e)
    {
        ddlBulkTechnician.Items.Clear();
        ddlBulkTechnician.Items.Add(new ListItem("-- Select technician --", ""));
        foreach (var t in _teamBll.GetAllTechnicians())
            ddlBulkTechnician.Items.Add(new ListItem(t.FullName, t.UserId.ToString()));
        pnlBulkAssign.Visible = true;
    }

    protected void btnCancelBulk_Click(object sender, EventArgs e)
    {
        pnlBulkAssign.Visible = false;
    }

    protected void btnConfirmBulkAssign_Click(object sender, EventArgs e)
    {
        if (string.IsNullOrEmpty(ddlBulkTechnician.SelectedValue))
        {
            lblBulkMessage.Text = "Please select a technician.";
            lblBulkMessage.Visible = true;
            pnlBulkAssign.Visible = true;
            return;
        }

        int technicianId = Convert.ToInt32(ddlBulkTechnician.SelectedValue);
        int assignedCount = 0;
        foreach (RepeaterItem item in rptRequests.Items)
        {
            var chk = (CheckBox)item.FindControl("chkSelect");
            var hdn = (HiddenField)item.FindControl("hdnRequestId");
            if (chk != null && chk.Checked && hdn != null)
            {
                _requestBll.AssignTechnician(Convert.ToInt32(hdn.Value), technicianId, SessionHelper.CurrentUserId, "Bulk assigned");
                assignedCount++;
            }
        }

        BindStatusTabs();
        BindGrid();

        if (assignedCount > 0)
        {
            lblBulkMessage.Text = assignedCount + " request(s) assigned successfully.";
            lblBulkMessage.CssClass = "validation-summary";
            lblBulkMessage.Style["background"] = "var(--green-50)";
            lblBulkMessage.Style["border-color"] = "var(--green-100)";
            lblBulkMessage.Style["color"] = "var(--green-700)";
            lblBulkMessage.Visible = true;
            pnlBulkAssign.Visible = true;
        }
        else
        {
            pnlBulkAssign.Visible = false;
        }
    }

    protected string GetCss(object v) { return StatusColorMap.GetCssClass(v.ToString()); }
    protected string GetDot(object v) { return StatusColorMap.Get(v.ToString()).DotCss; }
}
