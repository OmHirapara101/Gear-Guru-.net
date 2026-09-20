<%@ Page Title="Assign Technician" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="AssignTechnician.aspx.cs" Inherits="Admin_AssignTechnician" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h2 style="margin:0 0 4px 0;">Assign Technician</h2>
    <p style="color:#64748B; margin:0 0 20px 0;">Request <asp:Literal ID="litCode" runat="server" /> &mdash; <asp:Literal ID="litTitle" runat="server" /></p>

    <asp:Label ID="lblError" runat="server" CssClass="validation-summary" Visible="false" />

    <div class="gg-card" style="max-width:520px;">
        <div class="gg-form-group">
            <label>Select Technician *</label>
            <asp:DropDownList ID="ddlTechnician" runat="server" CssClass="gg-select" />
            <asp:RequiredFieldValidator ID="rfvTech" runat="server" ControlToValidate="ddlTechnician" InitialValue=""
                CssClass="field-error" Display="Dynamic" ErrorMessage="Please select a technician." ValidationGroup="AssignGroup" />
        </div>

        <div class="gg-form-group">
            <label>Assignment Note</label>
            <asp:TextBox ID="txtNote" runat="server" CssClass="gg-textarea" TextMode="MultiLine" Rows="3" placeholder="Optional note for the technician..." />
        </div>

        <asp:Repeater ID="rptTechCards" runat="server">
            <HeaderTemplate><div style="display:grid; gap:8px; margin-bottom:16px;"></HeaderTemplate>
            <ItemTemplate>
                <div style="display:flex; justify-content:space-between; padding:10px 12px; border:1px solid #F1F5F9; border-radius:8px; font-size:13px;">
                    <span><strong><%# Eval("FullName") %></strong> &middot; <%# Eval("Specialization") %></span>
                    <span class="badge <%# GetCss(Eval("TechStatus")) %>"><%# Eval("TechStatus") %> &middot; <%# Eval("TasksActive") %> active</span>
                </div>
            </ItemTemplate>
            <FooterTemplate></div></FooterTemplate>
        </asp:Repeater>

        <div style="display:flex; gap:10px;">
            <asp:Button ID="btnAssign" runat="server" Text="Assign" CssClass="btn btn-primary" ValidationGroup="AssignGroup" OnClick="btnAssign_Click" />
            <a runat="server" id="lnkCancel" class="btn btn-outline">Cancel</a>
        </div>
    </div>

</asp:Content>
