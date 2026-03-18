<%@ Page Title="Users" Language="C#" MasterPageFile="~/Site.Master"
AutoEventWireup="true" CodeBehind="Users.aspx.cs" Inherits="KumariCinemas.Users"
%>

<asp:Content
  ID="UsersContent"
  ContentPlaceHolderID="MainContent"
  runat="server"
>
  <main class="crud-page">
    <section class="page-header">
      <h1>User Details</h1>
      <p>
        Create, update, and remove user records with validated contact
        information.
      </p>
    </section>

    <asp:Panel ID="pnlStatus" runat="server" Visible="false">
      <asp:Label ID="lblStatus" runat="server" />
    </asp:Panel>

    <asp:ValidationSummary
      ID="vsUsers"
      runat="server"
      CssClass="status-banner status-error validation-summary"
      ValidationGroup="UsersGroup"
    />

    <section class="crud-layout">
      <article class="form-card">
        <h2 class="card-title">User Form</h2>
        <asp:HiddenField ID="hfCurrentUserId" runat="server" />
        <div class="form-grid">
          <div class="field-span-12">
            <label class="field-label" for="<%= txtUserId.ClientID %>"
              >User ID</label
            >
            <asp:TextBox
              ID="txtUserId"
              runat="server"
              CssClass="text-input"
              TextMode="Number"
            />
            <asp:RequiredFieldValidator
              ID="rfvUserId"
              runat="server"
              ControlToValidate="txtUserId"
              ErrorMessage="User ID is required."
              CssClass="field-error"
              ValidationGroup="UsersGroup"
              Display="Dynamic"
            />
          </div>
          <div class="field-span-12">
            <label class="field-label" for="<%= txtUsername.ClientID %>"
              >Username</label
            >
            <asp:TextBox
              ID="txtUsername"
              runat="server"
              CssClass="text-input"
              MaxLength="100"
            />
            <asp:RequiredFieldValidator
              ID="rfvUsername"
              runat="server"
              ControlToValidate="txtUsername"
              ErrorMessage="Username is required."
              CssClass="field-error"
              ValidationGroup="UsersGroup"
              Display="Dynamic"
            />
          </div>
          <div class="field-span-12">
            <label class="field-label" for="<%= txtAddress.ClientID %>"
              >Address</label
            >
            <asp:TextBox
              ID="txtAddress"
              runat="server"
              CssClass="text-input"
              MaxLength="255"
            />
          </div>
          <div class="field-span-12">
            <label class="field-label" for="<%= txtEmail.ClientID %>"
              >Email</label
            >
            <asp:TextBox
              ID="txtEmail"
              runat="server"
              CssClass="text-input"
              TextMode="Email"
              MaxLength="150"
            />
            <asp:RequiredFieldValidator
              ID="rfvEmail"
              runat="server"
              ControlToValidate="txtEmail"
              ErrorMessage="Email is required."
              CssClass="field-error"
              ValidationGroup="UsersGroup"
              Display="Dynamic"
            />
            <asp:RegularExpressionValidator
              ID="revEmail"
              runat="server"
              ControlToValidate="txtEmail"
              ErrorMessage="Enter a valid email address."
              CssClass="field-error"
              ValidationGroup="UsersGroup"
              Display="Dynamic"
              ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
            />
          </div>
          <div class="field-span-12">
            <label class="field-label" for="<%= txtPhone.ClientID %>"
              >Phone</label
            >
            <asp:TextBox
              ID="txtPhone"
              runat="server"
              CssClass="text-input"
              MaxLength="20"
            />
          </div>
        </div>
        <div class="action-row">
          <asp:Button
            ID="btnSave"
            runat="server"
            Text="Add User"
            CssClass="btn btn-primary"
            ValidationGroup="UsersGroup"
            OnClick="btnSave_Click"
          />
          <asp:Button
            ID="btnClear"
            runat="server"
            Text="Clear"
            CssClass="btn btn-outline-secondary"
            CausesValidation="false"
            OnClick="btnClear_Click"
          />
        </div>
      </article>

      <article class="grid-card">
        <h2 class="card-title">Existing Users</h2>
        <p class="card-subtitle">
          Select a record to edit it in the form. Delete removes the selected
          record permanently.
        </p>
        <div class="table-responsive">
          <asp:GridView
            ID="gvUsers"
            runat="server"
            AutoGenerateColumns="False"
            CssClass="table table-striped table-hover app-gridview"
            DataKeyNames="UserID"
            OnRowCommand="gvUsers_RowCommand"
            EmptyDataText="No user records found."
          >
            <Columns>
              <asp:BoundField DataField="UserID" HeaderText="User ID" />
              <asp:BoundField DataField="Username" HeaderText="Username" />
              <asp:BoundField DataField="Address" HeaderText="Address" />
              <asp:BoundField DataField="Email" HeaderText="Email" />
              <asp:BoundField DataField="Phone" HeaderText="Phone" />
              <asp:TemplateField HeaderText="Actions">
                <ItemTemplate>
                  <div class="grid-actions">
                    <asp:LinkButton
                      ID="btnEditRow"
                      runat="server"
                      Text="Edit"
                      CommandName="SelectUser"
                      CommandArgument='<%# Eval("UserID") %>'
                      CssClass="btn btn-sm btn-outline-primary"
                      CausesValidation="false"
                    />
                    <asp:LinkButton
                      ID="btnDeleteRow"
                      runat="server"
                      Text="Delete"
                      CommandName="DeleteUser"
                      CommandArgument='<%# Eval("UserID") %>'
                      CssClass="btn btn-sm btn-outline-danger"
                      CausesValidation="false"
                      OnClientClick="return confirm('Delete this user record?');"
                    />
                  </div>
                </ItemTemplate>
              </asp:TemplateField>
            </Columns>
          </asp:GridView>
        </div>
      </article>
    </section>
  </main>
</asp:Content>
