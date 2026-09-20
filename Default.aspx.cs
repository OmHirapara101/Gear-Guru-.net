using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using GearGuruWeb.Common;

namespace WebApplication1
{
    public partial class _Default : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            // GearGuru entry point: route to the signed-in user's dashboard, or to Login.
            if (!SessionHelper.IsSignedIn)
            {
                Response.Redirect("~/Account/Login.aspx");
                return;
            }

            switch (SessionHelper.CurrentUserRole)
            {
                case "Admin": Response.Redirect("~/Admin/Dashboard.aspx"); break;
                case "Technician": Response.Redirect("~/Technician/Dashboard.aspx"); break;
                default: Response.Redirect("~/User/Dashboard.aspx"); break;
            }
        }
    }
}
