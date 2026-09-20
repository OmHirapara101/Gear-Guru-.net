using System;
using System.Linq;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;
using GearGuruWeb.Models;

/// <summary>Admin's own profile: header summary, Personal Info / Security / Activity tabs.</summary>
public partial class Admin_Profile : System.Web.UI.Page
{
    private readonly UserBLL _userBll = new UserBLL();
    private readonly RequestBLL _requestBll = new RequestBLL();
    private readonly DashboardBLL _dashboardBll = new DashboardBLL();

    private int ActiveTab
    {
        get { return ViewState["ActiveTab"] == null ? 0 : (int)ViewState["ActiveTab"]; }
        set { ViewState["ActiveTab"] = value; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            LoadHeader();
            LoadProfile();
        }
        ApplyActiveTab();
    }

    private void ApplyActiveTab()
    {
        mvProfile.ActiveViewIndex = ActiveTab;
        var tabs = new[] { tabProfile, tabSecurity, tabActivity };
        for (int i = 0; i < tabs.Length; i++)
            tabs[i].CssClass = i == ActiveTab ? "btn btn-sm" : "btn btn-sm btn-outline";
        tabs[ActiveTab].Attributes["style"] = "background:#fff; box-shadow:var(--shadow-sm); border:none;";
        for (int i = 0; i < tabs.Length; i++)
            if (i != ActiveTab) tabs[i].Attributes["style"] = "border:none;";
    }

    protected void tabProfile_Click(object sender, EventArgs e) { ActiveTab = 0; ApplyActiveTab(); }
    protected void tabSecurity_Click(object sender, EventArgs e) { ActiveTab = 1; ApplyActiveTab(); }
    protected void tabActivity_Click(object sender, EventArgs e) { ActiveTab = 2; LoadActivity(); ApplyActiveTab(); }

    private void LoadHeader()
    {
        var user = _userBll.GetById(SessionHelper.CurrentUserId);
        if (user == null) return;

        litHeaderInitials.Text = user.Initials;
        litHeaderName.Text = user.FullName;
        litHeaderEmail.Text = user.Email;
        litHeaderDept.Text = user.Department;

        var completedByMe = _requestBll.GetAll(null, "Completed", "All", null, null).Count(r => r.AssignedToUserId == user.UserId);
        litTasksDone.Text = completedByMe.ToString();

        var stats = _dashboardBll.GetAdminStats();
        litOpenItems.Text = stats.OpenRequests.ToString();

        int daysActive = Math.Max(0, (DateTime.Now.Date - user.CreatedAt.Date).Days);
        litDaysActive.Text = daysActive.ToString();
    }

    private void LoadProfile()
    {
        var user = _userBll.GetById(SessionHelper.CurrentUserId);
        if (user == null) return;

        var nameParts = (user.FullName ?? "").Split(new[] { ' ' }, 2);
        txtFirstName.Text = nameParts.Length > 0 ? nameParts[0] : "";
        txtLastName.Text = nameParts.Length > 1 ? nameParts[1] : "";
        txtEmail.Text = user.Email;
        txtPhone.Text = user.Phone;
        if (!string.IsNullOrEmpty(user.Department)) ddlDepartment.SelectedValue = user.Department;
        txtLocation.Text = user.Location;
        txtBio.Text = user.Bio;

        litEmployeeId.Text = string.IsNullOrEmpty(user.EmployeeCode) ? "N/A" : user.EmployeeCode;
        litMemberSince.Text = user.CreatedAt.ToString("MMM yyyy");
        litLastLogin.Text = user.LastLoginAt.HasValue ? user.LastLoginAt.Value.ToString("MMM d, yyyy") : "Never";
    }

    private void LoadActivity()
    {
        var activity = _requestBll.GetTimelineByUser(SessionHelper.CurrentUserId, 20);
        rptActivity.DataSource = activity;
        rptActivity.DataBind();
        lblNoActivity.Visible = activity.Count == 0;
    }

    protected void btnDiscard_Click(object sender, EventArgs e)
    {
        LoadProfile();
    }

    protected void btnSaveProfile_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;
        try
        {
            var user = new UserAccount
            {
                UserId = SessionHelper.CurrentUserId,
                FullName = (txtFirstName.Text.Trim() + " " + txtLastName.Text.Trim()).Trim(),
                Email = txtEmail.Text.Trim(),
                Phone = txtPhone.Text.Trim(),
                Department = ddlDepartment.SelectedValue,
                Location = txtLocation.Text.Trim(),
                Bio = txtBio.Text.Trim()
            };
            _userBll.UpdateProfile(user);
            LoadHeader();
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
