<%@ Page Title="Attachments" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="UploadAttachments.aspx.cs" Inherits="Admin_UploadAttachments" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <h2 style="margin:0 0 4px 0;">Upload Attachments</h2>
    <p style="color:var(--slate-500); margin:0 0 20px 0;">Attach photos, reports, and documents</p>

    <asp:Label ID="lblError" runat="server" CssClass="validation-summary" Visible="false" />
    <asp:Label ID="lblSuccess" runat="server" CssClass="validation-summary" style="background:var(--green-50); border-color:var(--green-100); color:var(--green-700);" Visible="false" />

    <div class="gg-card" style="margin-bottom:16px;">
        <div class="gg-form-group" style="margin-bottom:0;">
            <label>Attach to Request</label>
            <asp:DropDownList ID="ddlRequest" runat="server" CssClass="gg-select" AutoPostBack="true" OnSelectedIndexChanged="ddlRequest_SelectedIndexChanged" />
        </div>
    </div>

    <div class="gg-card" style="margin-bottom:16px; border:2px dashed var(--slate-200); text-align:center; padding:40px 20px;">
        <div style="font-size:38px;">&#128193;</div>
        <p style="font-weight:600; margin:8px 0 2px 0;">Drop files here or click to browse</p>
        <p style="color:var(--slate-400); font-size:13px; margin:0 0 16px 0;">Supports PDF, JPG, PNG, XLSX, DOCX &middot; Max 25 MB per file</p>
        <asp:FileUpload ID="fileUpload" runat="server" CssClass="gg-input" style="max-width:360px; margin:0 auto;" />
        <asp:CustomValidator ID="cvFile" runat="server" CssClass="field-error" Display="Dynamic"
            ErrorMessage="Please choose a file to upload." OnServerValidate="cvFile_ServerValidate" ValidationGroup="UploadGroup" />
    </div>

    <div class="gg-card">
        <h3 style="margin-top:0;">Attached Files (<asp:Literal ID="litFileCount" runat="server" />)</h3>
        <asp:Repeater ID="rptAttachments" runat="server">
            <ItemTemplate>
                <div style="display:flex; justify-content:space-between; align-items:center; padding:12px 0; border-bottom:1px solid var(--slate-100);">
                    <div>
                        <div style="font-weight:600;"><%# Eval("FileName") %></div>
                        <div style="color:var(--slate-400); font-size:12px;"><%# Eval("FileType") %> &middot; <%# Eval("DisplaySize") %> &middot; <%# Eval("UploadedAt", "{0:yyyy-MM-dd}") %></div>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
        <asp:Label ID="lblNone" runat="server" Text="No attachments uploaded yet." Visible="false" style="color:var(--slate-400);" />
    </div>

    <div style="display:flex; justify-content:flex-end; gap:10px; margin-top:16px;">
        <a href="~/Admin/Requests.aspx" runat="server" class="btn btn-outline">Cancel</a>
        <asp:Button ID="btnUpload" runat="server" Text="Save Attachments" CssClass="btn btn-primary" ValidationGroup="UploadGroup" OnClick="btnUpload_Click" />
    </div>

</asp:Content>
