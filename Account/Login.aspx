<%@ Page Title="Login - GearGuru" Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="Account_Login" %>
<!DOCTYPE html>
<html>
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>GearGuru - Login</title>
    <link rel="stylesheet" href="~/Content/gearguru.css" runat="server" />
</head>
<body>
    <form id="form1" runat="server">
        <div class="login-split">

            <!-- Left brand panel -->
            <div class="login-left">
                <div class="brand-row">
                    <span class="logo-dot">GG</span>
                    <div>
                        <div class="brand-name">GearGuru</div>
                        <div class="brand-tagline">Maintenance Management</div>
                    </div>
                </div>

                <div>
                    <h1 class="hero-title">Keep your machines<br />running at peak</h1>
                    <p class="hero-subtitle">Enterprise-grade maintenance management for manufacturing plants, facilities, and industrial operations.</p>
                </div>

                <div class="feature-list">
                    <div class="feature-item">
                        <span class="feature-icon">&#9881;</span>
                        <div>
                            <div class="feature-title">Equipment Tracking</div>
                            <div class="feature-desc">Monitor all assets in real-time</div>
                        </div>
                    </div>
                    <div class="feature-item">
                        <span class="feature-icon">&#128203;</span>
                        <div>
                            <div class="feature-title">Request Management</div>
                            <div class="feature-desc">Streamlined workflow from request to resolution</div>
                        </div>
                    </div>
                    <div class="feature-item">
                        <span class="feature-icon">&#128101;</span>
                        <div>
                            <div class="feature-title">Team Coordination</div>
                            <div class="feature-desc">Assign and track technician tasks</div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Right sign-in panel -->
            <div class="login-right">
                <div class="login-form-wrap">
                    <h2>Sign in</h2>
                    <p class="form-subtitle">Access your maintenance dashboard</p>

                    <asp:ValidationSummary ID="valSummary" runat="server" CssClass="validation-summary" DisplayMode="BulletList" HeaderText="Please fix the following:" ValidationGroup="LoginGroup" />
                    <asp:Label ID="lblLoginError" runat="server" CssClass="validation-summary" Visible="false" />

                    <span class="role-tabs-label">Sign in as</span>
                    <asp:RadioButtonList ID="rblRole" runat="server" CssClass="role-tabs" RepeatDirection="Horizontal" RepeatLayout="Table">
                        <asp:ListItem Text="Administrator" Value="Admin" Selected="True" />
                        <asp:ListItem Text="Technician" Value="Technician" />
                        <asp:ListItem Text="End User" Value="User" />
                    </asp:RadioButtonList>

                    <div class="gg-form-group">
                        <label for="txtEmail">Email address</label>
                        <asp:TextBox ID="txtEmail" runat="server" CssClass="gg-input" TextMode="Email" placeholder="you@gearguru.in" />
                        <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail"
                            CssClass="field-error" Display="Dynamic" ErrorMessage="Email is required." ValidationGroup="LoginGroup" />
                        <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail"
                            CssClass="field-error" Display="Dynamic" ErrorMessage="Enter a valid email address."
                            ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$" ValidationGroup="LoginGroup" />
                    </div>

                    <div class="gg-form-group">
                        <label for="txtPassword">Password</label>
                        <asp:TextBox ID="txtPassword" runat="server" CssClass="gg-input" TextMode="Password" placeholder="••••••••" />
                        <asp:RequiredFieldValidator ID="rfvPassword" runat="server" ControlToValidate="txtPassword"
                            CssClass="field-error" Display="Dynamic" ErrorMessage="Password is required." ValidationGroup="LoginGroup" />
                    </div>

                    <div class="login-options-row">
                        <span class="remember-me">
                            <asp:CheckBox ID="chkRememberMe" runat="server" />
                            <label for="chkRememberMe">Remember me</label>
                        </span>
                        <a href="#">Forgot password?</a>
                    </div>

                    <asp:Button ID="btnLogin" runat="server" Text="Sign in to GearGuru" CssClass="btn btn-primary" style="width:100%; justify-content:center; padding:11px;"
                        ValidationGroup="LoginGroup" OnClick="btnLogin_Click" />

                    <p style="margin-top:20px; font-size:12px; color:var(--slate-400); text-align:center;">
                        Demo accounts (password: <strong>GearGuru@123</strong>)<br />
                        admin@gearguru.in &middot; om.tech@gearguru.in &middot; priya.user@gearguru.in
                    </p>
                </div>
            </div>

        </div>
    </form>
</body>
</html>
