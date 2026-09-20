using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.Optimization;
using System.Web.Routing;
using System.Web.Security;
using System.Web.SessionState;
using GearGuruWeb.BLL;

namespace WebApplication1
{
    public class Global : HttpApplication
    {
        void Application_Start(object sender, EventArgs e)
        {
            // Code that runs on application startup
            RouteConfig.RegisterRoutes(RouteTable.Routes);
            BundleConfig.RegisterBundles(BundleTable.Bundles);

            // GearGuru: first-run only - seeds 1 demo Admin / 3 Technicians / 2 Users
            // into the Users table with properly PBKDF2-hashed passwords if the table
            // is currently empty. Default password for every seeded account:
            // GearGuru@123
            try
            {
                new UserBLL().SeedDemoUsersIfEmpty();
            }
            catch
            {
                // Swallow at startup if the DB isn't reachable yet; the login page
                // will simply show an error until the connection string / DB is fixed.
            }
        }
    }
}
