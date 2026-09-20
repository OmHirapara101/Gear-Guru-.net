<%@ Page Title="Update Status" Language="C#" MasterPageFile="~/Technician/Technician.Master" AutoEventWireup="true" CodeBehind="UpdateStatus.aspx.cs" Inherits="Technician_UpdateStatus" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h2 style="margin:0 0 4px 0;">Update Status</h2>
    <p style="color:#64748B; margin:0 0 20px 0;">Request <asp:Literal ID="litCode" runat="server" /> &mdash; <asp:Literal ID="litTitle" runat="server" /></p>

    <asp:Label ID="lblError" runat="server" CssClass="validation-summary" Visible="false" />

    <div class="gg-card" style="max-width:520px;">
        <p>Current status:
            <span class="badge" id="spanCurrentStatus" runat="server"><span class="dot" id="dotCurrentStatus" runat="server"></span><asp:Literal ID="litCurrentStatus" runat="server" /></span>
        </p>

        <div class="gg-form-group">
            <label>New Status *</label>
            <asp:DropDownList ID="ddlNewStatus" runat="server" CssClass="gg-select">
                <asp:ListItem Text="Assigned" Value="Assigned" />
                <asp:ListItem Text="In Progress" Value="In Progress" />
                <asp:ListItem Text="Completed" Value="Completed" />
            </asp:DropDownList>
        </div>

        <div class="gg-form-group">
            <label>Work Note *</label>
            <asp:TextBox ID="txtNote" runat="server" CssClass="gg-textarea" TextMode="MultiLine" Rows="3" placeholder="Describe the work performed..." />
            <asp:RequiredFieldValidator ID="rfvNote" runat="server" ControlToValidate="txtNote" CssClass="field-error" Display="Dynamic" ErrorMessage="Please describe the work performed." ValidationGroup="StatusGroup" />
        </div>

        <div style="display:flex; gap:10px;">
            <asp:Button ID="btnUpdate" runat="server" Text="Update Status" CssClass="btn btn-primary" ValidationGroup="StatusGroup" OnClick="btnUpdate_Click" />
            <a runat="server" id="lnkCancel" class="btn btn-outline">Cancel</a>
        </div>
    </div>

</asp:Content>
