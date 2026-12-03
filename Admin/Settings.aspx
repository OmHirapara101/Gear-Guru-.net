<%@ Page Title="Settings" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Settings.aspx.cs" Inherits="Admin_Settings" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h2 style="margin:0 0 4px 0;">System Settings</h2>
    <p style="color:var(--slate-500); margin:0 0 20px 0;">Configure GearGuru for your organization</p>

    <div style="display:grid; grid-template-columns:220px 1fr; gap:16px; align-items:start;">
        <div class="gg-card settings-tab-nav">
            <asp:LinkButton runat="server" ID="tabGeneral" CssClass="settings-tab" OnClick="tabGeneral_Click"><svg class="tab-svg" viewBox="0 0 24 24"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>General</asp:LinkButton>
            <asp:LinkButton runat="server" ID="tabUserMgmt" CssClass="settings-tab" OnClick="tabUserMgmt_Click"><svg class="tab-svg" viewBox="0 0 24 24"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>User Management</asp:LinkButton>
            <asp:LinkButton runat="server" ID="tabSecurity" CssClass="settings-tab" OnClick="tabSecurity_Click"><svg class="tab-svg" viewBox="0 0 24 24"><rect x="3" y="11" width="18" height="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg>Security</asp:LinkButton>
            <asp:LinkButton runat="server" ID="tabIntegrations" CssClass="settings-tab" OnClick="tabIntegrations_Click"><svg class="tab-svg" viewBox="0 0 24 24"><path d="M10 13a5 5 0 0 0 7.54.54l3-3a5 5 0 0 0-7.07-7.07l-1.72 1.71"/><path d="M14 11a5 5 0 0 0-7.54-.54l-3 3a5 5 0 0 0 7.07 7.07l1.71-1.71"/></svg>Integrations</asp:LinkButton>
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
