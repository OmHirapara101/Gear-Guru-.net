<%@ Page Title="Request Details" Language="C#" MasterPageFile="~/Admin/Admin.Master" AutoEventWireup="true" CodeBehind="RequestDetails.aspx.cs" Inherits="Admin_RequestDetails" %>
<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <div style="display:flex; justify-content:space-between; align-items:flex-start; margin-bottom:18px;">
        <div>
            <h2 style="margin:0;"><asp:Literal ID="litCode" runat="server" /> &mdash; <asp:Literal ID="litTitle" runat="server" /></h2>
            <div style="margin-top:8px;">
                <span class="badge" id="spanPriority" runat="server"><span class="dot" id="dotPriority" runat="server"></span><asp:Literal ID="litPriority" runat="server" /></span>
                &nbsp;
                <span class="badge" id="spanStatus" runat="server"><span class="dot" id="dotStatus" runat="server"></span><asp:Literal ID="litStatus" runat="server" /></span>
            </div>
        </div>
        <div style="display:flex; gap:8px;">
            <a class="btn btn-outline" runat="server" id="lnkAssign">Assign Technician</a>
            <a class="btn btn-outline" runat="server" id="lnkUpdateStatus">Update Status</a>
            <a class="btn btn-outline" runat="server" id="lnkUpload">Attachments</a>
        </div>
    </div>

    <div style="display:grid; grid-template-columns:2fr 1fr; gap:16px;">
        <div>
            <div class="gg-card" style="margin-bottom:16px;">
                <h3 style="margin-top:0;">Description</h3>
                <p style="color:#334155;"><asp:Literal ID="litDescription" runat="server" /></p>
                <hr style="border:none; border-top:1px solid #F1F5F9;" />
                <div style="display:grid; grid-template-columns:1fr 1fr; gap:12px; font-size:14px;">
                    <div><span style="color:#94A3B8;">Equipment</span><br /><strong><asp:Literal ID="litEquipment" runat="server" /></strong></div>
                    <div><span style="color:#94A3B8;">Location</span><br /><strong><asp:Literal ID="litLocation" runat="server" /></strong></div>
                    <div><span style="color:#94A3B8;">Submitted By</span><br /><strong><asp:Literal ID="litSubmittedBy" runat="server" /></strong></div>
                    <div><span style="color:#94A3B8;">Assigned To</span><br /><strong><asp:Literal ID="litAssignedTo" runat="server" /></strong></div>
                </div>
            </div>

            <div class="gg-card" style="margin-bottom:16px;">
                <h3 style="margin-top:0;">Activity Timeline</h3>
                <asp:Repeater ID="rptTimeline" runat="server">
                    <ItemTemplate>
                        <div style="display:flex; gap:12px; padding:10px 0; border-bottom:1px solid #F8FAFC;">
                            <div style="width:8px; height:8px; border-radius:50%; background:#2563EB; margin-top:6px;"></div>
                            <div>
                                <div><strong><%# Eval("Action") %></strong></div>
                                <div style="font-size:12px; color:#94A3B8;"><%# Eval("ByUserName") %> &middot; <%# Eval("CreatedAt", "{0:dd MMM yyyy, hh:mm tt}") %></div>
                                <asp:Literal runat="server" Text='<%# Eval("Note") %>' Visible='<%# !string.IsNullOrEmpty(Eval("Note").ToString()) %>' />
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>

            <div class="gg-card">
                <h3 style="margin-top:0;">Comments</h3>
                <asp:Repeater ID="rptComments" runat="server">
                    <ItemTemplate>
                        <div style="padding:10px 0; border-bottom:1px solid #F8FAFC;">
                            <strong><%# Eval("UserName") %></strong> <span style="color:#94A3B8; font-size:12px;"><%# Eval("CreatedAt", "{0:dd MMM, hh:mm tt}") %></span>
                            <p style="margin:4px 0 0 0;"><%# Eval("CommentText") %></p>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>

                <div class="gg-form-group" style="margin-top:14px;">
                    <asp:TextBox ID="txtComment" runat="server" CssClass="gg-textarea" TextMode="MultiLine" Rows="3" placeholder="Add a comment..." />
                    <asp:RequiredFieldValidator ID="rfvComment" runat="server" ControlToValidate="txtComment" CssClass="field-error" Display="Dynamic" ErrorMessage="Comment cannot be empty." ValidationGroup="CommentGroup" />
                </div>
                <asp:Button ID="btnAddComment" runat="server" Text="Post Comment" CssClass="btn btn-primary btn-sm" ValidationGroup="CommentGroup" OnClick="btnAddComment_Click" />
            </div>
        </div>

        <div>
            <div class="gg-card">
                <h3 style="margin-top:0;">Attachments</h3>
                <asp:Repeater ID="rptAttachments" runat="server">
                    <ItemTemplate>
                        <div style="display:flex; justify-content:space-between; padding:8px 0; border-bottom:1px solid #F8FAFC; font-size:13px;">
                            <span><%# Eval("FileName") %></span>
                            <span style="color:#94A3B8;"><%# Eval("DisplaySize") %></span>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
                <asp:Label ID="lblNoAttachments" runat="server" Text="No attachments yet." Visible="false" style="color:#94A3B8; font-size:13px;" />
            </div>
        </div>
    </div>

</asp:Content>
