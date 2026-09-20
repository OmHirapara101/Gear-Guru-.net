using System;
using System.Web.Security;
using GearGuruWeb.Common;

/// <summary>Signs the current user out and returns to the login page.</summary>
public partial class Account_Logout : System.Web.UI.Page
{
    protected void Page_Load(object sender, EventArgs e)
    {
        SessionHelper.SignOut();
        FormsAuthentication.SignOut();
        Response.Redirect("~/Account/Login.aspx");
    }
}
