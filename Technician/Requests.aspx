<%@ Page Title="All Requests" Language="C#" MasterPageFile="~/Technician/Technician.Master" AutoEventWireup="true" CodeBehind="Requests.aspx.cs" Inherits="Technician_Requests" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h2 style="margin:0 0 4px 0;">All Requests</h2>
    <p style="color:#64748B; margin:0 0 20px 0;">Organization-wide visibility into maintenance requests.</p>

    <div class="gg-card" style="margin-bottom:16px;">
        <div style="display:grid; grid-template-columns:2fr 1fr auto; gap:12px; align-items:end;">
            <div class="gg-form-group" style="margin-bottom:0;">
                <label>Search</label>
                <asp:TextBox ID="txtSearch" runat="server" CssClass="gg-input" placeholder="Search title, code or equipment..." />
            </div>
            <div class="gg-form-group" style="margin-bottom:0;">
                <label>Status</label>
                <asp:DropDownList ID="ddlStatus" runat="server" CssClass="gg-select">
                    <asp:ListItem Text="All Statuses" Value="All" />
                    <asp:ListItem Text="Pending" Value="Pending" />
                    <asp:ListItem Text="Assigned" Value="Assigned" />
                    <asp:ListItem Text="In Progress" Value="In Progress" />
                    <asp:ListItem Text="Completed" Value="Completed" />
                    <asp:ListItem Text="Rejected" Value="Rejected" />
                </asp:DropDownList>
            </div>
            <asp:Button ID="btnFilter" runat="server" Text="Apply" CssClass="btn btn-outline" OnClick="btnFilter_Click" />
        </div>
    </div>

    <div class="gg-card">
        <table class="gg-table">
            <thead><tr><th>Code</th><th>Title</th><th>Equipment</th><th>Priority</th><th>Status</th><th>Assigned To</th><th></th></tr></thead>
            <tbody>
                <asp:Repeater ID="rptRequests" runat="server">
                    <ItemTemplate>
                        <tr>
                            <td><%# Eval("RequestCode") %></td>
                            <td><strong><%# Eval("Title") %></strong></td>
                            <td><%# Eval("EquipmentName") %></td>
                            <td><span class="badge <%# GetCss(Eval("Priority")) %>"><span class="dot <%# GetDot(Eval("Priority")) %>"></span><%# Eval("Priority") %></span></td>
                            <td><span class="badge <%# GetCss(Eval("Status")) %>"><span class="dot <%# GetDot(Eval("Status")) %>"></span><%# Eval("Status") %></span></td>
                            <td><%# Eval("AssignedToName") ?? "Unassigned" %></td>
                            <td><a href='<%# "RequestDetails.aspx?id=" + Eval("RequestId") %>' class="btn btn-outline btn-sm">View</a></td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </tbody>
        </table>
        <asp:Label ID="lblEmpty" runat="server" Text="No requests match the selected filters." Visible="false" style="display:block; padding:20px; text-align:center; color:#94A3B8;" />
    </div>

</asp:Content>
