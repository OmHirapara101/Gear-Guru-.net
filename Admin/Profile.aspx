<%@ Page Title="My Profile" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Profile.aspx.cs" Inherits="Admin_Profile" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h2 style="margin:0 0 4px 0;">My Profile</h2>
    <p style="color:var(--slate-500); margin:0 0 20px 0;">Manage your account information and preferences</p>

    <asp:Label ID="lblSaved" runat="server" CssClass="validation-summary" style="background:var(--green-50); border-color:var(--green-100); color:var(--green-700);" Visible="false" Text="Profile updated." />
    <asp:Label ID="lblError" runat="server" CssClass="validation-summary" Visible="false" />

    <div class="gg-card" style="margin-bottom:18px;">
        <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:16px;">
            <div style="display:flex; align-items:center; gap:16px;">
                <div class="profile-avatar" style="width:64px;height:64px;font-size:22px;"><asp:Literal ID="litHeaderInitials" runat="server" /></div>
                <div>
                    <div style="font-size:18px; font-weight:700;"><asp:Literal ID="litHeaderName" runat="server" /></div>
                    <div style="color:var(--slate-500); font-size:13px;"><asp:Literal ID="litHeaderEmail" runat="server" /></div>
                    <div style="margin-top:6px; display:flex; gap:6px; align-items:center;">
                        <span class="badge badge-green badge-green-text"><span class="dot dot-green"></span>Active</span>
                        <span class="badge badge-blue badge-blue-text">Administrator</span>
                        <span style="color:var(--slate-400); font-size:13px;"><asp:Literal ID="litHeaderDept" runat="server" /></span>
                    </div>
                </div>
            </div>
            <div style="display:flex; gap:28px; text-align:center;">
                <div><div style="font-size:22px; font-weight:800; color:var(--blue-600);"><asp:Literal ID="litTasksDone" runat="server" /></div><div style="font-size:12px; color:var(--slate-500);">Tasks Done</div></div>
                <div><div style="font-size:22px; font-weight:800; color:var(--blue-600);"><asp:Literal ID="litOpenItems" runat="server" /></div><div style="font-size:12px; color:var(--slate-500);">Open Items</div></div>
                <div><div style="font-size:22px; font-weight:800; color:var(--blue-600);"><asp:Literal ID="litDaysActive" runat="server" /></div><div style="font-size:12px; color:var(--slate-500);">Days Active</div></div>
            </div>
        </div>
    </div>

    <div style="display:flex; gap:2px; background:var(--slate-100); border-radius:var(--radius-lg); padding:3px; width:fit-content; margin-bottom:16px;">
        <asp:LinkButton ID="tabProfile" runat="server" CssClass="btn btn-sm" OnClick="tabProfile_Click">Profile</asp:LinkButton>
        <asp:LinkButton ID="tabSecurity" runat="server" CssClass="btn btn-sm btn-outline" style="border:none;" OnClick="tabSecurity_Click">Security</asp:LinkButton>
        <asp:LinkButton ID="tabActivity" runat="server" CssClass="btn btn-sm btn-outline" style="border:none;" OnClick="tabActivity_Click">Activity</asp:LinkButton>
    </div>

    <asp:MultiView ID="mvProfile" runat="server" ActiveViewIndex="0">

        <!-- ===================== PROFILE TAB ===================== -->
        <asp:View ID="viewProfile" runat="server">
            <div style="display:grid; grid-template-columns:2fr 1fr; gap:16px; align-items:start;">
                <div class="gg-card">
                    <h3 style="margin-top:0;">Personal Information</h3>
                    <div style="display:grid; grid-template-columns:1fr 1fr; gap:16px;">
                        <div class="gg-form-group">
                            <label>First Name *</label>
                            <asp:TextBox ID="txtFirstName" runat="server" CssClass="gg-input" />
                            <asp:RequiredFieldValidator ID="rfvFirst" runat="server" ControlToValidate="txtFirstName" CssClass="field-error" Display="Dynamic" ErrorMessage="First name is required." ValidationGroup="ProfileGroup" />
                        </div>
                        <div class="gg-form-group">
                            <label>Last Name</label>
                            <asp:TextBox ID="txtLastName" runat="server" CssClass="gg-input" />
                        </div>
                        <div class="gg-form-group" style="grid-column:1 / -1;">
                            <label>Email Address *</label>
                            <asp:TextBox ID="txtEmail" runat="server" CssClass="gg-input" TextMode="Email" />
                            <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail" CssClass="field-error" Display="Dynamic" ErrorMessage="Email is required." ValidationGroup="ProfileGroup" />
                            <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail" CssClass="field-error" Display="Dynamic"
                                ErrorMessage="Enter a valid email address." ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$" ValidationGroup="ProfileGroup" />
                        </div>
                        <div class="gg-form-group"><label>Phone Number</label><asp:TextBox ID="txtPhone" runat="server" CssClass="gg-input" /></div>
                        <div class="gg-form-group">
                            <label>Department</label>
                            <asp:DropDownList ID="ddlDepartment" runat="server" CssClass="gg-select">
                                <asp:ListItem Text="Operations" Value="Operations" />
                                <asp:ListItem Text="Facilities Management" Value="Facilities Management" />
                                <asp:ListItem Text="Production" Value="Production" />
                                <asp:ListItem Text="IT" Value="IT" />
                            </asp:DropDownList>
                        </div>
                        <div class="gg-form-group" style="grid-column:1 / -1;"><label>Office Location</label><asp:TextBox ID="txtLocation" runat="server" CssClass="gg-input" /></div>
                        <div class="gg-form-group" style="grid-column:1 / -1;"><label>Bio</label><asp:TextBox ID="txtBio" runat="server" CssClass="gg-textarea" TextMode="MultiLine" Rows="3" /></div>
                    </div>
                    <div style="display:flex; justify-content:flex-end; gap:10px; margin-top:8px;">
                        <asp:Button ID="btnDiscard" runat="server" Text="Discard" CssClass="btn btn-outline" CausesValidation="false" OnClick="btnDiscard_Click" />
                        <asp:Button ID="btnSaveProfile" runat="server" Text="Save Changes" CssClass="btn btn-primary" ValidationGroup="ProfileGroup" OnClick="btnSaveProfile_Click" />
                    </div>
                </div>

                <div>
                    <div class="gg-card" style="margin-bottom:16px;">
                        <h3 style="margin-top:0;">Role &amp; Permissions</h3>
                        <span class="badge badge-blue badge-blue-text" style="margin-bottom:10px; display:inline-block;">Administrator</span>
                        <div style="font-size:13px; line-height:2;">
                            <div>&#9989; Manage equipment</div>
                            <div>&#9989; Assign technicians</div>
                            <div>&#9989; View all requests</div>
                            <div>&#9989; Manage teams</div>
                            <div>&#9989; Generate reports</div>
                            <div>&#9989; System settings</div>
                        </div>
                    </div>
                    <div class="gg-card">
                        <h3 style="margin-top:0;">Account Details</h3>
                        <div style="display:flex; justify-content:space-between; padding:6px 0; font-size:13px;"><span style="color:var(--slate-500);">Employee ID</span><strong><asp:Literal ID="litEmployeeId" runat="server" /></strong></div>
                        <div style="display:flex; justify-content:space-between; padding:6px 0; font-size:13px;"><span style="color:var(--slate-500);">Member Since</span><strong><asp:Literal ID="litMemberSince" runat="server" /></strong></div>
                        <div style="display:flex; justify-content:space-between; padding:6px 0; font-size:13px;"><span style="color:var(--slate-500);">Last Login</span><strong><asp:Literal ID="litLastLogin" runat="server" /></strong></div>
                        <div style="display:flex; justify-content:space-between; padding:6px 0; font-size:13px;"><span style="color:var(--slate-500);">Time Zone</span><strong>IST (UTC+5:30)</strong></div>
                    </div>
                </div>
            </div>
        </asp:View>

        <!-- ===================== SECURITY TAB ===================== -->
        <asp:View ID="viewSecurity" runat="server">
            <div class="gg-card" style="max-width:600px;">
                <h3 style="margin-top:0;">Change Password</h3>
                <div class="gg-form-group">
                    <label>Current Password *</label>
                    <asp:TextBox ID="txtCurrentPassword" runat="server" CssClass="gg-input" TextMode="Password" />
                    <asp:RequiredFieldValidator ID="rfvCurrent" runat="server" ControlToValidate="txtCurrentPassword" CssClass="field-error" Display="Dynamic" ErrorMessage="Current password is required." ValidationGroup="PasswordGroup" />
                </div>
                <div class="gg-form-group">
                    <label>New Password *</label>
                    <asp:TextBox ID="txtNewPassword" runat="server" CssClass="gg-input" TextMode="Password" />
                    <asp:RequiredFieldValidator ID="rfvNew" runat="server" ControlToValidate="txtNewPassword" CssClass="field-error" Display="Dynamic" ErrorMessage="New password is required." ValidationGroup="PasswordGroup" />
                    <asp:RegularExpressionValidator ID="revNew" runat="server" ControlToValidate="txtNewPassword" CssClass="field-error" Display="Dynamic"
                        ErrorMessage="Minimum 8 characters, at least one letter and one number." ValidationExpression="^(?=.*[A-Za-z])(?=.*\d).{8,}$" ValidationGroup="PasswordGroup" />
                </div>
                <div class="gg-form-group">
                    <label>Confirm New Password *</label>
                    <asp:TextBox ID="txtConfirmPassword" runat="server" CssClass="gg-input" TextMode="Password" />
                    <asp:CompareValidator ID="cvConfirm" runat="server" ControlToValidate="txtConfirmPassword" ControlToCompare="txtNewPassword"
                        CssClass="field-error" Display="Dynamic" ErrorMessage="Passwords do not match." ValidationGroup="PasswordGroup" />
                </div>
                <asp:Button ID="btnChangePassword" runat="server" Text="Change Password" CssClass="btn btn-primary" ValidationGroup="PasswordGroup" OnClick="btnChangePassword_Click" />
            </div>
        </asp:View>

        <!-- ===================== ACTIVITY TAB ===================== -->
        <asp:View ID="viewActivity" runat="server">
            <div class="gg-card">
                <h3 style="margin-top:0;">Recent Activity</h3>
                <p style="color:var(--slate-500); margin-top:-8px; font-size:13px;">All actions performed by your account</p>
                <asp:Repeater ID="rptActivity" runat="server">
                    <ItemTemplate>
                        <div style="display:flex; gap:12px; padding:14px 0; border-bottom:1px solid var(--slate-100);">
                            <div style="width:36px;height:36px; border-radius:50%; background:var(--slate-100); display:flex; align-items:center; justify-content:center; flex-shrink:0;">&#128221;</div>
                            <div>
                                <div style="font-weight:600;"><%# Eval("Action") %></div>
                                <div style="font-size:12px; color:var(--slate-400);"><%# Eval("CreatedAt", "{0:yyyy-MM-dd HH:mm}") %></div>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
                <asp:Label ID="lblNoActivity" runat="server" Text="No activity recorded yet." Visible="false" style="color:var(--slate-400);" />
            </div>
        </asp:View>

    </asp:MultiView>

</asp:Content>
