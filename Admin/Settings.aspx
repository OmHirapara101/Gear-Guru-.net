<%@ Page Title="Settings" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Settings.aspx.cs" Inherits="Admin_Settings" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h2 style="margin:0 0 4px 0;">System Settings</h2>
    <p style="color:var(--slate-500); margin:0 0 20px 0;">Configure GearGuru for your organization</p>

    <div style="display:grid; grid-template-columns:220px 1fr; gap:16px; align-items:start;">
        <div class="gg-card settings-tab-nav">
            <asp:LinkButton runat="server" ID="tabGeneral" CssClass="settings-tab" OnClick="tabGeneral_Click">&#9881; General</asp:LinkButton>
            <asp:LinkButton runat="server" ID="tabNotifications" CssClass="settings-tab" OnClick="tabNotifications_Click">&#128276; Notifications</asp:LinkButton>
            <asp:LinkButton runat="server" ID="tabUserMgmt" CssClass="settings-tab" OnClick="tabUserMgmt_Click">&#128101; User Management</asp:LinkButton>
            <asp:LinkButton runat="server" ID="tabSecurity" CssClass="settings-tab" OnClick="tabSecurity_Click">&#128274; Security</asp:LinkButton>
            <asp:LinkButton runat="server" ID="tabIntegrations" CssClass="settings-tab" OnClick="tabIntegrations_Click">&#128279; Integrations</asp:LinkButton>
        </div>

        <div>
            <asp:Label ID="lblSaved" runat="server" CssClass="validation-summary" style="background:var(--green-50); border-color:var(--green-100); color:var(--green-700);" Visible="false" Text="Settings saved." />

            <asp:MultiView ID="mvSettings" runat="server" ActiveViewIndex="0">

                <!-- ===================== GENERAL ===================== -->
                <asp:View ID="viewGeneral" runat="server">
                    <div class="gg-card" style="margin-bottom:16px;">
                        <h3 style="margin-top:0;">Organization Details</h3>
                        <div style="display:grid; grid-template-columns:1fr 1fr; gap:16px;">
                            <div class="gg-form-group"><label>Company Name</label><asp:TextBox ID="txtOrgName" runat="server" CssClass="gg-input" /></div>
                            <div class="gg-form-group"><label>Organization Code</label><asp:TextBox ID="txtOrgCode" runat="server" CssClass="gg-input" /></div>
                            <div class="gg-form-group">
                                <label>Admin Email</label>
                                <asp:TextBox ID="txtSupportEmail" runat="server" CssClass="gg-input" TextMode="Email" />
                                <asp:RegularExpressionValidator ID="revSupportEmail" runat="server" ControlToValidate="txtSupportEmail" CssClass="field-error" Display="Dynamic"
                                    ErrorMessage="Enter a valid email address." ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$" ValidationGroup="GeneralGroup" />
                            </div>
                            <div class="gg-form-group"><label>Support Phone</label><asp:TextBox ID="txtSupportPhone" runat="server" CssClass="gg-input" /></div>
                        </div>
                    </div>

                    <div class="gg-card" style="margin-bottom:16px;">
                        <h3 style="margin-top:0;">Locale &amp; Format</h3>
                        <div style="display:grid; grid-template-columns:1fr 1fr; gap:16px;">
                            <div class="gg-form-group">
                                <label>Timezone</label>
                                <asp:DropDownList ID="ddlTimezone" runat="server" CssClass="gg-select">
                                    <asp:ListItem Text="IST (Asia/Kolkata)" Value="IST" />
                                    <asp:ListItem Text="UTC" Value="UTC" />
                                    <asp:ListItem Text="EST (America/New_York)" Value="EST" />
                                </asp:DropDownList>
                            </div>
                            <div class="gg-form-group">
                                <label>Date Format</label>
                                <asp:DropDownList ID="ddlDateFormat" runat="server" CssClass="gg-select">
                                    <asp:ListItem Text="DD/MM/YYYY" Value="DD/MM/YYYY" />
                                    <asp:ListItem Text="MM/DD/YYYY" Value="MM/DD/YYYY" />
                                    <asp:ListItem Text="YYYY-MM-DD" Value="YYYY-MM-DD" />
                                </asp:DropDownList>
                            </div>
                            <div class="gg-form-group">
                                <label>Currency</label>
                                <asp:DropDownList ID="ddlCurrency" runat="server" CssClass="gg-select">
                                    <asp:ListItem Text="INR (₹)" Value="INR" />
                                    <asp:ListItem Text="USD ($)" Value="USD" />
                                    <asp:ListItem Text="EUR (€)" Value="EUR" />
                                </asp:DropDownList>
                            </div>
                            <div class="gg-form-group">
                                <label>Language</label>
                                <asp:DropDownList ID="ddlLanguage" runat="server" CssClass="gg-select">
                                    <asp:ListItem Text="English" Value="English" />
                                </asp:DropDownList>
                            </div>
                        </div>
                    </div>

                    <div class="gg-card" style="margin-bottom:16px;">
                        <h3 style="margin-top:0;">SLA Configuration</h3>
                        <div style="display:grid; grid-template-columns:1fr 1fr; gap:16px;">
                            <div class="gg-form-group">
                                <label>Critical Priority SLA (hours)</label>
                                <asp:TextBox ID="txtSlaCritical" runat="server" CssClass="gg-input" TextMode="Number" />
                                <asp:RangeValidator ID="rvCritical" runat="server" ControlToValidate="txtSlaCritical" Type="Integer" MinimumValue="1" MaximumValue="24" CssClass="field-error" Display="Dynamic" ErrorMessage="1-24 hours." ValidationGroup="GeneralGroup" />
                            </div>
                            <div class="gg-form-group">
                                <label>High Priority SLA (hours)</label>
                                <asp:TextBox ID="txtSlaHigh" runat="server" CssClass="gg-input" TextMode="Number" />
                                <asp:RangeValidator ID="rvHigh" runat="server" ControlToValidate="txtSlaHigh" Type="Integer" MinimumValue="1" MaximumValue="72" CssClass="field-error" Display="Dynamic" ErrorMessage="1-72 hours." ValidationGroup="GeneralGroup" />
                            </div>
                            <div class="gg-form-group">
                                <label>Medium Priority SLA (hours)</label>
                                <asp:TextBox ID="txtSlaMedium" runat="server" CssClass="gg-input" TextMode="Number" />
                            </div>
                            <div class="gg-form-group">
                                <label>Low Priority SLA (hours)</label>
                                <asp:TextBox ID="txtSlaLow" runat="server" CssClass="gg-input" TextMode="Number" />
                            </div>
                        </div>
                    </div>

                    <div style="text-align:right;">
                        <asp:Button ID="btnSaveGeneral" runat="server" Text="Save General Settings" CssClass="btn btn-primary" ValidationGroup="GeneralGroup" OnClick="btnSaveGeneral_Click" />
                    </div>
                </asp:View>

                <!-- ===================== NOTIFICATIONS ===================== -->
                <asp:View ID="viewNotifications" runat="server">
                    <div class="gg-card" style="margin-bottom:16px;">
                        <h3 style="margin-top:0;">Email Notifications</h3>

                        <div class="toggle-row">
                            <div><div class="toggle-title">New Request Submitted</div><div class="toggle-desc">Notify admin when any user submits a maintenance request</div></div>
                            <span class="toggle-switch"><asp:CheckBox ID="chkNewRequest" runat="server" /><span class="track"></span></span>
                        </div>
                        <div class="toggle-row">
                            <div><div class="toggle-title">Technician Assignment</div><div class="toggle-desc">Notify technician when a request is assigned to them</div></div>
                            <span class="toggle-switch"><asp:CheckBox ID="chkTechAssignment" runat="server" /><span class="track"></span></span>
                        </div>
                        <div class="toggle-row">
                            <div><div class="toggle-title">Status Update</div><div class="toggle-desc">Notify submitter when request status changes</div></div>
                            <span class="toggle-switch"><asp:CheckBox ID="chkStatusUpdate" runat="server" /><span class="track"></span></span>
                        </div>
                        <div class="toggle-row">
                            <div><div class="toggle-title">Critical Priority Alert</div><div class="toggle-desc">Immediate notification for critical priority requests</div></div>
                            <span class="toggle-switch"><asp:CheckBox ID="chkCriticalAlerts" runat="server" /><span class="track"></span></span>
                        </div>
                        <div class="toggle-row">
                            <div><div class="toggle-title">Weekly Summary Digest</div><div class="toggle-desc">Summary of all requests sent every Monday morning</div></div>
                            <span class="toggle-switch"><asp:CheckBox ID="chkWeeklyDigest" runat="server" /><span class="track"></span></span>
                        </div>
                        <div class="toggle-row">
                            <div><div class="toggle-title">SLA Breach Warning</div><div class="toggle-desc">Alert when a request is approaching or has breached SLA</div></div>
                            <span class="toggle-switch"><asp:CheckBox ID="chkSlaBreach" runat="server" /><span class="track"></span></span>
                        </div>
                        <div class="toggle-row">
                            <div><div class="toggle-title">Overdue Task Reminder</div><div class="toggle-desc">Remind technician of overdue assigned tasks daily</div></div>
                            <span class="toggle-switch"><asp:CheckBox ID="chkOverdueReminder" runat="server" /><span class="track"></span></span>
                        </div>
                    </div>

                    <div class="gg-card" style="margin-bottom:16px;">
                        <h3 style="margin-top:0;">Email Template Settings</h3>
                        <div style="display:grid; grid-template-columns:1fr 1fr; gap:16px;">
                            <div class="gg-form-group"><label>Sender Name</label><asp:TextBox ID="txtSenderName" runat="server" CssClass="gg-input" /></div>
                            <div class="gg-form-group">
                                <label>Sender Email</label>
                                <asp:TextBox ID="txtSenderEmail" runat="server" CssClass="gg-input" TextMode="Email" />
                                <asp:RegularExpressionValidator ID="revSenderEmail" runat="server" ControlToValidate="txtSenderEmail" CssClass="field-error" Display="Dynamic"
                                    ErrorMessage="Enter a valid email address." ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$" ValidationGroup="NotifyGroup" />
                            </div>
                            <div class="gg-form-group" style="grid-column:1 / -1;"><label>Email Footer Text</label><asp:TextBox ID="txtEmailFooter" runat="server" CssClass="gg-input" /></div>
                        </div>
                    </div>

                    <div style="text-align:right;">
                        <asp:Button ID="btnSaveNotifications" runat="server" Text="Save Notification Settings" CssClass="btn btn-primary" ValidationGroup="NotifyGroup" OnClick="btnSaveNotifications_Click" />
                    </div>
                </asp:View>

                <!-- ===================== USER MANAGEMENT ===================== -->
                <asp:View ID="viewUserMgmt" runat="server">
                    <div class="gg-card" style="padding:0;">
                        <div style="display:flex; justify-content:space-between; align-items:center; padding:18px 20px;">
                            <div>
                                <h3 style="margin:0;">User Accounts</h3>
                                <p style="margin:2px 0 0 0; color:var(--slate-500); font-size:13px;"><asp:Literal ID="litUserCount" runat="server" /> registered users</p>
                            </div>
                            <a href="~/Admin/TechnicianForm.aspx" runat="server" class="btn btn-primary">+ Invite User</a>
                        </div>
                        <table class="gg-table">
                            <thead><tr><th>Name</th><th>Email</th><th>Role</th><th>Status</th><th>Last Login</th><th>Actions</th></tr></thead>
                            <tbody>
                                <asp:Repeater ID="rptUsers" runat="server">
                                    <ItemTemplate>
                                        <tr>
                                            <td><div style="display:flex; align-items:center; gap:8px;"><div class="profile-avatar" style="width:28px;height:28px;font-size:10px;"><%# Eval("Initials") %></div><%# Eval("FullName") %></div></td>
                                            <td><%# Eval("Email") %></td>
                                            <td><span class="badge <%# GetRoleCss(Eval("Role")) %>"><%# Eval("Role") %></span></td>
                                            <td><span class="badge <%# Eval("IsActive").ToString() == "True" ? "badge-green badge-green-text" : "badge-slate badge-slate-text" %>"><span class="dot <%# Eval("IsActive").ToString() == "True" ? "dot-green" : "dot-slate" %>"></span><%# Eval("IsActive").ToString() == "True" ? "Active" : "Disabled" %></span></td>
                                            <td><%# Eval("LastLoginAt", "{0:yyyy-MM-dd}") %></td>
                                            <td><a href='<%# "TechnicianForm.aspx?id=" + Eval("UserId") %>' class="btn btn-outline btn-sm">Edit</a></td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                    </div>
                </asp:View>

                <!-- ===================== SECURITY ===================== -->
                <asp:View ID="viewSecurity" runat="server">
                    <div class="gg-card" style="margin-bottom:16px;">
                        <h3 style="margin-top:0;">Password Policy</h3>
                        <div style="display:grid; grid-template-columns:1fr 1fr; gap:16px; margin-bottom:8px;">
                            <div class="gg-form-group"><label>Minimum Password Length</label><asp:TextBox ID="txtMinPwdLength" runat="server" CssClass="gg-input" TextMode="Number" /></div>
                            <div class="gg-form-group"><label>Password Expiry (days)</label><asp:TextBox ID="txtPwdExpiry" runat="server" CssClass="gg-input" TextMode="Number" /></div>
                            <div class="gg-form-group"><label>Max Login Attempts</label><asp:TextBox ID="txtMaxLoginAttempts" runat="server" CssClass="gg-input" TextMode="Number" /></div>
                            <div class="gg-form-group"><label>Session Timeout (minutes)</label><asp:TextBox ID="txtSessionTimeout" runat="server" CssClass="gg-input" TextMode="Number" /></div>
                        </div>
                        <asp:CheckBox ID="chkReqUppercase" runat="server" Text=" Require uppercase letters" /><br /><br />
                        <asp:CheckBox ID="chkReqNumbers" runat="server" Text=" Require numbers" /><br /><br />
                        <asp:CheckBox ID="chkReqSpecial" runat="server" Text=" Require special characters" /><br /><br />
                        <asp:CheckBox ID="chkPreventReuse" runat="server" Text=" Prevent password reuse (last 5)" />
                    </div>

                    <div class="gg-card" style="margin-bottom:16px;">
                        <h3 style="margin-top:0;">Access Control</h3>
                        <div class="toggle-row">
                            <div><div class="toggle-title">Allow user self-registration</div><div class="toggle-desc">New users can sign up without admin invite</div></div>
                            <span class="toggle-switch"><asp:CheckBox ID="chkSelfRegistration" runat="server" /><span class="track"></span></span>
                        </div>
                        <div class="toggle-row">
                            <div><div class="toggle-title">Require email verification</div><div class="toggle-desc">New accounts must verify email before access</div></div>
                            <span class="toggle-switch"><asp:CheckBox ID="chkEmailVerification" runat="server" /><span class="track"></span></span>
                        </div>
                        <div class="toggle-row">
                            <div><div class="toggle-title">IP Allowlisting</div><div class="toggle-desc">Restrict access to specific IP ranges</div></div>
                            <span class="toggle-switch"><asp:CheckBox ID="chkIpAllowlisting" runat="server" /><span class="track"></span></span>
                        </div>
                        <div class="toggle-row">
                            <div><div class="toggle-title">Audit logging</div><div class="toggle-desc">Log all user actions for compliance</div></div>
                            <span class="toggle-switch"><asp:CheckBox ID="chkAuditLogging" runat="server" /><span class="track"></span></span>
                        </div>
                    </div>

                    <div style="text-align:right;">
                        <asp:Button ID="btnSaveSecurity" runat="server" Text="Save Security Settings" CssClass="btn btn-primary" CausesValidation="false" OnClick="btnSaveSecurity_Click" />
                    </div>
                </asp:View>

                <!-- ===================== INTEGRATIONS ===================== -->
                <asp:View ID="viewIntegrations" runat="server">
                    <div class="gg-card">
                        <h3 style="margin-top:0;">Integrations</h3>
                        <p style="color:var(--slate-500);">No third-party integrations are configured yet. Connect email, SMS, or single sign-on providers here in a future release.</p>
                    </div>
                </asp:View>

            </asp:MultiView>
        </div>
    </div>

</asp:Content>
