using System;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;

/// <summary>Technician's personal task queue, filterable by status.</summary>
public partial class Technician_MyTasks : System.Web.UI.Page
{
    private readonly RequestBLL _requestBll = new RequestBLL();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack) BindGrid();
    }

    private void BindGrid()
    {
        var list = _requestBll.GetAll(null, ddlStatus.SelectedValue, "All", SessionHelper.CurrentUserId, null);
        rptTasks.DataSource = list;
        rptTasks.DataBind();
        lblEmpty.Visible = list.Count == 0;
    }

    protected void btnFilter_Click(object sender, EventArgs e) { BindGrid(); }

    protected string GetCss(object v) { return StatusColorMap.GetCssClass(v.ToString()); }
    protected string GetDot(object v) { return StatusColorMap.Get(v.ToString()).DotCss; }
}
