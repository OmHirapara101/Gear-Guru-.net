<%@ Page Title="Equipment Form" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="EquipmentForm.aspx.cs" Inherits="Admin_EquipmentForm" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h2 style="margin:0 0 4px 0;"><asp:Literal ID="litFormTitle" runat="server">Add Equipment</asp:Literal></h2>
    <p style="color:#64748B; margin:0 0 20px 0;">Record all details for this asset.</p>

    <asp:ValidationSummary ID="valSummary" runat="server" CssClass="validation-summary" DisplayMode="BulletList" HeaderText="Please fix the following:" />
    <asp:Label ID="lblError" runat="server" CssClass="validation-summary" Visible="false" />

    <asp:HiddenField ID="hdnEquipmentId" runat="server" Value="0" />

    <div class="gg-card">
        <div style="display:grid; grid-template-columns:1fr 1fr; gap:16px;">

            <div class="gg-form-group">
                <label>Equipment Name *</label>
                <asp:TextBox ID="txtName" runat="server" CssClass="gg-input" />
                <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtName" CssClass="field-error" Display="Dynamic" ErrorMessage="Equipment name is required." ValidationGroup="EqGroup" />
            </div>

            <div class="gg-form-group">
                <label>Category *</label>
                <asp:DropDownList ID="ddlCategory" runat="server" CssClass="gg-select">
                    <asp:ListItem Text="HVAC" Value="HVAC" />
                    <asp:ListItem Text="Electrical" Value="Electrical" />
                    <asp:ListItem Text="Mechanical" Value="Mechanical" />
                    <asp:ListItem Text="IT Equipment" Value="IT Equipment" />
                    <asp:ListItem Text="Plumbing" Value="Plumbing" />
                    <asp:ListItem Text="Safety Equipment" Value="Safety Equipment" />
                </asp:DropDownList>
            </div>

            <div class="gg-form-group">
                <label>Location *</label>
                <asp:TextBox ID="txtLocation" runat="server" CssClass="gg-input" placeholder="e.g. Building A - Floor 2" />
                <asp:RequiredFieldValidator ID="rfvLocation" runat="server" ControlToValidate="txtLocation" CssClass="field-error" Display="Dynamic" ErrorMessage="Location is required." ValidationGroup="EqGroup" />
            </div>

            <div class="gg-form-group">
                <label>Status *</label>
                <asp:DropDownList ID="ddlStatus" runat="server" CssClass="gg-select">
                    <asp:ListItem Text="Active" Value="Active" />
                    <asp:ListItem Text="Under Maintenance" Value="Under Maintenance" />
                    <asp:ListItem Text="Inactive" Value="Inactive" />
                </asp:DropDownList>
            </div>

            <div class="gg-form-group">
                <label>Serial Number</label>
                <asp:TextBox ID="txtSerialNumber" runat="server" CssClass="gg-input" />
            </div>

            <div class="gg-form-group">
                <label>Manufacturer</label>
                <asp:TextBox ID="txtManufacturer" runat="server" CssClass="gg-input" />
            </div>

            <div class="gg-form-group">
                <label>Model</label>
                <asp:TextBox ID="txtModel" runat="server" CssClass="gg-input" />
            </div>

            <div class="gg-form-group">
                <label>Assign To Technician</label>
                <asp:DropDownList ID="ddlAssignedTo" runat="server" CssClass="gg-select">
                    <asp:ListItem Text="-- Unassigned --" Value="" />
                </asp:DropDownList>
            </div>

            <div class="gg-form-group">
                <label>Purchase Date</label>
                <asp:TextBox ID="txtPurchaseDate" runat="server" CssClass="gg-input" TextMode="Date" />
            </div>

            <div class="gg-form-group">
                <label>Warranty Expiry</label>
                <asp:TextBox ID="txtWarrantyExpiry" runat="server" CssClass="gg-input" TextMode="Date" />
                <asp:CompareValidator ID="cvWarranty" runat="server" ControlToValidate="txtWarrantyExpiry" ControlToCompare="txtPurchaseDate"
                    Type="Date" Operator="GreaterThanEqual" CssClass="field-error" Display="Dynamic"
                    ErrorMessage="Warranty expiry cannot be before the purchase date." ValidationGroup="EqGroup" />
            </div>

            <div class="gg-form-group" style="grid-column:1 / -1;">
                <label>Notes</label>
                <asp:TextBox ID="txtNotes" runat="server" CssClass="gg-textarea" TextMode="MultiLine" Rows="4" />
            </div>

        </div>

        <div style="margin-top:8px; display:flex; gap:10px;">
            <asp:Button ID="btnSave" runat="server" Text="Save Equipment" CssClass="btn btn-primary" ValidationGroup="EqGroup" OnClick="btnSave_Click" />
            <a href="~/Admin/Equipment.aspx" runat="server" class="btn btn-outline">Cancel</a>
        </div>
    </div>

</asp:Content>
