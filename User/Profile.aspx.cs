using System;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;
using GearGuruWeb.Models;

/// <summary>End-user's own profile screen: edit personal details and change password.</summary>
public partial class User_Profile : System.Web.UI.Page
{
    private readonly UserBLL _userBll = new UserBLL();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack) LoadProfile();
    }

    private void LoadProfile()
    {
        var user = _userBll.GetById(SessionHelper.CurrentUserId);
        if (user == null) return;
        txtFullName.Text = user.FullName;
        txtEmail.Text = user.Email;
        txtPhone.Text = user.Phone;
        txtDepartment.Text = user.Department;
        txtLocation.Text = user.Location;
    }

    protected void btnSaveProfile_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;
        try
        {
            var user = new UserAccount
            {
                UserId = SessionHelper.CurrentUserId,
                FullName = txtFullName.Text.Trim(),
                Email = txtEmail.Text.Trim(),
                Phone = txtPhone.Text.Trim(),
                Department = txtDepartment.Text.Trim(),
                Location = txtLocation.Text.Trim()
            };
            _userBll.UpdateProfile(user);
            lblSaved.Visible = true;
        }
        catch (Exception ex)
        {
            lblError.Text = ex.Message;
            lblError.Visible = true;
        }
    }

    protected void btnChangePassword_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;
        try
        {
            _userBll.ChangePassword(SessionHelper.CurrentUserId, txtCurrentPassword.Text, txtNewPassword.Text);
            txtCurrentPassword.Text = ""; txtNewPassword.Text = ""; txtConfirmPassword.Text = "";
            lblSaved.Visible = true;
            lblSaved.Text = "Password changed successfully.";
        }
        catch (Exception ex)
        {
            lblError.Text = ex.Message;
            lblError.Visible = true;
        }
    }
}
