using System;
using GearGuruWeb.BLL;
using GearGuruWeb.Models;

/// <summary>Add/Edit form for Equipment records. Loads for edit when ?id= is present.</summary>
public partial class Admin_EquipmentForm : System.Web.UI.Page
{
    private readonly EquipmentBLL _equipmentBll = new EquipmentBLL();
    private readonly TeamBLL _teamBll = new TeamBLL();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            BindTechnicianList();

            int equipmentId;
            if (int.TryParse(Request.QueryString["id"], out equipmentId) && equipmentId > 0)
            {
                LoadForEdit(equipmentId);
            }
        }
    }

    private void BindTechnicianList()
    {
        foreach (var tech in _teamBll.GetAllTechnicians())
        {
            ddlAssignedTo.Items.Add(new System.Web.UI.WebControls.ListItem(tech.FullName, tech.UserId.ToString()));
        }
    }

    private void LoadForEdit(int equipmentId)
    {
        var eq = _equipmentBll.GetById(equipmentId);
        if (eq == null) return;

        litFormTitle.Text = "Edit Equipment";
        hdnEquipmentId.Value = eq.EquipmentId.ToString();
        txtName.Text = eq.Name;
        ddlCategory.SelectedValue = eq.Category;
        txtLocation.Text = eq.Location;
        ddlStatus.SelectedValue = eq.Status;
        txtSerialNumber.Text = eq.SerialNumber;
        txtManufacturer.Text = eq.Manufacturer;
        txtModel.Text = eq.Model;
        if (eq.AssignedToUserId.HasValue) ddlAssignedTo.SelectedValue = eq.AssignedToUserId.Value.ToString();
        if (eq.PurchaseDate.HasValue) txtPurchaseDate.Text = eq.PurchaseDate.Value.ToString("yyyy-MM-dd");
        if (eq.WarrantyExpiry.HasValue) txtWarrantyExpiry.Text = eq.WarrantyExpiry.Value.ToString("yyyy-MM-dd");
        txtNotes.Text = eq.Notes;
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;

        try
        {
            var eq = new Equipment
            {
                EquipmentId = Convert.ToInt32(hdnEquipmentId.Value),
                Name = txtName.Text.Trim(),
                Category = ddlCategory.SelectedValue,
                Location = txtLocation.Text.Trim(),
                Status = ddlStatus.SelectedValue,
                SerialNumber = txtSerialNumber.Text.Trim(),
                Manufacturer = txtManufacturer.Text.Trim(),
                Model = txtModel.Text.Trim(),
                AssignedToUserId = string.IsNullOrEmpty(ddlAssignedTo.SelectedValue) ? (int?)null : Convert.ToInt32(ddlAssignedTo.SelectedValue),
                Notes = txtNotes.Text.Trim()
            };

            DateTime parsedDate;
            if (DateTime.TryParse(txtPurchaseDate.Text, out parsedDate)) eq.PurchaseDate = parsedDate;
            if (DateTime.TryParse(txtWarrantyExpiry.Text, out parsedDate)) eq.WarrantyExpiry = parsedDate;

            if (eq.EquipmentId > 0)
                _equipmentBll.Update(eq);
            else
                _equipmentBll.Create(eq);

            Response.Redirect("~/Admin/Equipment.aspx");
        }
        catch (Exception ex)
        {
            lblError.Text = ex.Message;
            lblError.Visible = true;
        }
    }
}
