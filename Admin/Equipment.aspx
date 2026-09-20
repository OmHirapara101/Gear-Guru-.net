<%@ Page Title="Equipment" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="Equipment.aspx.cs" Inherits="Admin_Equipment" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:18px;">
        <div>
            <h2 style="margin:0;">Equipment Management</h2>
            <p style="color:var(--slate-500); margin:4px 0 0 0;"><asp:Literal ID="litAssetCount" runat="server" /> assets total</p>
        </div>
        <a href="~/Admin/EquipmentForm.aspx" runat="server" class="btn btn-primary">+ Add Equipment</a>
    </div>

    <div class="gg-card" style="margin-bottom:16px;">
        <div style="display:grid; grid-template-columns:2fr 1fr 1fr auto auto; gap:12px; align-items:end;">
            <div class="gg-form-group" style="margin-bottom:0;">
                <label>Search</label>
                <asp:TextBox ID="txtSearch" runat="server" CssClass="gg-input" placeholder="Search equipment..." />
            </div>
            <div class="gg-form-group" style="margin-bottom:0;">
                <label>Category</label>
                <asp:DropDownList ID="ddlCategory" runat="server" CssClass="gg-select">
                    <asp:ListItem Text="All" Value="All" />
                    <asp:ListItem Text="HVAC" Value="HVAC" />
                    <asp:ListItem Text="Electrical" Value="Electrical" />
                    <asp:ListItem Text="Mechanical" Value="Mechanical" />
                    <asp:ListItem Text="IT Equipment" Value="IT Equipment" />
                    <asp:ListItem Text="Plumbing" Value="Plumbing" />
                    <asp:ListItem Text="Safety Equipment" Value="Safety Equipment" />
                </asp:DropDownList>
            </div>
            <div class="gg-form-group" style="margin-bottom:0;">
                <label>Status</label>
                <asp:DropDownList ID="ddlStatus" runat="server" CssClass="gg-select">
                    <asp:ListItem Text="All" Value="All" />
                    <asp:ListItem Text="Active" Value="Active" />
                    <asp:ListItem Text="Under Maintenance" Value="Under Maintenance" />
                    <asp:ListItem Text="Inactive" Value="Inactive" />
                </asp:DropDownList>
            </div>
            <asp:Button ID="btnFilter" runat="server" Text="Apply" CssClass="btn btn-outline" OnClick="btnFilter_Click" />
            <asp:Button ID="btnClear" runat="server" Text="Clear" CssClass="btn btn-outline" CausesValidation="false" OnClick="btnClear_Click" />
        </div>
    </div>

    <div class="gg-card" style="padding:0;">
        <table class="gg-table">
            <thead>
                <tr><th>ID</th><th>Equipment Name</th><th>Category</th><th>Location</th><th>Assigned To</th><th>Last Service</th><th>Status</th><th>Actions</th></tr>
            </thead>
            <tbody>
                <asp:Repeater ID="rptEquipment" runat="server" OnItemCommand="rptEquipment_ItemCommand">
                    <ItemTemplate>
                        <tr>
                            <td><a href='<%# "EquipmentForm.aspx?id=" + Eval("EquipmentId") %>'><%# Eval("EquipmentCode") %></a></td>
                            <td><strong><%# Eval("Name") %></strong></td>
                            <td><%# Eval("Category") %></td>
                            <td><%# Eval("Location") %></td>
                            <td><%# Eval("AssignedToName") ?? "&mdash;" %></td>
                            <td><%# Eval("LastServiceDate", "{0:yyyy-MM-dd}") %></td>
                            <td><span class="badge <%# GetCss(Eval("Status")) %>"><span class="dot <%# GetDot(Eval("Status")) %>"></span><%# Eval("Status") %></span></td>
                            <td style="white-space:nowrap;">
                                <asp:LinkButton runat="server" CommandName="Edit" CommandArgument='<%# Eval("EquipmentId") %>' CssClass="btn btn-outline btn-sm">Edit</asp:LinkButton>
                                <asp:LinkButton runat="server" CommandName="DeleteEq" CommandArgument='<%# Eval("EquipmentId") %>' CssClass="btn btn-danger btn-sm"
                                    OnClientClick="return confirm('Delete this equipment record?');">Delete</asp:LinkButton>
                            </td>
                        </tr>
                    </ItemTemplate>
                </asp:Repeater>
            </tbody>
        </table>
        <asp:Label ID="lblEmpty" runat="server" Text="No equipment found for the selected filters." Visible="false" style="display:block; padding:20px; text-align:center; color:var(--slate-400);" />
    </div>

</asp:Content>
