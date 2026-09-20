using System;
using System.Web;
using GearGuruWeb.Models;

namespace GearGuruWeb.Common
{
    /// <summary>
    /// Centralizes access to the signed-in user's identity for the duration of the
    /// HTTP session, so code-behind pages never read Session[...] keys directly.
    /// </summary>
    public static class SessionHelper
    {
        private const string UserIdKey = "GG_UserId";
        private const string UserNameKey = "GG_UserName";
        private const string UserRoleKey = "GG_UserRole";
        private const string UserEmailKey = "GG_UserEmail";

        public static void SignIn(UserAccount user)
        {
            HttpContext.Current.Session[UserIdKey] = user.UserId;
            HttpContext.Current.Session[UserNameKey] = user.FullName;
            HttpContext.Current.Session[UserRoleKey] = user.Role;
            HttpContext.Current.Session[UserEmailKey] = user.Email;
        }

        public static void SignOut()
        {
            HttpContext.Current.Session.Clear();
            HttpContext.Current.Session.Abandon();
        }

        public static bool IsSignedIn
        {
            get { return HttpContext.Current.Session[UserIdKey] != null; }
        }

        public static int CurrentUserId
        {
            get { return IsSignedIn ? Convert.ToInt32(HttpContext.Current.Session[UserIdKey]) : 0; }
        }

        public static string CurrentUserName
        {
            get { return IsSignedIn ? HttpContext.Current.Session[UserNameKey].ToString() : ""; }
        }

        public static string CurrentUserRole
        {
            get { return IsSignedIn ? HttpContext.Current.Session[UserRoleKey].ToString() : ""; }
        }

        public static string CurrentUserEmail
        {
            get { return IsSignedIn ? HttpContext.Current.Session[UserEmailKey].ToString() : ""; }
        }

        public static bool IsInRole(string role)
        {
            return IsSignedIn && string.Equals(CurrentUserRole, role, StringComparison.OrdinalIgnoreCase);
        }
    }
}
