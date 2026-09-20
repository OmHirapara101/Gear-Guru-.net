<%@ Page Title="Teams" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Teams.aspx.cs" Inherits="Admin_Teams" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:18px;">
        <div>
            <h2 style="margin:0;">Teams Management</h2>
            <p style="color:var(--slate-500); margin:4px 0 0 0;"><asp:Literal ID="litTechCount" runat="server" /> technicians registered</p>
        </div>
        <a href="~/Admin/TechnicianForm.aspx" runat="server" class="btn btn-primary">+ Add Technician</a>
    </div>

    <div style="display:grid; grid-template-columns:repeat(3,1fr); gap:16px; margin-bottom:18px;">
        <div class="gg-stat-card" style="background:var(--blue-50); border-color:var(--blue-100);">
            <div class="stat-value" style="color:var(--blue-600);"><asp:Literal ID="litTotalTech" runat="server" /></div>
            <div class="stat-label">Total Technicians</div>
        </div>
        <div class="gg-stat-card" style="background:var(--violet-50); border-color:var(--violet-100);">
            <div class="stat-value" style="color:var(--violet-600);"><asp:Literal ID="litOnTaskCount" runat="server" /></div>
            <div class="stat-label">Currently On Task</div>
        </div>
        <div class="gg-stat-card" style="background:var(--green-50); border-color:var(--green-100);">
            <div class="stat-value" style="color:var(--green-600);"><asp:Literal ID="litAvailableCount" runat="server" /></div>
            <div class="stat-label">Available</div>
        </div>
    </div>

    <div class="gg-card" style="margin-bottom:16px;">
        <div style="display:grid; grid-template-columns:2fr 1fr auto; gap:12px; align-items:end;">
            <div class="gg-form-group" style="margin-bottom:0;">
                <label>Search</label>
                <asp:TextBox ID="txtSearch" runat="server" CssClass="gg-input" placeholder="Search by name or specialization..." />
            </div>
            <div class="gg-form-group" style="margin-bottom:0;">
                <label>Status</label>
                <asp:DropDownList ID="ddlStatus" runat="server" CssClass="gg-select">
                    <asp:ListItem Text="All" Value="All" />
                    <asp:ListItem Text="Available" Value="Available" />
                    <asp:ListItem Text="On Task" Value="On Task" />
                    <asp:ListItem Text="Off Duty" Value="Off Duty" />
                </asp:DropDownList>
            </div>
            <asp:Button ID="btnFilter" runat="server" Text="Apply" CssClass="btn btn-outline" OnClick="btnFilter_Click" />
        </div>
    </div>

    <div class="gg-card" style="padding:0;">
        <table class="gg-table">
            <thead><tr><th>Technician</th><th>Employee ID</th><th>Specialization</th><th>Status</th><th>Active Tasks</th><th>Contact</th><th>Actions</th></tr></thead>
            <tbody>
                <asp:Repeater ID="rptTeam" runat="server">
                    <ItemTemplate>
                        <tr>
                            <td>
                                <div style="display:flex; align-items:center; gap:10px;">
                                    <div class="profile-avatar" style="width:32px;height:32px;font-size:11px;"><%# Eval("Initials") %></div>
                                    <strong><%# Eval("FullName") %></strong>
                                </div>
                            </td>
                            <td><%# Eval("EmployeeCode") %></td>
                            <td><%# Eval("Specialization") %></td>
                            <td><span class="badge <%# GetCss(Eval("TechStatus")) %>"><span class="dot <%# GetDot(Eval("TechStatus")) %>"></span><%# Eval("TechStatus") %></span></td>
                            <td><%# Eval("TasksActive") %> tasks</td>
                            <td style="font-size:13px; color:var(--slate-500);"><%# Eval("Email") %><br /><%# Eval("Phone") %></td>
                            <td style="white-space:nowrap;">
                                <a href='<%# "TechnicianForm.aspx?id=" + Eval("UserId") %>' class="btn btn-outline btn-sm">Edit</a>
                            </td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </tbody>
        </table>
    </div>

</asp:Content>
