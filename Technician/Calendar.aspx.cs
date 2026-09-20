using System;
using System.Linq;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;

/// <summary>Technician's personal view of scheduled maintenance events (filtered to their own).</summary>
public partial class Technician_Calendar : System.Web.UI.Page
{
    private readonly CalendarBLL _calendarBll = new CalendarBLL();

    private int Year { get { return ViewState["Year"] == null ? DateTime.Today.Year : (int)ViewState["Year"]; } set { ViewState["Year"] = value; } }
    private int Month { get { return ViewState["Month"] == null ? DateTime.Today.Month : (int)ViewState["Month"]; } set { ViewState["Month"] = value; } }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack) BindCalendar();
    }

    private void BindCalendar()
    {
        litMonthLabel.Text = new DateTime(Year, Month, 1).ToString("MMMM yyyy");
        var events = _calendarBll.GetByMonth(Year, Month)
                                  .Where(ev => ev.AssignedToUserId == SessionHelper.CurrentUserId).ToList();
        rptEvents.DataSource = events;
        rptEvents.DataBind();
        lblEmpty.Visible = events.Count == 0;
    }

    protected void btnPrev_Click(object sender, EventArgs e)
    {
        var d = new DateTime(Year, Month, 1).AddMonths(-1); Year = d.Year; Month = d.Month; BindCalendar();
    }
    protected void btnNext_Click(object sender, EventArgs e)
    {
        var d = new DateTime(Year, Month, 1).AddMonths(1); Year = d.Year; Month = d.Month; BindCalendar();
    }

    protected string GetCss(object v) { return StatusColorMap.GetCssClass(v.ToString()); }
    protected string GetDot(object v) { return StatusColorMap.Get(v.ToString()).DotCss; }
}
