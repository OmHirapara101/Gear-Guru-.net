using System;
using GearGuruWeb.BLL;

/// <summary>
/// Admin-only system settings across 5 tabs (General, Notifications, User Management,
/// Security, Integrations), implemented with a single MultiView so no client script
/// is needed to switch tabs.
/// </summary>
public partial class Admin_Settings : System.Web.UI.Page
{
    private readonly SettingsBLL _settingsBll = new SettingsBLL();
    private readonly UserBLL _userBll = new UserBLL();

    private int ActiveTab
    {
        get { return ViewState["ActiveTab"] == null ? 0 : (int)ViewState["ActiveTab"]; }
        set { ViewState["ActiveTab"] = value; }
    }

    protected void Page_Load(object sender, EventArgs e)
    {
        if (!IsPostBack)
        {
            LoadGeneral();
            LoadNotifications();
            LoadSecurity();
            LoadUsers();
        }
        ApplyActiveTab();
    }

    private void ApplyActiveTab()
    {
        mvSettings.ActiveViewIndex = ActiveTab;
        var tabs = new[] { tabGeneral, tabNotifications, tabUserMgmt, tabSecurity, tabIntegrations };
        for (int i = 0; i < tabs.Length; i++)
            tabs[i].CssClass = "settings-tab" + (i == ActiveTab ? " active" : "");
    }

    protected void tabGeneral_Click(object sender, EventArgs e) { ActiveTab = 0; ApplyActiveTab(); }
    protected void tabNotifications_Click(object sender, EventArgs e) { ActiveTab = 1; ApplyActiveTab(); }
    protected void tabUserMgmt_Click(object sender, EventArgs e) { ActiveTab = 2; LoadUsers(); ApplyActiveTab(); }
    protected void tabSecurity_Click(object sender, EventArgs e) { ActiveTab = 3; ApplyActiveTab(); }
    protected void tabIntegrations_Click(object sender, EventArgs e) { ActiveTab = 4; ApplyActiveTab(); }

    // ---------------- General ----------------
    private void LoadGeneral()
    {
        var all = _settingsBll.GetAll();
        txtOrgName.Text = Get(all, "OrgName", "GearGuru Pvt. Ltd.");
        txtOrgCode.Text = Get(all, "OrgCode", "GG-IND-2024");
        txtSupportEmail.Text = Get(all, "SupportEmail", "admin@gearguru.in");
        txtSupportPhone.Text = Get(all, "SupportPhone", "+91 79-XXXX-XXXX");
        ddlTimezone.SelectedValue = Get(all, "Timezone", "IST");
        ddlDateFormat.SelectedValue = Get(all, "DateFormat", "DD/MM/YYYY");
        ddlCurrency.SelectedValue = Get(all, "Currency", "INR");
        txtSlaCritical.Text = Get(all, "SlaCriticalHours", "4");
        txtSlaHigh.Text = Get(all, "SlaHighHours", "24");
        txtSlaMedium.Text = Get(all, "SlaMediumHours", "72");
        txtSlaLow.Text = Get(all, "SlaLowHours", "168");
    }

