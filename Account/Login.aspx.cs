using System;
using System.Web.Security;
using GearGuruWeb.BLL;
using GearGuruWeb.Common;

/// <summary>
/// Code-behind for the login screen: authenticates against UserBLL, confirms the
/// selected "Sign in as" role tab matches the account's actual role, and starts
/// a session (optionally a persistent Forms Auth cookie via "Remember me").
/// </summary>
public partial class Account_Login : System.Web.UI.Page
{
    private readonly UserBLL _userBll = new UserBLL();

    protected void Page_Load(object sender, EventArgs e)
    {
        if (SessionHelper.IsSignedIn)
        {
            RedirectToRoleHome(SessionHelper.CurrentUserRole);
        }
    }

    protected void btnLogin_Click(object sender, EventArgs e)
    {
        if (!Page.IsValid) return;

        var user = _userBll.Authenticate(txtEmail.Text.Trim(), txtPassword.Text);
        if (user == null)
        {
            lblLoginError.Text = "Invalid email or password.";
            lblLoginError.Visible = true;
            return;
        }

        string selectedRole = rblRole.SelectedValue;
        if (!string.Equals(user.Role, selectedRole, StringComparison.OrdinalIgnoreCase))
        {
            lblLoginError.Text = "This account is registered as " + user.Role + ". Please choose the correct \"Sign in as\" option.";
            lblLoginError.Visible = true;
            return;
        }

        SessionHelper.SignIn(user);
        FormsAuthentication.SetAuthCookie(user.Email, chkRememberMe.Checked);
        RedirectToRoleHome(user.Role);
    }

    private void RedirectToRoleHome(string role)
    {
        switch (role)
        {
            case "Admin": Response.Redirect("~/Admin/Dashboard.aspx"); break;
            case "Technician": Response.Redirect("~/Technician/Dashboard.aspx"); break;
            default: Response.Redirect("~/User/Dashboard.aspx"); break;
        }
    }
}
