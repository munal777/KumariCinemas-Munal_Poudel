<%@ Page Title="Showtimes" Language="C#" MasterPageFile="~/Site.Master"
AutoEventWireup="true" CodeBehind="Showtimes.aspx.cs"
Inherits="KumariCinemas.Showtimes" %>

<asp:Content
  ID="ShowtimesContent"
  ContentPlaceHolderID="MainContent"
  runat="server"
>
  <main class="crud-page">
    <section class="page-header">
      <h1>Showtimes Details</h1>
      <p>
        Schedule shows by assigning movies to halls, setting dates and times,
        and managing ticket pricing and show status.
      </p>
    </section>

    <asp:Panel ID="pnlStatus" runat="server" Visible="false">
      <asp:Label ID="lblStatus" runat="server" />
    </asp:Panel>

    <asp:ValidationSummary
      ID="vsShowtimes"
      runat="server"
      CssClass="status-banner status-error validation-summary"
      ValidationGroup="ShowtimesGroup"
    />

    <section class="crud-layout">
      <article class="form-card">
        <h2 class="card-title">Showtime Form</h2>
        <asp:HiddenField ID="hfCurrentShowtimeId" runat="server" />
        <div class="form-grid">
          <div class="field-span-6">
            <label class="field-label" for="<%= txtShowtimeId.ClientID %>"
              >Showtime ID</label
            >
            <asp:TextBox
              ID="txtShowtimeId"
              runat="server"
              CssClass="text-input"
              TextMode="Number"
            />
            <asp:RequiredFieldValidator
              ID="rfvShowtimeId"
              runat="server"
              ControlToValidate="txtShowtimeId"
              ErrorMessage="Showtime ID is required."
              CssClass="field-error"
              ValidationGroup="ShowtimesGroup"
              Display="Dynamic"
            />
          </div>
          <div class="field-span-6">
            <label class="field-label" for="<%= txtBaseTicketPrice.ClientID %>"
              >Base Ticket Price</label
            >
            <asp:TextBox
              ID="txtBaseTicketPrice"
              runat="server"
              CssClass="text-input"
              TextMode="Number"
            />
            <asp:RequiredFieldValidator
              ID="rfvBaseTicketPrice"
              runat="server"
              ControlToValidate="txtBaseTicketPrice"
              ErrorMessage="Base ticket price is required."
              CssClass="field-error"
              ValidationGroup="ShowtimesGroup"
              Display="Dynamic"
            />
            <asp:RangeValidator
              ID="rvBaseTicketPrice"
              runat="server"
              ControlToValidate="txtBaseTicketPrice"
              ErrorMessage="Base ticket price must be greater than zero."
              CssClass="field-error"
              ValidationGroup="ShowtimesGroup"
              Display="Dynamic"
              Type="Double"
              MinimumValue="0.01"
              MaximumValue="9999999"
            />
          </div>
          <div class="field-span-12">
            <label class="field-label" for="<%= ddlMovie.ClientID %>"
              >Movie</label
            >
            <asp:DropDownList
              ID="ddlMovie"
              runat="server"
              CssClass="select-input"
            />
            <asp:RequiredFieldValidator
              ID="rfvMovie"
              runat="server"
              ControlToValidate="ddlMovie"
              ErrorMessage="Select a movie."
              CssClass="field-error"
              ValidationGroup="ShowtimesGroup"
              Display="Dynamic"
              InitialValue=""
            />
          </div>
          <div class="field-span-12">
            <label class="field-label" for="<%= ddlHall.ClientID %>"
              >Hall</label
            >
            <asp:DropDownList
              ID="ddlHall"
              runat="server"
              CssClass="select-input"
            />
            <asp:RequiredFieldValidator
              ID="rfvHall"
              runat="server"
              ControlToValidate="ddlHall"
              ErrorMessage="Select a hall."
              CssClass="field-error"
              ValidationGroup="ShowtimesGroup"
              Display="Dynamic"
              InitialValue=""
            />
          </div>
          <div class="field-span-12">
            <label class="field-label" for="<%= ddlHolidayPricing.ClientID %>"
              >Holiday Pricing</label
            >
            <asp:DropDownList
              ID="ddlHolidayPricing"
              runat="server"
              CssClass="select-input"
            />
          </div>
          <div class="field-span-6">
            <label class="field-label" for="<%= txtShowDate.ClientID %>"
              >Show Date</label
            >
            <asp:TextBox
              ID="txtShowDate"
              runat="server"
              CssClass="text-input"
              TextMode="Date"
            />
            <asp:RequiredFieldValidator
              ID="rfvShowDate"
              runat="server"
              ControlToValidate="txtShowDate"
              ErrorMessage="Show date is required."
              CssClass="field-error"
              ValidationGroup="ShowtimesGroup"
              Display="Dynamic"
            />
          </div>
          <div class="field-span-6">
            <label class="field-label" for="<%= txtShowTime.ClientID %>"
              >Show Time (HH:MM)</label
            >
            <asp:TextBox
              ID="txtShowTime"
              runat="server"
              CssClass="text-input"
              MaxLength="8"
              placeholder="18:30"
            />
            <asp:RequiredFieldValidator
              ID="rfvShowTime"
              runat="server"
              ControlToValidate="txtShowTime"
              ErrorMessage="Show time is required."
              CssClass="field-error"
              ValidationGroup="ShowtimesGroup"
              Display="Dynamic"
            />
            <asp:RegularExpressionValidator
              ID="revShowTime"
              runat="server"
              ControlToValidate="txtShowTime"
              ErrorMessage="Enter time as HH:MM or HH:MM:SS."
              CssClass="field-error"
              ValidationGroup="ShowtimesGroup"
              Display="Dynamic"
              ValidationExpression="^([01]\d|2[0-3]):[0-5]\d(:[0-5]\d)?$"
            />
          </div>
          <div class="field-span-12">
            <label class="field-label" for="<%= ddlShowStatus.ClientID %>"
              >Show Status</label
            >
            <asp:DropDownList
              ID="ddlShowStatus"
              runat="server"
              CssClass="select-input"
            >
              <asp:ListItem Text="Scheduled" Value="Scheduled" />
              <asp:ListItem Text="Ongoing" Value="Ongoing" />
              <asp:ListItem Text="Completed" Value="Completed" />
              <asp:ListItem Text="Cancelled" Value="Cancelled" />
            </asp:DropDownList>
          </div>
        </div>
        <div class="action-row">
          <asp:Button
            ID="btnSave"
            runat="server"
            Text="Add Showtime"
            CssClass="btn btn-primary"
            ValidationGroup="ShowtimesGroup"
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
        <h2 class="card-title">Scheduled Showtimes</h2>
        <p class="card-subtitle">
          Each row shows the movie, the assigned hall, the schedule, and the
          active pricing configuration.
        </p>
        <div class="table-responsive">
          <asp:GridView
            ID="gvShowtimes"
            runat="server"
            AutoGenerateColumns="False"
            CssClass="table table-striped table-hover app-gridview"
            OnRowCommand="gvShowtimes_RowCommand"
            EmptyDataText="No showtime records found."
          >
            <Columns>
              <asp:BoundField DataField="ShowtimeID" HeaderText="Showtime ID" />
              <asp:BoundField DataField="MovieTitle" HeaderText="Movie" />
              <asp:BoundField DataField="HallName" HeaderText="Hall" />
              <asp:BoundField
                DataField="HolidayName"
                HeaderText="Holiday Pricing"
              />
              <asp:BoundField DataField="ShowDate" HeaderText="Show Date" />
              <asp:BoundField DataField="ShowTime" HeaderText="Show Time" />
              <asp:BoundField
                DataField="BaseTicketPrice"
                HeaderText="Base Price"
              />
              <asp:BoundField DataField="ShowStatus" HeaderText="Status" />
              <asp:TemplateField HeaderText="Actions">
                <ItemTemplate>
                  <div class="grid-actions">
                    <asp:LinkButton
                      ID="btnEditRow"
                      runat="server"
                      Text="Edit"
                      CommandName="SelectShowtime"
                      CommandArgument='<%# Eval("ShowtimeID") %>'
                      CssClass="btn btn-sm btn-outline-primary"
                      CausesValidation="false"
                    />
                    <asp:LinkButton
                      ID="btnDeleteRow"
                      runat="server"
                      Text="Delete"
                      CommandName="DeleteShowtime"
                      CommandArgument='<%# Eval("ShowtimeID") %>'
                      CssClass="btn btn-sm btn-outline-danger"
                      CausesValidation="false"
                      OnClientClick="return confirm('Delete this showtime record?');"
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
