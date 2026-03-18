<%@ Page Title="Theater and Hall" Language="C#" MasterPageFile="~/Site.Master"
AutoEventWireup="true" CodeBehind="TheaterCityHall.aspx.cs"
Inherits="KumariCinemas.TheaterCityHall" %>

<asp:Content
  ID="TheaterHallContent"
  ContentPlaceHolderID="MainContent"
  runat="server"
>
  <main class="crud-page">
    <section class="page-header">
      <h1>TheaterCityHall Details</h1>
      <p>
        Manage theater locations and their halls together so hall capacities,
        types, and operational status remain tied to the correct branch.
      </p>
    </section>

    <asp:Panel ID="pnlStatus" runat="server" Visible="false">
      <asp:Label ID="lblStatus" runat="server" />
    </asp:Panel>

    <div class="section-stack">
      <asp:ValidationSummary
        ID="vsTheater"
        runat="server"
        CssClass="status-banner status-error validation-summary"
        ValidationGroup="TheaterGroup"
      />
      <section class="crud-layout">
        <article class="form-card">
          <h2 class="card-title">Theater Form</h2>
          <asp:HiddenField ID="hfCurrentTheaterId" runat="server" />
          <div class="form-grid">
            <div class="field-span-12">
              <label class="field-label" for="<%= txtTheaterId.ClientID %>"
                >Theater ID</label
              >
              <asp:TextBox
                ID="txtTheaterId"
                runat="server"
                CssClass="text-input"
                TextMode="Number"
              />
              <asp:RequiredFieldValidator
                ID="rfvTheaterId"
                runat="server"
                ControlToValidate="txtTheaterId"
                ErrorMessage="Theater ID is required."
                CssClass="field-error"
                ValidationGroup="TheaterGroup"
                Display="Dynamic"
              />
            </div>
            <div class="field-span-12">
              <label class="field-label" for="<%= txtTheaterName.ClientID %>"
                >Theater Name</label
              >
              <asp:TextBox
                ID="txtTheaterName"
                runat="server"
                CssClass="text-input"
                MaxLength="150"
              />
              <asp:RequiredFieldValidator
                ID="rfvTheaterName"
                runat="server"
                ControlToValidate="txtTheaterName"
                ErrorMessage="Theater name is required."
                CssClass="field-error"
                ValidationGroup="TheaterGroup"
                Display="Dynamic"
              />
            </div>
            <div class="field-span-12">
              <label class="field-label" for="<%= txtCityLocation.ClientID %>"
                >City Location</label
              >
              <asp:TextBox
                ID="txtCityLocation"
                runat="server"
                CssClass="text-input"
                MaxLength="150"
              />
              <asp:RequiredFieldValidator
                ID="rfvCityLocation"
                runat="server"
                ControlToValidate="txtCityLocation"
                ErrorMessage="City location is required."
                CssClass="field-error"
                ValidationGroup="TheaterGroup"
                Display="Dynamic"
              />
            </div>
            <div class="field-span-12">
              <label class="field-label" for="<%= txtContactNo.ClientID %>"
                >Contact No</label
              >
              <asp:TextBox
                ID="txtContactNo"
                runat="server"
                CssClass="text-input"
                MaxLength="20"
              />
            </div>
          </div>
          <div class="action-row">
            <asp:Button
              ID="btnSaveTheater"
              runat="server"
              Text="Add Theater"
              CssClass="btn btn-primary"
              ValidationGroup="TheaterGroup"
              OnClick="btnSaveTheater_Click"
            />
            <asp:Button
              ID="btnClearTheater"
              runat="server"
              Text="Clear"
              CssClass="btn btn-outline-secondary"
              CausesValidation="false"
              OnClick="btnClearTheater_Click"
            />
          </div>
        </article>

        <article class="grid-card">
          <h2 class="card-title">Theaters</h2>
          <p class="card-subtitle">
            Select a theater to edit it or delete it when it is no longer
            needed.
          </p>
          <div class="table-responsive">
            <asp:GridView
              ID="gvTheaters"
              runat="server"
              AutoGenerateColumns="False"
              CssClass="table table-striped table-hover app-gridview"
              OnRowCommand="gvTheaters_RowCommand"
              EmptyDataText="No theater records found."
            >
              <Columns>
                <asp:BoundField DataField="TheaterID" HeaderText="Theater ID" />
                <asp:BoundField
                  DataField="TheaterName"
                  HeaderText="Theater Name"
                />
                <asp:BoundField
                  DataField="CityLocation"
                  HeaderText="City Location"
                />
                <asp:BoundField DataField="ContactNo" HeaderText="Contact No" />
                <asp:TemplateField HeaderText="Actions">
                  <ItemTemplate>
                    <div class="grid-actions">
                      <asp:LinkButton
                        ID="btnEditTheaterRow"
                        runat="server"
                        Text="Edit"
                        CommandName="SelectTheater"
                        CommandArgument='<%# Eval("TheaterID") %>'
                        CssClass="btn btn-sm btn-outline-primary"
                        CausesValidation="false"
                      />
                      <asp:LinkButton
                        ID="btnDeleteTheaterRow"
                        runat="server"
                        Text="Delete"
                        CommandName="DeleteTheater"
                        CommandArgument='<%# Eval("TheaterID") %>'
                        CssClass="btn btn-sm btn-outline-danger"
                        CausesValidation="false"
                        OnClientClick="return confirm('Delete this theater record?');"
                      />
                    </div>
                  </ItemTemplate>
                </asp:TemplateField>
              </Columns>
            </asp:GridView>
          </div>
        </article>
      </section>

      <asp:ValidationSummary
        ID="vsHall"
        runat="server"
        CssClass="status-banner status-error validation-summary"
        ValidationGroup="HallGroup"
      />
      <section class="crud-layout">
        <article class="form-card">
          <h2 class="card-title">Hall Form</h2>
          <asp:HiddenField ID="hfCurrentHallId" runat="server" />
          <div class="form-grid">
            <div class="field-span-6">
              <label class="field-label" for="<%= txtHallId.ClientID %>"
                >Hall ID</label
              >
              <asp:TextBox
                ID="txtHallId"
                runat="server"
                CssClass="text-input"
                TextMode="Number"
              />
              <asp:RequiredFieldValidator
                ID="rfvHallId"
                runat="server"
                ControlToValidate="txtHallId"
                ErrorMessage="Hall ID is required."
                CssClass="field-error"
                ValidationGroup="HallGroup"
                Display="Dynamic"
              />
            </div>
            <div class="field-span-6">
              <label class="field-label" for="<%= ddlHallTheater.ClientID %>"
                >Theater</label
              >
              <asp:DropDownList
                ID="ddlHallTheater"
                runat="server"
                CssClass="select-input"
              />
              <asp:RequiredFieldValidator
                ID="rfvHallTheater"
                runat="server"
                ControlToValidate="ddlHallTheater"
                ErrorMessage="Select a theater for the hall."
                CssClass="field-error"
                ValidationGroup="HallGroup"
                Display="Dynamic"
                InitialValue=""
              />
            </div>
            <div class="field-span-6">
              <label class="field-label" for="<%= txtHallName.ClientID %>"
                >Hall Name</label
              >
              <asp:TextBox
                ID="txtHallName"
                runat="server"
                CssClass="text-input"
                MaxLength="100"
              />
              <asp:RequiredFieldValidator
                ID="rfvHallName"
                runat="server"
                ControlToValidate="txtHallName"
                ErrorMessage="Hall name is required."
                CssClass="field-error"
                ValidationGroup="HallGroup"
                Display="Dynamic"
              />
            </div>
            <div class="field-span-6">
              <label class="field-label" for="<%= txtHallCapacity.ClientID %>"
                >Hall Capacity</label
              >
              <asp:TextBox
                ID="txtHallCapacity"
                runat="server"
                CssClass="text-input"
                TextMode="Number"
              />
              <asp:RequiredFieldValidator
                ID="rfvHallCapacity"
                runat="server"
                ControlToValidate="txtHallCapacity"
                ErrorMessage="Hall capacity is required."
                CssClass="field-error"
                ValidationGroup="HallGroup"
                Display="Dynamic"
              />
              <asp:RangeValidator
                ID="rvHallCapacity"
                runat="server"
                ControlToValidate="txtHallCapacity"
                ErrorMessage="Hall capacity must be greater than zero."
                CssClass="field-error"
                ValidationGroup="HallGroup"
                Display="Dynamic"
                Type="Integer"
                MinimumValue="1"
                MaximumValue="99999"
              />
            </div>
            <div class="field-span-6">
              <label class="field-label" for="<%= txtHallType.ClientID %>"
                >Hall Type</label
              >
              <asp:TextBox
                ID="txtHallType"
                runat="server"
                CssClass="text-input"
                MaxLength="50"
              />
            </div>
            <div class="field-span-6">
              <label class="field-label" for="<%= ddlHallStatus.ClientID %>"
                >Hall Status</label
              >
              <asp:DropDownList
                ID="ddlHallStatus"
                runat="server"
                CssClass="select-input"
              >
                <asp:ListItem Text="Active" Value="Active" />
                <asp:ListItem Text="Inactive" Value="Inactive" />
                <asp:ListItem Text="Maintenance" Value="Maintenance" />
              </asp:DropDownList>
            </div>
          </div>
          <div class="action-row">
            <asp:Button
              ID="btnSaveHall"
              runat="server"
              Text="Add Hall"
              CssClass="btn btn-primary"
              ValidationGroup="HallGroup"
              OnClick="btnSaveHall_Click"
            />
            <asp:Button
              ID="btnClearHall"
              runat="server"
              Text="Clear"
              CssClass="btn btn-outline-secondary"
              CausesValidation="false"
              OnClick="btnClearHall_Click"
            />
          </div>
        </article>

        <article class="grid-card">
          <h2 class="card-title">Halls</h2>
          <p class="card-subtitle">
            Each hall is linked to one theater and can be edited or removed
            independently.
          </p>
          <div class="table-responsive">
            <asp:GridView
              ID="gvHalls"
              runat="server"
              AutoGenerateColumns="False"
              CssClass="table table-striped table-hover app-gridview"
              OnRowCommand="gvHalls_RowCommand"
              EmptyDataText="No hall records found."
            >
              <Columns>
                <asp:BoundField DataField="HallID" HeaderText="Hall ID" />
                <asp:BoundField DataField="TheaterName" HeaderText="Theater" />
                <asp:BoundField DataField="HallName" HeaderText="Hall Name" />
                <asp:BoundField
                  DataField="HallCapacity"
                  HeaderText="Capacity"
                />
                <asp:BoundField DataField="HallType" HeaderText="Type" />
                <asp:BoundField DataField="HallStatus" HeaderText="Status" />
                <asp:TemplateField HeaderText="Actions">
                  <ItemTemplate>
                    <div class="grid-actions">
                      <asp:LinkButton
                        ID="btnEditHallRow"
                        runat="server"
                        Text="Edit"
                        CommandName="SelectHall"
                        CommandArgument='<%# Eval("HallID") %>'
                        CssClass="btn btn-sm btn-outline-primary"
                        CausesValidation="false"
                      />
                      <asp:LinkButton
                        ID="btnDeleteHallRow"
                        runat="server"
                        Text="Delete"
                        CommandName="DeleteHall"
                        CommandArgument='<%# Eval("HallID") %>'
                        CssClass="btn btn-sm btn-outline-danger"
                        CausesValidation="false"
                        OnClientClick="return confirm('Delete this hall record?');"
                      />
                    </div>
                  </ItemTemplate>
                </asp:TemplateField>
              </Columns>
            </asp:GridView>
          </div>
        </article>
      </section>
    </div>
  </main>
</asp:Content>
