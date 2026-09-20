using System;
using GearGuruWeb.BLL;
using GearGuruWeb.Models;

/// <summary>Add/Edit form for Technician accounts (registers via UserBLL, Role fixed to "Technician").</summary>
public partial class Admin_TechnicianForm : System.Web.UI.Page
{
    private readonly UserBLL _userBll = new UserBLL();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            int userId;
            if (int.TryParse(Request.QueryString["id"], out userId) && userId > 0)
            {
                LoadForEdit(userId);
            }
        }
    }

    private void LoadForEdit(int userId)
    {
        var user = _userBll.GetById(userId);
        if (user == null || !user.IsTechnician) return;

        litFormTitle.Text = "Edit Technician";
        hdnUserId.Value = user.UserId.ToString();
        txtFullName.Text = user.FullName;
        txtEmail.Text = user.Email;
        txtPhone.Text = user.Phone;
        txtEmployeeCode.Text = user.EmployeeCode;
        if (!string.IsNullOrEmpty(user.Specialization)) ddlSpecialization.SelectedValue = user.Specialization;
        if (!string.IsNullOrEmpty(user.TechStatus)) ddlAvailability.SelectedValue = user.TechStatus;
    }

    protected void btnSave_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;

        try
        {
            int userId = Convert.ToInt32(hdnUserId.Value);

            if (userId > 0)
            {
                var user = new UserAccount
                {
                    UserId = userId,
                    FullName = txtFullName.Text.Trim(),
                    Email = txtEmail.Text.Trim(),
                    Phone = txtPhone.Text.Trim(),
                    Specialization = ddlSpecialization.SelectedValue
                };
                _userBll.UpdateProfile(user);
                _userBll.UpdateTechnicianStatus(userId, ddlAvailability.SelectedValue);
                Response.Redirect("~/Admin/Teams.aspx");
            }
            else
            {
                string tempPassword = "Tech@" + Guid.NewGuid().ToString("N").Substring(0, 6);
                var newUser = new UserAccount
                {
                    FullName = txtFullName.Text.Trim(),
                    Email = txtEmail.Text.Trim(),
                    Role = "Technician",
                    Phone = txtPhone.Text.Trim(),
                    EmployeeCode = txtEmployeeCode.Text.Trim(),
                    Specialization = ddlSpecialization.SelectedValue,
                    TechStatus = ddlAvailability.SelectedValue
                };
                _userBll.Register(newUser, tempPassword);

                lblInfo.Text = "Technician account created. Temporary password: " + tempPassword + " - share this with them securely; they should change it after first login.";
                lblInfo.Visible = true;

                txtFullName.Text = ""; txtEmail.Text = ""; txtPhone.Text = ""; txtEmployeeCode.Text = "";
            }
        }
        catch (Exception ex)
        {
            lblError.Text = ex.Message;
            lblError.Visible = true;
        }
    }
}