    protected void btnSaveGeneral_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;
        _settingsBll.Save("OrgName", txtOrgName.Text.Trim());
        _settingsBll.Save("OrgCode", txtOrgCode.Text.Trim());
        _settingsBll.Save("SupportEmail", txtSupportEmail.Text.Trim());
        _settingsBll.Save("SupportPhone", txtSupportPhone.Text.Trim());
        _settingsBll.Save("Timezone", ddlTimezone.SelectedValue);
        _settingsBll.Save("DateFormat", ddlDateFormat.SelectedValue);
        _settingsBll.Save("Currency", ddlCurrency.SelectedValue);
        _settingsBll.Save("SlaCriticalHours", txtSlaCritical.Text.Trim());
        _settingsBll.Save("SlaHighHours", txtSlaHigh.Text.Trim());
        _settingsBll.Save("SlaMediumHours", txtSlaMedium.Text.Trim());
        _settingsBll.Save("SlaLowHours", txtSlaLow.Text.Trim());
        ShowSaved();
    }

    // ---------------- Notifications ----------------
    private void LoadNotifications()
    {
        var all = _settingsBll.GetAll();
        chkNewRequest.Checked = GetBool(all, "NotifyNewRequest", true);
        chkTechAssignment.Checked = GetBool(all, "NotifyTechAssignment", true);
        chkStatusUpdate.Checked = GetBool(all, "NotifyStatusUpdate", true);
        chkCriticalAlerts.Checked = GetBool(all, "NotifyCriticalAlert", true);
        chkWeeklyDigest.Checked = GetBool(all, "NotifyWeeklyDigest", false);
        chkSlaBreach.Checked = GetBool(all, "NotifySlaBreach", true);
        chkOverdueReminder.Checked = GetBool(all, "NotifyOverdueReminder", true);
        txtSenderName.Text = Get(all, "SenderName", "GearGuru Notifications");
        txtSenderEmail.Text = Get(all, "SenderEmail", "noreply@gearguru.in");
        txtEmailFooter.Text = Get(all, "EmailFooter", "GearGuru Pvt. Ltd.");
    }

    protected void btnSaveNotifications_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;
        _settingsBll.Save("NotifyNewRequest", B(chkNewRequest.Checked));
        _settingsBll.Save("NotifyTechAssignment", B(chkTechAssignment.Checked));
        _settingsBll.Save("NotifyStatusUpdate", B(chkStatusUpdate.Checked));
        _settingsBll.Save("NotifyCriticalAlert", B(chkCriticalAlerts.Checked));
        _settingsBll.Save("NotifyWeeklyDigest", B(chkWeeklyDigest.Checked));
        _settingsBll.Save("NotifySlaBreach", B(chkSlaBreach.Checked));
        _settingsBll.Save("NotifyOverdueReminder", B(chkOverdueReminder.Checked));
        _settingsBll.Save("SenderName", txtSenderName.Text.Trim());
        _settingsBll.Save("SenderEmail", txtSenderEmail.Text.Trim());
        _settingsBll.Save("EmailFooter", txtEmailFooter.Text.Trim());
        ShowSaved();
    }

    // ---------------- User Management ----------------
    private void LoadUsers()
    {
        var users = _userBll.GetAllUsers();
        litUserCount.Text = users.Count.ToString();
        rptUsers.DataSource = users;
        rptUsers.DataBind();
    }

    protected string GetRoleCss(object role)
    {
        switch (role.ToString())
        {
            case "Admin": return "badge-blue badge-blue-text";
            case "Technician": return "badge-green badge-green-text";
            default: return "badge-violet badge-violet-text";
        }
    }

    // ---------------- Security ----------------
    private void LoadSecurity()
    {
        var all = _settingsBll.GetAll();
        txtMinPwdLength.Text = Get(all, "MinPwdLength", "8");
        txtPwdExpiry.Text = Get(all, "PwdExpiryDays", "90");
        txtMaxLoginAttempts.Text = Get(all, "MaxLoginAttempts", "5");
        txtSessionTimeout.Text = Get(all, "SessionTimeoutMinutes", "30");
        chkReqUppercase.Checked = GetBool(all, "ReqUppercase", true);
        chkReqNumbers.Checked = GetBool(all, "ReqNumbers", true);
        chkReqSpecial.Checked = GetBool(all, "ReqSpecial", true);
        chkPreventReuse.Checked = GetBool(all, "PreventReuse", false);
        chkSelfRegistration.Checked = GetBool(all, "SelfRegistration", false);
        chkEmailVerification.Checked = GetBool(all, "EmailVerification", true);
        chkIpAllowlisting.Checked = GetBool(all, "IpAllowlisting", true);
        chkAuditLogging.Checked = GetBool(all, "AuditLogging", true);
    }

    protected void btnSaveSecurity_Click(object sender, EventArgs e)
    {
        _settingsBll.Save("MinPwdLength", txtMinPwdLength.Text.Trim());
        _settingsBll.Save("PwdExpiryDays", txtPwdExpiry.Text.Trim());
        _settingsBll.Save("MaxLoginAttempts", txtMaxLoginAttempts.Text.Trim());
        _settingsBll.Save("SessionTimeoutMinutes", txtSessionTimeout.Text.Trim());
        _settingsBll.Save("ReqUppercase", B(chkReqUppercase.Checked));
        _settingsBll.Save("ReqNumbers", B(chkReqNumbers.Checked));
        _settingsBll.Save("ReqSpecial", B(chkReqSpecial.Checked));
        _settingsBll.Save("PreventReuse", B(chkPreventReuse.Checked));
        _settingsBll.Save("SelfRegistration", B(chkSelfRegistration.Checked));
        _settingsBll.Save("EmailVerification", B(chkEmailVerification.Checked));
        _settingsBll.Save("IpAllowlisting", B(chkIpAllowlisting.Checked));
        _settingsBll.Save("AuditLogging", B(chkAuditLogging.Checked));
        ShowSaved();
    }

    // ---------------- Shared helpers ----------------
    private void ShowSaved()
    {
        lblSaved.Visible = true;
    }

    private string Get(System.Collections.Generic.Dictionary<string, string> dict, string key, string fallback)
    {
        string val;
        return dict.TryGetValue(key, out val) && !string.IsNullOrEmpty(val) ? val : fallback;
    }

    private bool GetBool(System.Collections.Generic.Dictionary<string, string> dict, string key, bool fallback)
    {
        string val;
        if (!dict.TryGetValue(key, out val)) return fallback;
        return val == "true";
    }

    private string B(bool value) { return value ? "true" : "false"; }
}
