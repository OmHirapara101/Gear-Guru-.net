<%@ Page Title="My Requests" Language="C#" MasterPageFile="~/User/User.Master" AutoEventWireup="true" CodeBehind="MyRequests.aspx.cs" Inherits="User_MyRequests" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:18px;">
        <div>
            <h2 style="margin:0;">My Requests</h2>
            <p style="color:#64748B; margin:4px 0 0 0;">Every maintenance request you've submitted.</p>
        </div>
        <asp:Button ID="btnShowNew" runat="server" Text="+ New Request" CssClass="btn btn-primary" OnClick="btnShowNew_Click" CausesValidation="false" />
    </div>

    <!-- "New Request" panel - toggled server-side (Panel.Visible), no JS modal logic -->
    <asp:Panel ID="pnlNewRequest" runat="server" CssClass="gg-card" style="margin-bottom:20px;" Visible="false">
        <h3 style="margin-top:0;">Submit a New Maintenance Request</h3>

        <asp:ValidationSummary ID="valSummary" runat="server" CssClass="validation-summary" DisplayMode="BulletList" ValidationGroup="NewRequestGroup" />
        <asp:Label ID="lblError" runat="server" CssClass="validation-summary" Visible="false" />

        <div style="display:grid; grid-template-columns:1fr 1fr; gap:16px;">
            <div class="gg-form-group" style="grid-column:1 / -1;">
                <label>Title / Issue Summary *</label>
                <asp:TextBox ID="txtTitle" runat="server" CssClass="gg-input" placeholder="e.g. AC unit making loud noise" />
                <asp:RequiredFieldValidator ID="rfvTitle" runat="server" ControlToValidate="txtTitle" CssClass="field-error" Display="Dynamic" ErrorMessage="Title is required." ValidationGroup="NewRequestGroup" />
            </div>

            <div class="gg-form-group">
                <label>Equipment *</label>
                <asp:DropDownList ID="ddlEquipment" runat="server" CssClass="gg-select" />
                <asp:RequiredFieldValidator ID="rfvEquipment" runat="server" ControlToValidate="ddlEquipment" InitialValue=""
                    CssClass="field-error" Display="Dynamic" ErrorMessage="Please select the equipment." ValidationGroup="NewRequestGroup" />
            </div>

            <div class="gg-form-group">
                <label>Priority *</label>
                <asp:DropDownList ID="ddlPriority" runat="server" CssClass="gg-select">
                    <asp:ListItem Text="Low" Value="Low" />
                    <asp:ListItem Text="Medium" Value="Medium" Selected="True" />
                    <asp:ListItem Text="High" Value="High" />
                    <asp:ListItem Text="Critical" Value="Critical" />
                </asp:DropDownList>
            </div>

            <div class="gg-form-group" style="grid-column:1 / -1;">
                <label>Location</label>
                <asp:TextBox ID="txtLocation" runat="server" CssClass="gg-input" placeholder="e.g. Building A - Floor 2" />
            </div>

            <div class="gg-form-group" style="grid-column:1 / -1;">
                <label>Description *</label>
                <asp:TextBox ID="txtDescription" runat="server" CssClass="gg-textarea" TextMode="MultiLine" Rows="4" placeholder="Describe the issue in detail..." />
                <asp:RequiredFieldValidator ID="rfvDescription" runat="server" ControlToValidate="txtDescription" CssClass="field-error" Display="Dynamic" ErrorMessage="Please describe the issue." ValidationGroup="NewRequestGroup" />
            </div>
        </div>

        <div style="display:flex; gap:10px;">
            <asp:Button ID="btnSubmit" runat="server" Text="Submit Request" CssClass="btn btn-primary" ValidationGroup="NewRequestGroup" OnClick="btnSubmit_Click" />
            <asp:Button ID="btnCancelNew" runat="server" Text="Cancel" CssClass="btn btn-outline" CausesValidation="false" OnClick="btnCancelNew_Click" />
        </div>
    </asp:Panel>

    <div class="gg-card" style="margin-bottom:16px;">
        <div style="display:grid; grid-template-columns:1fr auto; gap:12px; align-items:end;">
            <div class="gg-form-group" style="margin-bottom:0;">
                <label>Status</label>
                <asp:DropDownList ID="ddlFilterStatus" runat="server" CssClass="gg-select">
                    <asp:ListItem Text="All Statuses" Value="All" />
                    <asp:ListItem Text="Pending" Value="Pending" />
                    <asp:ListItem Text="Assigned" Value="Assigned" />
                    <asp:ListItem Text="In Progress" Value="In Progress" />
                    <asp:ListItem Text="Completed" Value="Completed" />
                    <asp:ListItem Text="Rejected" Value="Rejected" />
                </asp:DropDownList>
            </div>
            <asp:Button ID="btnFilter" runat="server" Text="Apply" CssClass="btn btn-outline" OnClick="btnFilter_Click" CausesValidation="false" />
        </div>
    </div>

    <div class="gg-card">
        <table class="gg-table">
            <thead><tr><th>Code</th><th>Title</th><th>Equipment</th><th>Priority</th><th>Status</th><th>Submitted</th><th></th></tr></thead>
            <tbody>
                <asp:Repeater ID="rptRequests" runat="server">
                    <ItemTemplate>
                        <tr>
                            <td><%# Eval("RequestCode") %></td>
                            <td><strong><%# Eval("Title") %></strong></td>
                            <td><%# Eval("EquipmentName") %></td>
                            <td><span class="badge <%# GetCss(Eval("Priority")) %>"><span class="dot <%# GetDot(Eval("Priority")) %>"></span><%# Eval("Priority") %></span></td>
                            <td><span class="badge <%# GetCss(Eval("Status")) %>"><span class="dot <%# GetDot(Eval("Status")) %>"></span><%# Eval("Status") %></span></td>
                            <td><%# Eval("CreatedAt", "{0:dd MMM yyyy}") %></td>
                            <td><a href='<%# "RequestDetails.aspx?id=" + Eval("RequestId") %>' class="btn btn-outline btn-sm">View</a></td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </tbody>
        </table>
        <asp:Label ID="lblEmpty" runat="server" Text="No requests found." Visible="false" style="display:block; padding:20px; text-align:center; color:#94A3B8;" />
    </div>

</asp:Content>
