using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.UI.WebControls;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;
using GearGuruWeb.Models;

/// <summary>
/// Admin maintenance calendar: an interactive month grid (day selection via server
/// postback, no client script), a selected-day task panel, a "this week" list, and
/// an inline "Schedule Task" form.
/// </summary>
public partial class Admin_Calendar : System.Web.UI.Page
{
    private readonly CalendarBLL _calendarBll = new CalendarBLL();
    private readonly TeamBLL _teamBll = new TeamBLL();

    private int Year
    {
        get { return ViewState["Year"] == null ? DateTime.Today.Year : (int)ViewState["Year"]; }
        set { ViewState["Year"] = value; }
    }
    private int Month
    {
        get { return ViewState["Month"] == null ? DateTime.Today.Month : (int)ViewState["Month"]; }
        set { ViewState["Month"] = value; }
    }
    private int SelectedDay
    {
        get { return ViewState["SelectedDay"] == null ? DateTime.Today.Day : (int)ViewState["SelectedDay"]; }
        set { ViewState["SelectedDay"] = value; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            BindTechnicianDropdown();
            BindCalendar();
        }
    }

    private void BindTechnicianDropdown()
    {
        ddlSchedTechnician.Items.Clear();
        ddlSchedTechnician.Items.Add(new ListItem("-- Unassigned --", ""));
        foreach (var t in _teamBll.GetAllTechnicians())
            ddlSchedTechnician.Items.Add(new ListItem(t.FullName, t.UserId.ToString()));
    }

    private void BindCalendar()
    {
        litMonthLabel.Text = new DateTime(Year, Month, 1).ToString("MMMM yyyy");
        var events = _calendarBll.GetByMonth(Year, Month);

        BindGrid(events);
        BindSelectedDay(events);
        BindThisWeek(events);
    }

    private void BindGrid(List<CalendarEvent> events)
    {
        var firstOfMonth = new DateTime(Year, Month, 1);
        int daysInMonth = DateTime.DaysInMonth(Year, Month);
        int leadingBlanks = (int)firstOfMonth.DayOfWeek;

        var cells = new List<object>();
        for (int i = 0; i < leadingBlanks; i++)
            cells.Add(new { IsBlank = true, DayNumber = 0, IsToday = false, IsSelected = false, HasRequest = false, BubbleHtml = "", DotsHtml = "" });

        for (int d = 1; d <= daysInMonth; d++)
        {
            var date = new DateTime(Year, Month, d);
            var dayEvents = events.Where(ev => ev.EventDate.Date == date.Date).ToList();
            bool hasRequest = dayEvents.Count > 0;
            string bubbleHtml = hasRequest ? string.Format("<span class=\"cal-bubble\" title=\"{0} task(s)\">{0}</span>", dayEvents.Count) : "";
            string dots = string.Join("", dayEvents.Select(ev => StatusColorMap.Get(ev.Priority).HexDot)
                                                    .Distinct().Take(3)
                                                    .Select(hex => "<span style=\"background:" + hex + "\"></span>"));
            cells.Add(new
            {
                IsBlank = false,
                DayNumber = d,
                IsToday = date.Date == DateTime.Today,
                IsSelected = d == SelectedDay,
                HasRequest = hasRequest,
                BubbleHtml = bubbleHtml,
                DotsHtml = dots
            });
        }

        rptDays.DataSource = cells;
        rptDays.DataBind();
    }

    private void BindSelectedDay(List<CalendarEvent> events)
    {
        var selectedDate = new DateTime(Year, Month, Math.Min(SelectedDay, DateTime.DaysInMonth(Year, Month)));
        litSelectedDateLabel.Text = selectedDate.ToString("MMMM d");

        var dayEvents = events.Where(ev => ev.EventDate.Date == selectedDate.Date).ToList();
        litSelectedCount.Text = dayEvents.Count.ToString();
        rptSelectedDayTasks.DataSource = dayEvents;
        rptSelectedDayTasks.DataBind();
        lblNoTasksThisDay.Visible = dayEvents.Count == 0;
    }

    private void BindThisWeek(List<CalendarEvent> events)
    {
        var today = DateTime.Today;
        var startOfWeek = today.AddDays(-(int)today.DayOfWeek);
        var endOfWeek = startOfWeek.AddDays(6);

        var weekEvents = events.Where(ev => ev.EventDate.Date >= startOfWeek.Date && ev.EventDate.Date <= endOfWeek.Date)
                                .OrderBy(ev => ev.EventDate).ToList();
        rptThisWeek.DataSource = weekEvents;
        rptThisWeek.DataBind();
    }

    protected void rptDays_ItemCommand(object source, RepeaterCommandEventArgs e)
    {
        if (e.CommandName == "SelectDay")
        {
            SelectedDay = Convert.ToInt32(e.CommandArgument);
            BindCalendar();
        }
    }

    protected void btnPrev_Click(object sender, EventArgs e)
    {
        var d = new DateTime(Year, Month, 1).AddMonths(-1);
        Year = d.Year; Month = d.Month; SelectedDay = 1;
        BindCalendar();
    }

    protected void btnNext_Click(object sender, EventArgs e)
    {
        var d = new DateTime(Year, Month, 1).AddMonths(1);
        Year = d.Year; Month = d.Month; SelectedDay = 1;
        BindCalendar();
    }

    protected void btnShowSchedule_Click(object sender, EventArgs e)
    {
        BindTechnicianDropdown();
        pnlSchedule.Visible = true;
    }

    protected void btnCancelSchedule_Click(object sender, EventArgs e)
    {
        pnlSchedule.Visible = false;
    }

    protected void btnSaveSchedule_Click(object sender, EventArgs e)
    {
        BindTechnicianDropdown();
        ddlSchedTechnician.SelectedValue = Request.Form[ddlSchedTechnician.UniqueID];
        if (!Page.IsValid) { pnlSchedule.Visible = true; return; }

        DateTime scheduledDate;
        if (!DateTime.TryParse(txtSchedDate.Text, out scheduledDate))
        {
            pnlSchedule.Visible = true;
            return;
        }

        var ev = new CalendarEvent
        {
            EventCode = "PM-" + Guid.NewGuid().ToString("N").Substring(0, 4).ToUpper(),
            Title = txtSchedTitle.Text.Trim(),
            EventDate = scheduledDate,
            AssignedToUserId = string.IsNullOrEmpty(ddlSchedTechnician.SelectedValue) ? (int?)null : Convert.ToInt32(ddlSchedTechnician.SelectedValue),
            Priority = ddlSchedPriority.SelectedValue,
            EventType = ddlSchedType.SelectedValue
        };
        _calendarBll.ScheduleEvent(ev);

        Year = scheduledDate.Year; Month = scheduledDate.Month; SelectedDay = scheduledDate.Day;
        pnlSchedule.Visible = false;
        txtSchedTitle.Text = ""; txtSchedDate.Text = "";
        BindCalendar();
    }

    protected string GetCss(object v) { return StatusColorMap.GetCssClass(v.ToString()); }
}
