using System;
using System.Linq;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;

/// <summary>End-user landing page: personal request KPI cards and recent submissions.</summary>
public partial class User_Dashboard : System.Web.UI.Page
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

        var stats = _dashboardBll.GetUserStats(SessionHelper.CurrentUserId);
        litTotal.Text = stats.TotalRequests.ToString();
        litPending.Text = stats.Pending.ToString();
        litInProgress.Text = stats.InProgress.ToString();
        litCompleted.Text = stats.Completed.ToString();

        var recent = _requestBll.GetAll(null, "All", "All", null, SessionHelper.CurrentUserId).Take(8).ToList();
        rptRecent.DataSource = recent;
        rptRecent.DataBind();
        lblEmpty.Visible = recent.Count == 0;
    }

    protected string GetCss(object v) { return StatusColorMap.GetCssClass(v.ToString()); }
    protected string GetDot(object v) { return StatusColorMap.Get(v.ToString()).DotCss; }
}
