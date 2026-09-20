<%@ Page Title="Upload Attachments" Language="C#" MasterPageFile="~/Technician/Technician.Master" AutoEventWireup="true" CodeBehind="UploadAttachments.aspx.cs" Inherits="Technician_UploadAttachments" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h2 style="margin:0 0 4px 0;">Upload Attachments</h2>
    <p style="color:#64748B; margin:0 0 20px 0;">Request <asp:Literal ID="litCode" runat="server" /> &mdash; <asp:Literal ID="litTitle" runat="server" /></p>

    <asp:Label ID="lblError" runat="server" CssClass="validation-summary" Visible="false" />
    <asp:Label ID="lblSuccess" runat="server" CssClass="validation-summary" style="background:#F0FDF4; border-color:#86EFAC; color:#15803D;" Visible="false" />

    <div class="gg-card" style="max-width:560px; margin-bottom:16px;">
        <div class="gg-form-group">
            <label>Choose File (before/after photo, service report) *</label>
            <asp:FileUpload ID="fileUpload" runat="server" CssClass="gg-input" />
            <asp:CustomValidator ID="cvFile" runat="server" CssClass="field-error" Display="Dynamic"
                ErrorMessage="Please choose a file to upload." OnServerValidate="cvFile_ServerValidate" ValidationGroup="UploadGroup" />
        </div>
        <asp:Button ID="btnUpload" runat="server" Text="Upload" CssClass="btn btn-primary" ValidationGroup="UploadGroup" OnClick="btnUpload_Click" />
        <a runat="server" id="lnkBack" class="btn btn-outline">Back to Request</a>
    </div>

    <div class="gg-card">
        <h3 style="margin-top:0;">Existing Attachments</h3>
        <asp:Repeater ID="rptAttachments" runat="server">
            <ItemTemplate>
                <div style="display:flex; justify-content:space-between; padding:10px 0; border-bottom:1px solid #F1F5F9;">
                    <span><%# Eval("FileName") %> <span style="color:#94A3B8; font-size:12px;">(<%# Eval("FileType") %>, <%# Eval("DisplaySize") %>)</span></span>
                    <span style="color:#94A3B8; font-size:12px;"><%# Eval("UploadedAt", "{0:dd MMM yyyy}") %></span>
                </div>
            </ItemTemplate>
        </asp:Repeater>
        <asp:Label ID="lblNone" runat="server" Text="No attachments uploaded yet." Visible="false" style="color:#94A3B8;" />
    </div>

</asp:Content>
