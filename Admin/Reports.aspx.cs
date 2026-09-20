using System;
using System.Linq;
using System.Text;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;

/// <summary>
/// Reports screen: renders a filtered snapshot server-side; supports CSV export
/// (server-generated download) and PDF export via html2canvas + jsPDF screenshotting
/// the rendered #reportCaptureArea (the one deliberate, isolated use of client JS).
/// </summary>
public partial class Admin_Reports : System.Web.UI.Page
{
    private readonly RequestBLL _requestBll = new RequestBLL();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack) RunReport();
    }

    protected void btnRunReport_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;
        RunReport();
    }

    private System.Collections.Generic.List<GearGuruWeb.Models.MaintenanceRequest> GetFiltered()
    {
        var all = _requestBll.GetAll(null, "All", "All", null, null);

        DateTime fromDate, toDate;
        bool hasFrom = DateTime.TryParse(txtFromDate.Text, out fromDate);
        bool hasTo = DateTime.TryParse(txtToDate.Text, out toDate);

        return all.Where(r =>
            (!hasFrom || r.CreatedAt.Date >= fromDate.Date) &&
            (!hasTo || r.CreatedAt.Date <= toDate.Date)).ToList();
    }

    private void RunReport()
    {
        var filtered = GetFiltered();

        DateTime fromDate, toDate;
        bool hasFrom = DateTime.TryParse(txtFromDate.Text, out fromDate);
        bool hasTo = DateTime.TryParse(txtToDate.Text, out toDate);
        litRange.Text = (hasFrom ? fromDate.ToString("yyyy-MM-dd") : "All time") + " to " + (hasTo ? toDate.ToString("yyyy-MM-dd") : "Present");

        litPendingCount.Text = filtered.Count(r => r.Status == "Pending").ToString();
        litAssignedCount.Text = filtered.Count(r => r.Status == "Assigned").ToString();
        litInProgressCount.Text = filtered.Count(r => r.Status == "In Progress").ToString();
        litCompletedCount.Text = filtered.Count(r => r.Status == "Completed").ToString();
        litRejectedCount.Text = filtered.Count(r => r.Status == "Rejected").ToString();

        rptReportRows.DataSource = filtered;
        rptReportRows.DataBind();
    }

    protected void btnExportCsv_Click(object sender, EventArgs e)
    {
        var filtered = GetFiltered();

        var sb = new StringBuilder();
        sb.AppendLine("ID,Title,Equipment,Priority,Status,Assigned To,Created,Resolved");
        foreach (var r in filtered)
        {
            sb.AppendLine(string.Join(",", new[]
            {
                Csv(r.RequestCode), Csv(r.Title), Csv(r.EquipmentName), Csv(r.Priority), Csv(r.Status),
                Csv(r.AssignedToName ?? "Unassigned"), r.CreatedAt.ToString("yyyy-MM-dd"),
                r.ResolvedAt.HasValue ? r.ResolvedAt.Value.ToString("yyyy-MM-dd") : ""
            }));
        }

        Response.Clear();
        Response.ContentType = "text/csv";
        Response.AddHeader("Content-Disposition", "attachment; filename=GearGuru-Report-" + DateTime.Now.ToString("yyyy-MM-dd") + ".csv");
        Response.Write(sb.ToString());
        Response.End();
    }

    private string Csv(string value)
    {
        if (string.IsNullOrEmpty(value)) return "";
        if (value.Contains(",") || value.Contains("\"") || value.Contains("\n"))
            return "\"" + value.Replace("\"", "\"\"") + "\"";
        return value;
    }

    protected string GetCss(object v) { return StatusColorMap.GetCssClass(v.ToString()); }
}
