using System;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;

/// <summary>Admin Equipment listing: search/filter and row-level edit/delete actions.</summary>
public partial class Admin_Equipment : System.Web.UI.Page
{
    private readonly EquipmentBLL _equipmentBll = new EquipmentBLL();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack) BindGrid();
    }

    private void BindGrid()
    {
        var list = _equipmentBll.GetAll(txtSearch.Text.Trim(), ddlCategory.SelectedValue, ddlStatus.SelectedValue);
        litAssetCount.Text = list.Count.ToString();
        rptEquipment.DataSource = list;
        rptEquipment.DataBind();
        lblEmpty.Visible = list.Count == 0;
    }

    protected void btnFilter_Click(object sender, EventArgs e)
    {
        BindGrid();
    }

    protected void btnClear_Click(object sender, EventArgs e)
    {
        txtSearch.Text = "";
        ddlCategory.SelectedValue = "All";
        ddlStatus.SelectedValue = "All";
        BindGrid();
    }

    protected void rptEquipment_ItemCommand(object source, System.Web.UI.WebControls.RepeaterCommandEventArgs e)
    {
        int equipmentId = Convert.ToInt32(e.CommandArgument);
        if (e.CommandName == "Edit")
        {
            Response.Redirect("~/Admin/EquipmentForm.aspx?id=" + equipmentId);
        }
        else if (e.CommandName == "DeleteEq")
        {
            _equipmentBll.Delete(equipmentId);
            BindGrid();
        }
    }

    protected string GetCss(object status) { return StatusColorMap.GetCssClass(status.ToString()); }
    protected string GetDot(object status) { return StatusColorMap.Get(status.ToString()).DotCss; }
}
