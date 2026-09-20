using System;
using System.Linq;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;

/// <summary>Admin landing page: aggregate KPI cards, recent requests and an equipment status snapshot.</summary>
public partial class Admin_Dashboard : System.Web.UI.Page
{
    private readonly DashboardBLL _dashboardBll = new DashboardBLL();
    private readonly RequestBLL _requestBll = new RequestBLL();
    private readonly EquipmentBLL _equipmentBll = new EquipmentBLL();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack) BindDashboard();
    }

    private void BindDashboard()
    {
        var stats = _dashboardBll.GetAdminStats();
        string monthLabel = DateTime.Now.ToString("MMM yyyy");
        litMonthLabel1.Text = monthLabel;
        litMonthLabel2.Text = monthLabel;
        litMonthLabel3.Text = monthLabel;
        litMonthLabel4.Text = monthLabel;

        litTotalEquipment.Text = stats.TotalEquipment.ToString();
        litUnderMaintenanceSub.Text = stats.EquipmentUnderMaintenance + " under maintenance";

        litOpenRequests.Text = stats.OpenRequests.ToString();
        litCriticalOpenSub.Text = stats.CriticalOpen + " critical priority";

        litActiveTech.Text = stats.ActiveTechnicians.ToString();
        litOnTaskSub.Text = stats.TechniciansOnTask + " currently on task";

        litCompleted.Text = stats.CompletedThisMonth.ToString();

        var recent = _requestBll.GetAll(null, "All", "All", null, null).Take(6).ToList();
        rptRecentRequests.DataSource = recent;
        rptRecentRequests.DataBind();

        var equipment = _equipmentBll.GetAll(null, "All", "All");
        rptEquipmentStatus.DataSource = equipment.Take(4).ToList();
        rptEquipmentStatus.DataBind();

        litEqActive.Text = equipment.Count(x => x.Status == "Active").ToString();
        litEqMaintenance.Text = equipment.Count(x => x.Status == "Under Maintenance").ToString();
        litEqInactive.Text = equipment.Count(x => x.Status == "Inactive").ToString();
    }

    protected string GetCss(object statusOrPriority) { return StatusColorMap.Get(statusOrPriority.ToString()).BackgroundCss + " " + StatusColorMap.Get(statusOrPriority.ToString()).TextCss; }
    protected string GetDot(object statusOrPriority) { return StatusColorMap.Get(statusOrPriority.ToString()).DotCss; }
}
