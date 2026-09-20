<%@ Page Title="Maintenance Requests" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Requests.aspx.cs" Inherits="Admin_Requests" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:18px;">
        <div>
            <h2 style="margin:0;">Maintenance Requests</h2>
            <p style="color:var(--slate-500); margin:4px 0 0 0;"><asp:Literal ID="litTotalCount" runat="server" /> total requests</p>
        </div>
        <asp:Button ID="btnShowNew" runat="server" Text="+ New Request" CssClass="btn btn-primary" CausesValidation="false" OnClick="btnShowNew_Click" />
    </div>

    <!-- New Request panel (Admin can also raise a request), toggled server-side -->
    <asp:Panel ID="pnlNewRequest" runat="server" CssClass="gg-card" style="margin-bottom:18px;" Visible="false">
        <h3 style="margin-top:0;">Submit a New Maintenance Request</h3>
        <asp:ValidationSummary ID="valNewReq" runat="server" CssClass="validation-summary" DisplayMode="BulletList" ValidationGroup="NewReqGroup" />
        <div style="display:grid; grid-template-columns:1fr 1fr; gap:16px;">
            <div class="gg-form-group" style="grid-column:1 / -1;">
                <label>Title *</label>
                <asp:TextBox ID="txtNewTitle" runat="server" CssClass="gg-input" />
                <asp:RequiredFieldValidator ID="rfvNewTitle" runat="server" ControlToValidate="txtNewTitle" CssClass="field-error" Display="Dynamic" ErrorMessage="Title is required." ValidationGroup="NewReqGroup" />
            </div>
            <div class="gg-form-group">
                <label>Equipment *</label>
                <asp:DropDownList ID="ddlNewEquipment" runat="server" CssClass="gg-select" />
                <asp:RequiredFieldValidator ID="rfvNewEquip" runat="server" ControlToValidate="ddlNewEquipment" InitialValue="" CssClass="field-error" Display="Dynamic" ErrorMessage="Select equipment." ValidationGroup="NewReqGroup" />
            </div>
            <div class="gg-form-group">
                <label>Priority *</label>
                <asp:DropDownList ID="ddlNewPriority" runat="server" CssClass="gg-select">
                    <asp:ListItem Text="Low" Value="Low" /><asp:ListItem Text="Medium" Value="Medium" Selected="True" />
                    <asp:ListItem Text="High" Value="High" /><asp:ListItem Text="Critical" Value="Critical" />
                </asp:DropDownList>
            </div>
            <div class="gg-form-group" style="grid-column:1 / -1;">
                <label>Description *</label>
                <asp:TextBox ID="txtNewDescription" runat="server" CssClass="gg-textarea" TextMode="MultiLine" Rows="3" />
                <asp:RequiredFieldValidator ID="rfvNewDesc" runat="server" ControlToValidate="txtNewDescription" CssClass="field-error" Display="Dynamic" ErrorMessage="Description is required." ValidationGroup="NewReqGroup" />
            </div>
        </div>
        <div style="display:flex; gap:10px;">
            <asp:Button ID="btnSubmitNew" runat="server" Text="Submit Request" CssClass="btn btn-primary" ValidationGroup="NewReqGroup" OnClick="btnSubmitNew_Click" />
            <asp:Button ID="btnCancelNew" runat="server" Text="Cancel" CssClass="btn btn-outline" CausesValidation="false" OnClick="btnCancelNew_Click" />
        </div>
    </asp:Panel>

    <!-- Status tabs -->
    <div style="display:flex; gap:8px; margin-bottom:16px; flex-wrap:wrap;">
        <asp:Repeater ID="rptStatusTabs" runat="server" OnItemCommand="rptStatusTabs_ItemCommand">
            <ItemTemplate>
                <asp:LinkButton runat="server" CommandName="SelectStatus" CommandArgument='<%# Eval("Value") %>'
                    CssClass='<%# "status-tab" + (Eval("Value").ToString() == CurrentStatus ? " active" : "") %>'>
                    <%# Eval("Label") %> (<%# Eval("Count") %>)
                </asp:LinkButton>
            </ItemTemplate>
        </asp:Repeater>
    </div>

    <div class="gg-card" style="margin-bottom:16px;">
        <div style="display:grid; grid-template-columns:2fr 1fr auto auto; gap:12px; align-items:end;">
            <div class="gg-form-group" style="margin-bottom:0;">
                <label>Search</label>
                <asp:TextBox ID="txtSearch" runat="server" CssClass="gg-input" placeholder="Search by ID, title, equipment..." />
            </div>
            <div class="gg-form-group" style="margin-bottom:0;">
                <label>Priority</label>
                <asp:DropDownList ID="ddlPriority" runat="server" CssClass="gg-select">
                    <asp:ListItem Text="All Priorities" Value="All" />
                    <asp:ListItem Text="Low" Value="Low" /><asp:ListItem Text="Medium" Value="Medium" />
                    <asp:ListItem Text="High" Value="High" /><asp:ListItem Text="Critical" Value="Critical" />
                </asp:DropDownList>
            </div>
            <asp:Button ID="btnFilter" runat="server" Text="Apply" CssClass="btn btn-outline" OnClick="btnFilter_Click" />
            <asp:Button ID="btnClearFilters" runat="server" Text="Clear filters" CssClass="btn btn-outline" CausesValidation="false" OnClick="btnClearFilters_Click" />
        </div>
    </div>

    <!-- Bulk assign panel -->
    <asp:Panel ID="pnlBulkAssign" runat="server" CssClass="gg-card" style="margin-bottom:16px;" Visible="false">
        <div style="display:flex; gap:12px; align-items:end;">
            <div class="gg-form-group" style="margin-bottom:0; flex:1;">
                <label>Assign selected requests to</label>
                <asp:DropDownList ID="ddlBulkTechnician" runat="server" CssClass="gg-select" />
            </div>
            <asp:Button ID="btnConfirmBulkAssign" runat="server" Text="Assign Selected" CssClass="btn btn-primary" CausesValidation="false" OnClick="btnConfirmBulkAssign_Click" />
            <asp:Button ID="btnCancelBulk" runat="server" Text="Cancel" CssClass="btn btn-outline" CausesValidation="false" OnClick="btnCancelBulk_Click" />
        </div>
        <asp:Label ID="lblBulkMessage" runat="server" CssClass="validation-summary" style="margin-top:12px;" Visible="false" />
    </asp:Panel>

    <div style="text-align:right; margin-bottom:8px;">
        <asp:Button ID="btnBulkAssign" runat="server" Text="Bulk Assign" CssClass="btn btn-outline" CausesValidation="false" OnClick="btnBulkAssign_Click" />
    </div>

    <div class="gg-card" style="padding:0;">
        <table class="gg-table">
            <thead><tr><th></th><th>Request ID</th><th>Title</th><th>Equipment</th><th>Priority</th><th>Status</th><th>Assigned To</th><th>Created</th><th>Actions</th></tr></thead>
            <tbody>
                <asp:Repeater ID="rptRequests" runat="server">
                    <ItemTemplate>
                        <tr>
                            <td><asp:CheckBox ID="chkSelect" runat="server" /><asp:HiddenField ID="hdnRequestId" runat="server" Value='<%# Eval("RequestId") %>' /></td>
                            <td><a href='<%# "RequestDetails.aspx?id=" + Eval("RequestId") %>'><%# Eval("RequestCode") %></a></td>
                            <td><strong><%# Eval("Title") %></strong></td>
                            <td><%# Eval("EquipmentName") %></td>
                            <td><span class="badge <%# GetCss(Eval("Priority")) %>"><span class="dot <%# GetDot(Eval("Priority")) %>"></span><%# Eval("Priority") %></span></td>
                            <td><span class="badge <%# GetCss(Eval("Status")) %>"><span class="dot <%# GetDot(Eval("Status")) %>"></span><%# Eval("Status") %></span></td>
                            <td><%# Eval("AssignedToName") ?? "Unassigned" %></td>
                            <td><%# Eval("CreatedAt", "{0:yyyy-MM-dd}") %></td>
                            <td style="white-space:nowrap;">
                                <a href='<%# "RequestDetails.aspx?id=" + Eval("RequestId") %>' class="btn btn-outline btn-sm">View</a>
                                <a href='<%# "UpdateStatus.aspx?id=" + Eval("RequestId") %>' class="btn btn-outline btn-sm">Status</a>
                            </td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </tbody>
        </table>
        <asp:Label ID="lblEmpty" runat="server" Text="No requests match the selected filters." Visible="false" style="display:block; padding:20px; text-align:center; color:var(--slate-400);" />
    </div>

</asp:Content>
