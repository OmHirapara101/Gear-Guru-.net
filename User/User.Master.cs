using System;
using System.Web.UI.HtmlControls;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;

/// <summary>Shared shell for every end-User page: enforces the User role.</summary>
public partial class User_UserMaster : System.Web.UI.MasterPage
{
    protected void Page_Load(object sender, EventArgs e)
    {
        if (!SessionHelper.IsSignedIn) { Response.Redirect("~/Account/Login.aspx"); return; }
        if (!SessionHelper.IsInRole("User")) { Response.Redirect("~/Account/Login.aspx"); return; }

        litUserName.Text = Server.HtmlEncode(SessionHelper.CurrentUserName);
        var user = new UserBLL().GetById(SessionHelper.CurrentUserId);
        litInitials.Text = user != null ? user.Initials : "?";

        var unread = new NotificationBLL().GetUnreadCount(SessionHelper.CurrentUserId);
        notifBadge.Visible = unread > 0;
        litNotifBadgeText.Text = unread > 0 ? unread.ToString() : "";

        litPageTitle.Text = string.IsNullOrEmpty(Page.Title) ? "Dashboard" : Page.Title;
        bool isDashboard = string.Equals(System.IO.Path.GetFileName(Request.Path), "Dashboard.aspx", StringComparison.OrdinalIgnoreCase);
        lnkHome.Visible = !isDashboard;
        crumbSep.Visible = !isDashboard;

        HighlightActiveNav();
    }

    private void HighlightActiveNav()
    {
        string page = System.IO.Path.GetFileName(Request.Path);
        var map = new System.Collections.Generic.Dictionary<string, HtmlAnchor>
        {
            { "Dashboard.aspx", navDashboard },
            { "MyRequests.aspx", navMyRequests },
            { "RequestDetails.aspx", navMyRequests },
            { "Profile.aspx", navProfile }
        };
        HtmlAnchor active;
        if (map.TryGetValue(page, out active)) active.Attributes["class"] = "sidebar-item active";
    }
}
