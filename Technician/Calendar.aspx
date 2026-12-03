<%@ Page Title="Calendar" Language="C#" MasterPageFile="~/Technician/Technician.Master" AutoEventWireup="true" CodeBehind="Calendar.aspx.cs" Inherits="Technician_Calendar" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:18px;">
        <div>
            <h2 style="margin:0;">My Schedule</h2>
            <p style="color:var(--slate-500); margin:4px 0 0 0;">View your scheduled maintenance tasks</p>
        </div>
    </div>

    <div style="display:grid; grid-template-columns:2fr 1fr; gap:16px; align-items:start;">
        <div class="gg-card">
            <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:14px;">
                <asp:LinkButton ID="btnPrev" runat="server" CssClass="btn btn-outline btn-sm" OnClick="btnPrev_Click" CausesValidation="false">&larr;</asp:LinkButton>
                <h3 style="margin:0;"><asp:Literal ID="litMonthLabel" runat="server" /></h3>
                <asp:LinkButton ID="btnNext" runat="server" CssClass="btn btn-outline btn-sm" OnClick="btnNext_Click" CausesValidation="false">&rarr;</asp:LinkButton>
            </div>
            <div class="cal-grid">
                <div class="cal-weekday">Sun</div><div class="cal-weekday">Mon</div><div class="cal-weekday">Tue</div>
                <div class="cal-weekday">Wed</div><div class="cal-weekday">Thu</div><div class="cal-weekday">Fri</div><div class="cal-weekday">Sat</div>
                <asp:Repeater ID="rptDays" runat="server" OnItemCommand="rptDays_ItemCommand">
                    <ItemTemplate>
                        <asp:PlaceHolder runat="server" Visible='<%# (bool)Eval("IsBlank") %>'><div class="cal-blank"></div></asp:PlaceHolder>
                        <asp:LinkButton runat="server" Visible='<%# !(bool)Eval("IsBlank") %>' CommandName="SelectDay" CommandArgument='<%# Eval("DayNumber") %>'
                            CssClass='<%# "cal-day" + ((bool)Eval("IsToday") ? " today" : "") + ((bool)Eval("IsSelected") ? " selected" : "") + ((bool)Eval("HasRequest") ? " has-request" : "") %>' CausesValidation="false">
                            <%# Eval("DayNumber") %>
                            <%# Eval("BubbleHtml") %>
                            <span class="cal-dots"><%# Eval("DotsHtml") %></span>
                        </asp:LinkButton>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>

        <div class="gg-card">
            <h3 style="margin-top:0;"><asp:Literal ID="litSelectedDateLabel" runat="server" /></h3>
            <p style="color:var(--slate-500); font-size:13px; margin-top:-8px;"><asp:Literal ID="litSelectedCount" runat="server" /> task(s) scheduled</p>
            <asp:Repeater ID="rptSelectedDayTasks" runat="server">
                <ItemTemplate>
                    <div style="border:1px solid var(--slate-100); border-radius:var(--radius-lg); padding:12px; margin-bottom:10px;">
                        <div style="display:flex; justify-content:space-between; align-items:center;">
                            <a href='<%# Eval("RequestId") != null ? "RequestDetails.aspx?id=" + Eval("RequestId") : "#" %>' style="font-weight:600; color:var(--blue-600);"><%# Eval("EventCode") %></a>
                            <span class="badge <%# GetCss(Eval("Priority")) %>"><%# Eval("Priority") %></span>
                        </div>
                        <div style="font-weight:600; margin-top:4px;"><%# Eval("Title") %></div>
                        <div style="font-size:12px; color:var(--slate-500); margin-top:2px;"><%# Eval("EventType") %></div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
            <asp:Label ID="lblNoTasksThisDay" runat="server" Text="Nothing scheduled for you on this day." Visible="false" style="color:var(--slate-400); font-size:13px;" />

            <h3 style="margin-top:20px;">Upcoming This Week</h3>
            <asp:Repeater ID="rptThisWeek" runat="server">
                <ItemTemplate>
                    <div style="display:flex; gap:12px; padding:8px 0; border-bottom:1px solid var(--slate-50);">
                        <div style="color:var(--blue-600); font-weight:700; font-size:13px; width:52px; flex-shrink:0;"><%# Eval("EventDate", "{0:MMM d}") %></div>
                        <div>
                            <div style="font-weight:600; font-size:13px;"><%# Eval("Title") %></div>
                            <div style="font-size:12px; color:var(--slate-500);"><%# Eval("EventType") %> &bull; <%# Eval("Priority") %></div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
            <asp:Label ID="lblNoThisWeek" runat="server" Text="No upcoming tasks this week." Visible="false" style="color:var(--slate-400); font-size:13px;" />
        </div>
    </div>

    <div class="gg-card" style="margin-top:16px;">
        <h3 style="margin-top:0;">All Scheduled Tasks This Month</h3>
        <table class="gg-table">
            <thead><tr><th>Date</th><th>Event</th><th>Type</th><th>Priority</th><th>Action</th></tr></thead>
            <tbody>
                <asp:Repeater ID="rptEvents" runat="server">
                    <ItemTemplate>
                        <tr>
                            <td><%# Eval("EventDate", "{0:dd MMM yyyy}") %></td>
                            <td><strong><%# Eval("Title") %></strong></td>
                            <td><%# Eval("EventType") %></td>
                            <td><span class="badge <%# GetCss(Eval("Priority")) %>"><span class="dot <%# GetDot(Eval("Priority")) %>"></span><%# Eval("Priority") %></span></td>
                            <td><a href='<%# Eval("RequestId") != null ? "RequestDetails.aspx?id=" + Eval("RequestId") : "#" %>' class="btn btn-outline btn-sm">View</a></td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </tbody>
        </table>
        <asp:Label ID="lblEmpty" runat="server" Text="Nothing scheduled for you this month." Visible="false" style="display:block; padding:20px; text-align:center; color:#94A3B8;" />
    </div>

</asp:Content>
