<%@ Page Title="Dashboard" Language="C#" MasterPageFile="~/User/User.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="User_Dashboard" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:18px;">
        <div>
            <h2 style="margin:0;">Welcome, <asp:Literal ID="litFirstName" runat="server" /></h2>
            <p style="color:#64748B; margin:4px 0 0 0;">Track the status of the equipment issues you've reported.</p>
        </div>
        <a href="~/User/MyRequests.aspx?new=1" runat="server" class="btn btn-primary">+ New Request</a>
    </div>

    <div style="display:grid; grid-template-columns:repeat(4,1fr); gap:16px; margin-bottom:24px;">
        <div class="gg-stat-card"><div class="stat-icon" style="background:var(--violet-50); color:var(--violet-600);">&#128203;</div><div class="stat-value"><asp:Literal ID="litTotal" runat="server" /></div><div class="stat-label">Total Requests</div></div>
        <div class="gg-stat-card"><div class="stat-icon" style="background:var(--amber-50); color:var(--amber-600);">&#8987;</div><div class="stat-value"><asp:Literal ID="litPending" runat="server" /></div><div class="stat-label">Pending</div></div>
        <div class="gg-stat-card"><div class="stat-icon" style="background:var(--blue-50); color:var(--blue-600);">&#128295;</div><div class="stat-value"><asp:Literal ID="litInProgress" runat="server" /></div><div class="stat-label">In Progress</div></div>
        <div class="gg-stat-card"><div class="stat-icon" style="background:var(--green-50); color:var(--green-600);">&#9989;</div><div class="stat-value"><asp:Literal ID="litCompleted" runat="server" /></div><div class="stat-label">Completed</div></div>
    </div>

    <div class="gg-card">
        <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:12px;">
            <h3 style="margin:0;">Recent Requests</h3>
            <a href="~/User/MyRequests.aspx" runat="server" class="btn btn-outline btn-sm">View all</a>
        </div>
        <table class="gg-table">
            <thead><tr><th>Code</th><th>Title</th><th>Equipment</th><th>Priority</th><th>Status</th><th>Date</th></tr></thead>
            <tbody>
                <asp:Repeater ID="rptRecent" runat="server">
                    <ItemTemplate>
                        <tr>
                            <td><a href='<%# "RequestDetails.aspx?id=" + Eval("RequestId") %>'><%# Eval("RequestCode") %></a></td>
                            <td><strong><%# Eval("Title") %></strong></td>
                            <td><%# Eval("EquipmentName") %></td>
                            <td><span class="badge <%# GetCss(Eval("Priority")) %>"><span class="dot <%# GetDot(Eval("Priority")) %>"></span><%# Eval("Priority") %></span></td>
                            <td><span class="badge <%# GetCss(Eval("Status")) %>"><span class="dot <%# GetDot(Eval("Status")) %>"></span><%# Eval("Status") %></span></td>
                            <td><%# Eval("CreatedAt", "{0:dd MMM yyyy}") %></td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </tbody>
        </table>
        <asp:Label ID="lblEmpty" runat="server" Text="You haven't submitted any requests yet." Visible="false" style="display:block; padding:20px; text-align:center; color:#94A3B8;" />
    </div>

</asp:Content>
