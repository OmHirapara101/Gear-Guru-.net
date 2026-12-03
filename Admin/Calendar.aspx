<%@ Page Title="Calendar" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Calendar.aspx.cs" Inherits="Admin_Calendar" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:18px;">
        <div>
            <h2 style="margin:0;">Maintenance Calendar</h2>
            <p style="color:var(--slate-500); margin:4px 0 0 0;">Schedule and track maintenance tasks</p>
        </div>
        <asp:Button ID="btnShowSchedule" runat="server" Text="+ Schedule Task" CssClass="btn btn-primary" CausesValidation="false" OnClick="btnShowSchedule_Click" />
    </div>

    <asp:Panel ID="pnlSchedule" runat="server" CssClass="gg-card" style="margin-bottom:18px;" Visible="false">
        <h3 style="margin-top:0;">Schedule a Maintenance Task</h3>
        <asp:ValidationSummary ID="valSchedule" runat="server" CssClass="validation-summary" DisplayMode="BulletList" ValidationGroup="SchedGroup" />
        <div style="display:grid; grid-template-columns:1fr 1fr; gap:16px;">
            <div class="gg-form-group" style="grid-column:1 / -1;">
                <label>Title *</label>
                <asp:TextBox ID="txtSchedTitle" runat="server" CssClass="gg-input" />
                <asp:RequiredFieldValidator ID="rfvSchedTitle" runat="server" ControlToValidate="txtSchedTitle" CssClass="field-error" Display="Dynamic" ErrorMessage="Title is required." ValidationGroup="SchedGroup" />
            </div>
            <div class="gg-form-group">
                <label>Date *</label>
                <asp:TextBox ID="txtSchedDate" runat="server" CssClass="gg-input" TextMode="Date" />
                <asp:RequiredFieldValidator ID="rfvSchedDate" runat="server" ControlToValidate="txtSchedDate" CssClass="field-error" Display="Dynamic" ErrorMessage="Date is required." ValidationGroup="SchedGroup" />
            </div>
            <div class="gg-form-group">
                <label>Priority</label>
                <asp:DropDownList ID="ddlSchedPriority" runat="server" CssClass="gg-select">
                    <asp:ListItem Text="Low" Value="Low" /><asp:ListItem Text="Medium" Value="Medium" Selected="True" />
                    <asp:ListItem Text="High" Value="High" /><asp:ListItem Text="Critical" Value="Critical" />
                </asp:DropDownList>
            </div>
            <div class="gg-form-group">
                <label>Assign To</label>
                <asp:DropDownList ID="ddlSchedTechnician" runat="server" CssClass="gg-select" />
            </div>
            <div class="gg-form-group">
                <label>Type</label>
                <asp:DropDownList ID="ddlSchedType" runat="server" CssClass="gg-select">
                    <asp:ListItem Text="Maintenance" Value="Maintenance" /><asp:ListItem Text="Inspection" Value="Inspection" /><asp:ListItem Text="Repair" Value="Repair" />
                </asp:DropDownList>
            </div>
        </div>
        <div style="display:flex; gap:10px;">
            <asp:Button ID="btnSaveSchedule" runat="server" Text="Schedule" CssClass="btn btn-primary" ValidationGroup="SchedGroup" OnClick="btnSaveSchedule_Click" />
            <asp:Button ID="btnCancelSchedule" runat="server" Text="Cancel" CssClass="btn btn-outline" CausesValidation="false" OnClick="btnCancelSchedule_Click" />
        </div>
    </asp:Panel>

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
                        <div style="font-size:13px; color:var(--slate-500);"><%# Eval("AssignedToName") ?? "Unassigned" %></div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
            <asp:Label ID="lblNoTasksThisDay" runat="server" Text="Nothing scheduled for this day." Visible="false" style="color:var(--slate-400); font-size:13px;" />

            <h3 style="margin-top:20px;">This Week</h3>
            <asp:Repeater ID="rptThisWeek" runat="server">
                <ItemTemplate>
                    <div style="display:flex; gap:12px; padding:8px 0; border-bottom:1px solid var(--slate-50);">
                        <div style="color:var(--blue-600); font-weight:700; font-size:13px; width:52px; flex-shrink:0;"><%# Eval("EventDate", "{0:MMM d}") %></div>
                        <div>
                            <div style="font-weight:600; font-size:13px;"><%# Eval("Title") %></div>
                            <div style="font-size:12px; color:var(--slate-500);"><%# Eval("AssignedToName") ?? "Unassigned" %></div>
                        </div>
                    </div>
                </ItemTemplate>
            </asp:Repeater>
        </div>
    </div>

</asp:Content>
