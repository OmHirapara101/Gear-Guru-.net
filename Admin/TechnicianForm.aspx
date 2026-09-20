<%@ Page Title="Technician Form" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="TechnicianForm.aspx.cs" Inherits="Admin_TechnicianForm" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h2 style="margin:0 0 4px 0;"><asp:Literal ID="litFormTitle" runat="server">Add Technician</asp:Literal></h2>
    <p style="color:var(--slate-500); margin:0 0 20px 0;">Register a technician account and their specialization.</p>

    <asp:ValidationSummary ID="valSummary" runat="server" CssClass="validation-summary" DisplayMode="BulletList" HeaderText="Please fix the following:" ValidationGroup="TechGroup" />
    <asp:Label ID="lblError" runat="server" CssClass="validation-summary" Visible="false" />
    <asp:Label ID="lblInfo" runat="server" CssClass="validation-summary" style="background:var(--blue-50); border-color:var(--blue-100); color:var(--blue-700);" Visible="false" />

    <asp:HiddenField ID="hdnUserId" runat="server" Value="0" />

    <div class="gg-card" style="max-width:640px;">
        <div style="display:grid; grid-template-columns:1fr 1fr; gap:16px;">
            <div class="gg-form-group">
                <label>Full Name *</label>
                <asp:TextBox ID="txtFullName" runat="server" CssClass="gg-input" />
                <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtFullName" CssClass="field-error" Display="Dynamic" ErrorMessage="Full name is required." ValidationGroup="TechGroup" />
            </div>
            <div class="gg-form-group">
                <label>Email *</label>
                <asp:TextBox ID="txtEmail" runat="server" CssClass="gg-input" TextMode="Email" />
                <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail" CssClass="field-error" Display="Dynamic" ErrorMessage="Email is required." ValidationGroup="TechGroup" />
                <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail" CssClass="field-error" Display="Dynamic"
                    ErrorMessage="Enter a valid email address." ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$" ValidationGroup="TechGroup" />
            </div>
            <div class="gg-form-group">
                <label>Phone</label>
                <asp:TextBox ID="txtPhone" runat="server" CssClass="gg-input" />
            </div>
            <div class="gg-form-group">
                <label>Employee Code</label>
                <asp:TextBox ID="txtEmployeeCode" runat="server" CssClass="gg-input" placeholder="e.g. T007" />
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
        </div>

        <div style="margin-top:8px; display:flex; gap:10px;">
            <asp:Button ID="btnSave" runat="server" Text="Save Technician" CssClass="btn btn-primary" ValidationGroup="TechGroup" OnClick="btnSave_Click" />
            <a href="~/Admin/Teams.aspx" runat="server" class="btn btn-outline">Cancel</a>
        </div>
    </div>

</asp:Content>
