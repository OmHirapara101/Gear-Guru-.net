<%@ Page Title="Dashboard" Language="C#" MasterPageFile="~/Technician/Technician.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="Technician_Dashboard" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h2 style="margin:0 0 4px 0;">Welcome back, <asp:Literal ID="litFirstName" runat="server" /></h2>
    <p style="color:#64748B; margin:0 0 20px 0;">Here's what's on your plate today.</p>

    <div style="display:grid; grid-template-columns:repeat(3,1fr); gap:16px; margin-bottom:24px;">
        <div class="gg-stat-card"><div class="stat-icon" style="background:var(--blue-50); color:var(--blue-600);">&#128203;</div><div class="stat-value"><asp:Literal ID="litTotalAssigned" runat="server" /></div><div class="stat-label">Total Assigned</div></div>
        <div class="gg-stat-card"><div class="stat-icon" style="background:var(--amber-50); color:var(--amber-600);">&#9203;</div><div class="stat-value"><asp:Literal ID="litActiveTasks" runat="server" /></div><div class="stat-label">Active Tasks</div></div>
        <div class="gg-stat-card"><div class="stat-icon" style="background:var(--green-50); color:var(--green-600);">&#9989;</div><div class="stat-value"><asp:Literal ID="litCompleted" runat="server" /></div><div class="stat-label">Completed</div></div>
    </div>

    <div class="gg-card">
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
            <h3 style="margin:0;">My Active Tasks</h3>
            <a href="~/Technician/MyTasks.aspx" runat="server" class="btn btn-outline btn-sm">View all</a>
        </div>
        <table class="gg-table">
            <thead><tr><th>Code</th><th>Title</th><th>Equipment</th><th>Priority</th><th>Status</th><th></th></tr></thead>
            <tbody>
                <asp:Repeater ID="rptActiveTasks" runat="server">
                    <ItemTemplate>
                        <tr>
                            <td><%# Eval("RequestCode") %></td>
                            <td><strong><%# Eval("Title") %></strong></td>
                            <td><%# Eval("EquipmentName") %></td>
                            <td><span class="badge <%# GetCss(Eval("Priority")) %>"><span class="dot <%# GetDot(Eval("Priority")) %>"></span><%# Eval("Priority") %></span></td>
                            <td><span class="badge <%# GetCss(Eval("Status")) %>"><span class="dot <%# GetDot(Eval("Status")) %>"></span><%# Eval("Status") %></span></td>
                            <td><a href='<%# "RequestDetails.aspx?id=" + Eval("RequestId") %>' class="btn btn-outline btn-sm">View</a></td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </tbody>
        </table>
        <asp:Label ID="lblEmpty" runat="server" Text="No active tasks right now." Visible="false" style="display:block; padding:20px; text-align:center; color:#94A3B8;" />
    </div>

</asp:Content>
