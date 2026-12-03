using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.UI.WebControls;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;
using GearGuruWeb.Models;

/// <summary>Technician's personal interactive calendar view of scheduled maintenance events (filtered to their own).</summary>
public partial class Technician_Calendar : System.Web.UI.Page
{
    private readonly CalendarBLL _calendarBll = new CalendarBLL();

    private int Year { get { return ViewState["Year"] == null ? DateTime.Today.Year : (int)ViewState["Year"]; } set { ViewState["Year"] = value; } }
    private int Month { get { return ViewState["Month"] == null ? DateTime.Today.Month : (int)ViewState["Month"]; } set { ViewState["Month"] = value; } }
    private int SelectedDay { get { return ViewState["SelectedDay"] == null ? DateTime.Today.Day : (int)ViewState["SelectedDay"]; } set { ViewState["SelectedDay"] = value; } }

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
        lblNoThisWeek.Visible = weekEvents.Count == 0;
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
        var d = new DateTime(Year, Month, 1).AddMonths(-1); Year = d.Year; Month = d.Month; SelectedDay = 1; BindCalendar();
    }

    protected void btnNext_Click(object sender, EventArgs e)
    {
        var d = new DateTime(Year, Month, 1).AddMonths(1); Year = d.Year; Month = d.Month; SelectedDay = 1; BindCalendar();
    }

    protected string GetCss(object v) { return StatusColorMap.GetCssClass(v == null ? "" : v.ToString()); }
    protected string GetDot(object v) { return StatusColorMap.Get(v == null ? "" : v.ToString()).DotCss; }
}
