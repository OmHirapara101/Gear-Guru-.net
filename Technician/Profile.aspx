<%@ Page Title="My Profile" Language="C#" MasterPageFile="~/Technician/Technician.Master" AutoEventWireup="true" CodeBehind="Profile.aspx.cs" Inherits="Technician_Profile" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h2 style="margin:0 0 4px 0;">My Profile</h2>
    <p style="color:#64748B; margin:0 0 20px 0;">Update your details, specialization and availability.</p>

    <asp:Label ID="lblSaved" runat="server" CssClass="validation-summary" style="background:#F0FDF4; border-color:#86EFAC; color:#15803D;" Visible="false" Text="Profile updated." />
    <asp:Label ID="lblError" runat="server" CssClass="validation-summary" Visible="false" />

    <div class="gg-card" style="max-width:600px; margin-bottom:16px;">
        <h3 style="margin-top:0;">Personal &amp; Work Details</h3>
        <div class="gg-form-group">
            <label>Full Name *</label>
            <asp:TextBox ID="txtFullName" runat="server" CssClass="gg-input" />
            <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtFullName" CssClass="field-error" Display="Dynamic" ErrorMessage="Full name is required." ValidationGroup="ProfileGroup" />
        </div>
        <div class="gg-form-group">
            <label>Email *</label>
            <asp:TextBox ID="txtEmail" runat="server" CssClass="gg-input" TextMode="Email" />
            <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail" CssClass="field-error" Display="Dynamic" ErrorMessage="Email is required." ValidationGroup="ProfileGroup" />
        </div>
        <div class="gg-form-group">
            <label>Phone</label>
            <asp:TextBox ID="txtPhone" runat="server" CssClass="gg-input" />
        </div>
        <div class="gg-form-group">
            <label>Specialization</label>
            <asp:DropDownList ID="ddlSpecialization" runat="server" CssClass="gg-select">
                <asp:ListItem Text="Electrical Systems" Value="Electrical Systems" />
                <asp:ListItem Text="Mechanical Systems" Value="Mechanical Systems" />
                <asp:ListItem Text="HVAC Systems" Value="HVAC Systems" />
                <asp:ListItem Text="IT &amp; Networking" Value="IT & Networking" />
                <asp:ListItem Text="Plumbing" Value="Plumbing" />
                <asp:ListItem Text="General Maintenance" Value="General Maintenance" />
            </asp:DropDownList>
        </div>
        <div class="gg-form-group">
            <label>Availability</label>
            <asp:DropDownList ID="ddlAvailability" runat="server" CssClass="gg-select">
                <asp:ListItem Text="Available" Value="Available" />
                <asp:ListItem Text="On Task" Value="On Task" />
                <asp:ListItem Text="Off Duty" Value="Off Duty" />
            </asp:DropDownList>
        </div>
        <div class="gg-form-group">
            <label>Bio</label>
            <asp:TextBox ID="txtBio" runat="server" CssClass="gg-textarea" TextMode="MultiLine" Rows="3" />
        </div>
        <asp:Button ID="btnSaveProfile" runat="server" Text="Save Profile" CssClass="btn btn-primary" ValidationGroup="ProfileGroup" OnClick="btnSaveProfile_Click" />
    </div>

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
        <asp:Button ID="btnChangePassword" runat="server" Text="Change Password" CssClass="btn btn-outline" ValidationGroup="PasswordGroup" OnClick="btnChangePassword_Click" />
    </div>

</asp:Content>
