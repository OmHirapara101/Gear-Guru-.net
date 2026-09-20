using System;
using System.Linq;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;

/// <summary>Technician landing page: personal KPI cards and the active task queue.</summary>
public partial class Technician_Dashboard : System.Web.UI.Page
{
    private readonly DashboardBLL _dashboardBll = new DashboardBLL();
    private readonly RequestBLL _requestBll = new RequestBLL();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack) BindDashboard();
    }

    private void BindDashboard()
    {
        litFirstName.Text = new UserBLL().GetById(SessionHelper.CurrentUserId).FirstName;

        var stats = _dashboardBll.GetTechStats(SessionHelper.CurrentUserId);
        litTotalAssigned.Text = stats.TotalAssigned.ToString();
        litActiveTasks.Text = stats.ActiveTasks.ToString();
        litCompleted.Text = stats.Completed.ToString();

        var active = _requestBll.GetAll(null, "All", "All", SessionHelper.CurrentUserId, null)
                                 .Where(r => r.Status == "Assigned" || r.Status == "In Progress").ToList();
        rptActiveTasks.DataSource = active;
        rptActiveTasks.DataBind();
        lblEmpty.Visible = active.Count == 0;
    }

    protected string GetCss(object v) { return StatusColorMap.GetCssClass(v.ToString()); }
    protected string GetDot(object v) { return StatusColorMap.Get(v.ToString()).DotCss; }
}
