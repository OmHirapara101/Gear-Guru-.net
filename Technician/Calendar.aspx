<%@ Page Title="Calendar" Language="C#" MasterPageFile="~/Technician/Technician.Master" AutoEventWireup="true" CodeBehind="Calendar.aspx.cs" Inherits="Technician_Calendar" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:18px;">
        <div>
            <h2 style="margin:0;">My Schedule</h2>
            <p style="color:#64748B; margin:4px 0 0 0;"><asp:Literal ID="litMonthLabel" runat="server" /></p>
        </div>
        <div style="display:flex; gap:8px;">
            <asp:LinkButton ID="btnPrev" runat="server" CssClass="btn btn-outline btn-sm" OnClick="btnPrev_Click">&larr; Prev</asp:LinkButton>
            <asp:LinkButton ID="btnNext" runat="server" CssClass="btn btn-outline btn-sm" OnClick="btnNext_Click">Next &rarr;</asp:LinkButton>
        </div>
    </div>

    <div class="gg-card">
        <table class="gg-table">
            <thead><tr><th>Date</th><th>Event</th><th>Type</th><th>Priority</th></tr></thead>
            <tbody>
                <asp:Repeater ID="rptEvents" runat="server">
                    <ItemTemplate>
                        <tr>
                            <td><%# Eval("EventDate", "{0:dd MMM yyyy}") %></td>
                            <td><strong><%# Eval("Title") %></strong></td>
                            <td><%# Eval("EventType") %></td>
                            <td><span class="badge <%# GetCss(Eval("Priority")) %>"><span class="dot <%# GetDot(Eval("Priority")) %>"></span><%# Eval("Priority") %></span></td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </tbody>
        </table>
        <asp:Label ID="lblEmpty" runat="server" Text="Nothing scheduled for you this month." Visible="false" style="display:block; padding:20px; text-align:center; color:#94A3B8;" />
    </div>

</asp:Content>
