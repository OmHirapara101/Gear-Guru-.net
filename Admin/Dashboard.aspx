<%@ Page Title="Dashboard" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Dashboard.aspx.cs" Inherits="Admin_Dashboard" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div style="display:grid; grid-template-columns:repeat(4,1fr); gap:16px; margin-bottom:24px;">
        <div class="gg-stat-card">
            <div style="display:flex; justify-content:space-between; align-items:flex-start;">
                <div class="stat-icon" style="background:var(--slate-100); color:var(--slate-700);">&#9881;</div>
                <span style="font-size:12px; color:var(--slate-400);"><asp:Literal ID="litMonthLabel1" runat="server" /></span>
            </div>
            <div class="stat-value" style="color:var(--blue-600);"><asp:Literal ID="litTotalEquipment" runat="server" /></div>
            <div class="stat-label">Total Equipment</div>
            <div class="stat-sub"><asp:Literal ID="litUnderMaintenanceSub" runat="server" /></div>
        </div>
        <div class="gg-stat-card">
            <div style="display:flex; justify-content:space-between; align-items:flex-start;">
                <div class="stat-icon" style="background:var(--amber-50); color:var(--amber-600);">&#128203;</div>
                <span style="font-size:12px; color:var(--slate-400);"><asp:Literal ID="litMonthLabel2" runat="server" /></span>
            </div>
            <div class="stat-value" style="color:var(--orange-600);"><asp:Literal ID="litOpenRequests" runat="server" /></div>
            <div class="stat-label">Open Requests</div>
            <div class="stat-sub"><asp:Literal ID="litCriticalOpenSub" runat="server" /></div>
        </div>
        <div class="gg-stat-card">
            <div style="display:flex; justify-content:space-between; align-items:flex-start;">
                <div class="stat-icon" style="background:var(--green-50); color:var(--green-600);">&#128100;</div>
                <span style="font-size:12px; color:var(--slate-400);"><asp:Literal ID="litMonthLabel3" runat="server" /></span>
            </div>
            <div class="stat-value" style="color:var(--green-600);"><asp:Literal ID="litActiveTech" runat="server" /></div>
            <div class="stat-label">Active Technicians</div>
            <div class="stat-sub"><asp:Literal ID="litOnTaskSub" runat="server" /></div>
        </div>
        <div class="gg-stat-card">
            <div style="display:flex; justify-content:space-between; align-items:flex-start;">
                <div class="stat-icon" style="background:var(--green-50); color:var(--green-600);">&#9989;</div>
                <span style="font-size:12px; color:var(--slate-400);"><asp:Literal ID="litMonthLabel4" runat="server" /></span>
            </div>
            <div class="stat-value" style="color:var(--violet-600);"><asp:Literal ID="litCompleted" runat="server" /></div>
            <div class="stat-label">Completed This Month</div>
            <div class="stat-sub">&nbsp;</div>
        </div>
    </div>

    <div style="display:grid; grid-template-columns:2fr 1fr; gap:16px; align-items:start;">
        <div class="gg-card">
            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:8px;">
                <h3 style="margin:0;">Recent Maintenance Requests</h3>
                <a href="~/Admin/Requests.aspx" runat="server">View all</a>
            </div>
            <table class="gg-table">
                <thead><tr><th>ID</th><th>Title</th><th>Priority</th><th>Status</th><th>Date</th></tr></thead>
                <tbody>
                    <asp:Repeater ID="rptRecentRequests" runat="server">
                        <ItemTemplate>
                            <tr>
                                <td><a href='<%# "RequestDetails.aspx?id=" + Eval("RequestId") %>'><%# Eval("RequestCode") %></a></td>
                                <td><%# Eval("Title") %></td>
                                <td><span class="badge <%# GetCss(Eval("Priority")) %>"><span class="dot <%# GetDot(Eval("Priority")) %>"></span><%# Eval("Priority") %></span></td>
                                <td><span class="badge <%# GetCss(Eval("Status")) %>"><span class="dot <%# GetDot(Eval("Status")) %>"></span><%# Eval("Status") %></span></td>
                                <td><%# Eval("CreatedAt", "{0:yyyy-MM-dd}") %></td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                </tbody>
            </table>
        </div>

        <div class="gg-card">
            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:8px;">
                <h3 style="margin:0;">Equipment Status</h3>
                <a href="~/Admin/Equipment.aspx" runat="server">Manage</a>
            </div>
            <asp:Repeater ID="rptEquipmentStatus" runat="server">
                <ItemTemplate>
                    <div style="padding:10px 0; border-bottom:1px solid var(--slate-50);">
                        <div style="display:flex; justify-content:space-between; align-items:center;">
                            <strong style="font-size:14px;"><%# Eval("Name") %></strong>
                            <span class="badge <%# GetCss(Eval("Status")) %>"><span class="dot <%# GetDot(Eval("Status")) %>"></span><%# Eval("Status") %></span>
                        </div>
                        <div style="font-size:12px; color:var(--slate-500); margin-top:2px;"><%# Eval("Location") %></div>
                        <div style="font-size:12px; color:var(--slate-400);">Last service: <%# Eval("LastServiceDate", "{0:yyyy-MM-dd}") %></div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
            <div style="display:flex; justify-content:space-between; padding-top:12px; margin-top:4px; border-top:1px solid var(--slate-100); font-size:13px;">
                <span style="color:var(--green-700);">Active: <asp:Literal ID="litEqActive" runat="server" /></span>
                <span style="color:var(--amber-700);">Maintenance: <asp:Literal ID="litEqMaintenance" runat="server" /></span>
                <span style="color:var(--slate-500);">Inactive: <asp:Literal ID="litEqInactive" runat="server" /></span>
            </div>
        </div>
    </div>

</asp:Content>
