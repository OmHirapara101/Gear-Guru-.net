using System;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;

/// <summary>Technician's read-visibility view of every maintenance request in the org.</summary>
public partial class Technician_Requests : System.Web.UI.Page
{
    private readonly RequestBLL _requestBll = new RequestBLL();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack) BindGrid();
    }

    private void BindGrid()
    {
        var list = _requestBll.GetAll(txtSearch.Text.Trim(), ddlStatus.SelectedValue, "All", SessionHelper.CurrentUserId, null);
        rptRequests.DataSource = list;
        rptRequests.DataBind();
        lblEmpty.Visible = list.Count == 0;
    }

    protected void btnFilter_Click(object sender, EventArgs e) { BindGrid(); }

    protected string GetCss(object v) { return StatusColorMap.GetCssClass(v.ToString()); }
    protected string GetDot(object v) { return StatusColorMap.Get(v.ToString()).DotCss; }
}
