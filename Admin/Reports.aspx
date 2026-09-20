<%@ Page Title="Reports & Settings" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Reports.aspx.cs" Inherits="Admin_Reports" %>
<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    <script src="https://cdnjs.cloudflare.com/ajax/libs/html2canvas/1.4.1/html2canvas.min.js"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:18px;">
        <h2 style="margin:0;">Reports &amp; Settings</h2>
        <div style="display:flex; gap:2px; background:var(--slate-100); border-radius:var(--radius-lg); padding:3px;">
            <span class="btn btn-sm" style="background:#fff; box-shadow:var(--shadow-sm);">Reports</span>
            <a href="~/Admin/Settings.aspx" runat="server" class="btn btn-sm btn-outline" style="border:none;">Settings</a>
        </div>
    </div>

    <div class="gg-card" style="margin-bottom:16px;">
        <div style="display:grid; grid-template-columns:1fr 1fr 1fr auto auto; gap:12px; align-items:end;">
            <div class="gg-form-group" style="margin-bottom:0;">
                <label>Report Type</label>
                <asp:DropDownList ID="ddlReportType" runat="server" CssClass="gg-select">
                    <asp:ListItem Text="Maintenance Requests" Value="Requests" />
                    <asp:ListItem Text="Equipment" Value="Equipment" />
                </asp:DropDownList>
            </div>
            <div class="gg-form-group" style="margin-bottom:0;">
                <label>From Date</label>
                <asp:TextBox ID="txtFromDate" runat="server" CssClass="gg-input" TextMode="Date" />
            </div>
            <div class="gg-form-group" style="margin-bottom:0;">
                <label>To Date</label>
                <asp:TextBox ID="txtToDate" runat="server" CssClass="gg-input" TextMode="Date" />
                <asp:CompareValidator ID="cvDateRange" runat="server" ControlToValidate="txtToDate" ControlToCompare="txtFromDate"
                    Type="Date" Operator="GreaterThanEqual" CssClass="field-error" Display="Dynamic"
                    ErrorMessage="'To Date' cannot be before 'From Date'." ValidationGroup="ReportGroup" />
            </div>
            <asp:Button ID="btnRunReport" runat="server" Text="Generate Report" CssClass="btn btn-primary" ValidationGroup="ReportGroup" OnClick="btnRunReport_Click" />
            <asp:Button ID="btnExportCsv" runat="server" Text="Export CSV" CssClass="btn btn-outline" CausesValidation="false" OnClick="btnExportCsv_Click" />
        </div>
    </div>

    <div style="display:grid; grid-template-columns:repeat(5,1fr); gap:14px; margin-bottom:18px;">
        <div class="gg-stat-card" style="text-align:center;"><div class="stat-value"><asp:Literal ID="litPendingCount" runat="server" /></div><span class="badge badge-amber badge-amber-text"><span class="dot dot-amber"></span>Pending</span></div>
        <div class="gg-stat-card" style="text-align:center;"><div class="stat-value"><asp:Literal ID="litAssignedCount" runat="server" /></div><span class="badge badge-blue badge-blue-text"><span class="dot dot-blue"></span>Assigned</span></div>
        <div class="gg-stat-card" style="text-align:center;"><div class="stat-value"><asp:Literal ID="litInProgressCount" runat="server" /></div><span class="badge badge-violet badge-violet-text"><span class="dot dot-violet"></span>In Progress</span></div>
        <div class="gg-stat-card" style="text-align:center;"><div class="stat-value"><asp:Literal ID="litCompletedCount" runat="server" /></div><span class="badge badge-green badge-green-text"><span class="dot dot-green"></span>Completed</span></div>
        <div class="gg-stat-card" style="text-align:center;"><div class="stat-value"><asp:Literal ID="litRejectedCount" runat="server" /></div><span class="badge badge-red badge-red-text"><span class="dot dot-red"></span>Rejected</span></div>
    </div>

    <div style="text-align:right; margin-bottom:8px;">
        <button type="button" class="btn btn-outline btn-sm" onclick="exportReportToPdf()">Export as PDF</button>
    </div>

    <div id="reportCaptureArea">
        <h3 style="margin:0 0 12px 0;">Maintenance Requests Report &middot; <asp:Literal ID="litRange" runat="server" /></h3>
        <div class="gg-card" style="padding:0;">
            <table class="gg-table">
                <thead><tr><th>ID</th><th>Title</th><th>Equipment</th><th>Priority</th><th>Status</th><th>Assigned To</th><th>Created</th><th>Resolved</th></tr></thead>
                <tbody>
                    <asp:Repeater ID="rptReportRows" runat="server">
                        <ItemTemplate>
                            <tr>
                                <td><a href='<%# "RequestDetails.aspx?id=" + Eval("RequestId") %>'><%# Eval("RequestCode") %></a></td>
                                <td><%# Eval("Title") %></td>
                                <td><%# Eval("EquipmentName") %></td>
                                <td><span class="badge <%# GetCss(Eval("Priority")) %>"><%# Eval("Priority") %></span></td>
                                <td><span class="badge <%# GetCss(Eval("Status")) %>"><%# Eval("Status") %></span></td>
                                <td><%# Eval("AssignedToName") ?? "Unassigned" %></td>
                                <td><%# Eval("CreatedAt", "{0:yyyy-MM-dd}") %></td>
                                <td><%# Eval("ResolvedAt") == null ? "&mdash;" : Eval("ResolvedAt", "{0:yyyy-MM-dd}") %></td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                </tbody>
            </table>
        </div>
    </div>

    <script>
        function exportReportToPdf() {
            var target = document.getElementById('reportCaptureArea');
            html2canvas(target, { scale: 2, useCORS: true }).then(function (canvas) {
                var imgData = canvas.toDataURL('image/png');
                var jsPDFCtor = window.jspdf.jsPDF;
                var pdf = new jsPDFCtor('p', 'pt', 'a4');
                var pageWidth = pdf.internal.pageSize.getWidth();
                var imgHeight = (canvas.height * pageWidth) / canvas.width;
                pdf.addImage(imgData, 'PNG', 0, 0, pageWidth, imgHeight);
                pdf.save('GearGuru-Report-' + new Date().toISOString().slice(0, 10) + '.pdf');
            });
        }
    </script>

</asp:Content>
