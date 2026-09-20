using System;
using System.Linq;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;

/// <summary>Admin technician roster: stat cards, search/status filter and management table.</summary>
public partial class Admin_Teams : System.Web.UI.Page
{
    private readonly TeamBLL _teamBll = new TeamBLL();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack) BindGrid();
    }

    private void BindGrid()
    {
        var all = _teamBll.GetAllTechnicians();

        litTechCount.Text = all.Count.ToString();
        litTotalTech.Text = all.Count.ToString();
        litOnTaskCount.Text = all.Count(t => t.TechStatus == "On Task").ToString();
        litAvailableCount.Text = all.Count(t => t.TechStatus == "Available").ToString();

        var filtered = all.AsEnumerable();
        string search = txtSearch.Text.Trim();
        if (!string.IsNullOrEmpty(search))
        {
            filtered = filtered.Where(t =>
                t.FullName.IndexOf(search, StringComparison.OrdinalIgnoreCase) >= 0 ||
                (t.Specialization != null && t.Specialization.IndexOf(search, StringComparison.OrdinalIgnoreCase) >= 0));
        }
        if (ddlStatus.SelectedValue != "All")
        {
            filtered = filtered.Where(t => t.TechStatus == ddlStatus.SelectedValue);
        }

        rptTeam.DataSource = filtered.ToList();
        rptTeam.DataBind();
    }

    protected void btnFilter_Click(object sender, EventArgs e)
    {
        BindGrid();
    }

    protected string GetCss(object v) { return StatusColorMap.GetCssClass(v.ToString()); }
    protected string GetDot(object v) { return StatusColorMap.Get(v.ToString()).DotCss; }
}
