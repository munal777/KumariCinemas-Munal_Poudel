<%@ Page Title="Tickets" Language="C#" MasterPageFile="~/Site.Master"
AutoEventWireup="true" CodeBehind="Tickets.aspx.cs"
Inherits="KumariCinemas.Tickets" %>

<asp:Content
  ID="TicketsContent"
  ContentPlaceHolderID="MainContent"
  runat="server"
>
  <main class="crud-page">
    <section class="page-header">
      <h1>Ticket Details</h1>
      <p>
        Maintain ticket purchases with linked bookings and showtimes, plus seat,
        amount, booking timestamp, and ticket status.
      </p>
    </section>

    <asp:Panel ID="pnlStatus" runat="server" Visible="false">
      <asp:Label ID="lblStatus" runat="server" />
    </asp:Panel>

    <asp:ValidationSummary
      ID="vsTickets"
      runat="server"
      CssClass="status-banner status-error validation-summary"
      ValidationGroup="TicketsGroup"
    />

    <section class="crud-layout">
      <article class="form-card">
        <h2 class="card-title">Ticket Form</h2>
        <asp:HiddenField ID="hfCurrentTicketId" runat="server" />
        <div class="form-grid">
          <div class="field-span-6">
            <label class="field-label" for="<%= txtTicketId.ClientID %>"
              >Ticket ID</label
            >
            <asp:TextBox
              ID="txtTicketId"
              runat="server"
              CssClass="text-input"
              TextMode="Number"
            />
            <asp:RequiredFieldValidator
              ID="rfvTicketId"
              runat="server"
              ControlToValidate="txtTicketId"
              ErrorMessage="Ticket ID is required."
              CssClass="field-error"
              ValidationGroup="TicketsGroup"
              Display="Dynamic"
            />
          </div>
          <div class="field-span-6">
            <label class="field-label" for="<%= txtTotalAmount.ClientID %>"
              >Total Amount</label
            >
            <asp:TextBox
              ID="txtTotalAmount"
              runat="server"
              CssClass="text-input"
              TextMode="Number"
            />
            <asp:RequiredFieldValidator
              ID="rfvTotalAmount"
              runat="server"
              ControlToValidate="txtTotalAmount"
              ErrorMessage="Total amount is required."
              CssClass="field-error"
              ValidationGroup="TicketsGroup"
              Display="Dynamic"
            />
            <asp:RangeValidator
              ID="rvTotalAmount"
              runat="server"
              ControlToValidate="txtTotalAmount"
              ErrorMessage="Total amount must be greater than zero."
              CssClass="field-error"
              ValidationGroup="TicketsGroup"
              Display="Dynamic"
              Type="Double"
              MinimumValue="0.01"
              MaximumValue="9999999"
            />
          </div>
          <div class="field-span-12">
            <label class="field-label" for="<%= ddlBooking.ClientID %>"
              >Booking</label
            >
            <asp:DropDownList
              ID="ddlBooking"
              runat="server"
              CssClass="select-input"
            />
            <asp:RequiredFieldValidator
              ID="rfvBooking"
              runat="server"
              ControlToValidate="ddlBooking"
              ErrorMessage="Select a booking."
              CssClass="field-error"
              ValidationGroup="TicketsGroup"
              Display="Dynamic"
              InitialValue=""
            />
          </div>
          <div class="field-span-12">
            <label class="field-label" for="<%= ddlShowtime.ClientID %>"
              >Showtime</label
            >
            <asp:DropDownList
              ID="ddlShowtime"
              runat="server"
              CssClass="select-input"
            />
            <asp:RequiredFieldValidator
              ID="rfvShowtime"
              runat="server"
              ControlToValidate="ddlShowtime"
              ErrorMessage="Select a showtime."
              CssClass="field-error"
              ValidationGroup="TicketsGroup"
              Display="Dynamic"
              InitialValue=""
            />
          </div>
          <div class="field-span-6">
            <label class="field-label" for="<%= txtSeatNo.ClientID %>"
              >Seat No</label
            >
            <asp:TextBox
              ID="txtSeatNo"
              runat="server"
              CssClass="text-input"
              MaxLength="10"
            />
            <asp:RequiredFieldValidator
              ID="rfvSeatNo"
              runat="server"
              ControlToValidate="txtSeatNo"
              ErrorMessage="Seat number is required."
              CssClass="field-error"
              ValidationGroup="TicketsGroup"
              Display="Dynamic"
            />
          </div>
          <div class="field-span-6">
            <label class="field-label" for="<%= ddlTicketStatus.ClientID %>"
              >Ticket Status</label
            >
            <asp:DropDownList
              ID="ddlTicketStatus"
              runat="server"
              CssClass="select-input"
            >
              <asp:ListItem Text="Booked" Value="Booked" />
              <asp:ListItem Text="Paid" Value="Paid" />
              <asp:ListItem Text="Cancelled" Value="Cancelled" />
            </asp:DropDownList>
          </div>
          <div class="field-span-12">
            <label class="field-label" for="<%= txtBookingTime.ClientID %>"
              >Booking Time</label
            >
            <asp:TextBox
              ID="txtBookingTime"
              runat="server"
              CssClass="text-input"
              TextMode="DateTimeLocal"
            />
          </div>
        </div>
        <div class="action-row">
          <asp:Button
            ID="btnSave"
            runat="server"
            Text="Add Ticket"
            CssClass="btn btn-primary"
            ValidationGroup="TicketsGroup"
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
        <h2 class="card-title">Ticket Records</h2>
        <p class="card-subtitle">
          Edit existing tickets or remove them directly from the list.
        </p>
        <div class="table-responsive">
          <asp:GridView
            ID="gvTickets"
            runat="server"
            AutoGenerateColumns="False"
            CssClass="table table-striped table-hover app-gridview"
            OnRowCommand="gvTickets_RowCommand"
            EmptyDataText="No ticket records found."
          >
            <Columns>
              <asp:BoundField DataField="TicketID" HeaderText="Ticket ID" />
              <asp:BoundField DataField="BookingInfo" HeaderText="Booking" />
              <asp:BoundField DataField="ShowtimeInfo" HeaderText="Showtime" />
              <asp:BoundField DataField="SeatNo" HeaderText="Seat No" />
              <asp:BoundField
                DataField="BookingTime"
                HeaderText="Booking Time"
              />
              <asp:BoundField
                DataField="TotalAmount"
                HeaderText="Total Amount"
              />
              <asp:BoundField DataField="TicketStatus" HeaderText="Status" />
              <asp:TemplateField HeaderText="Actions">
                <ItemTemplate>
                  <div class="grid-actions">
                    <asp:LinkButton
                      ID="btnEditRow"
                      runat="server"
                      Text="Edit"
                      CommandName="SelectTicket"
                      CommandArgument='<%# Eval("TicketID") %>'
                      CssClass="btn btn-sm btn-outline-primary"
                      CausesValidation="false"
                    />
                    <asp:LinkButton
                      ID="btnDeleteRow"
                      runat="server"
                      Text="Delete"
                      CommandName="DeleteTicket"
                      CommandArgument='<%# Eval("TicketID") %>'
                      CssClass="btn btn-sm btn-outline-danger"
                      CausesValidation="false"
                      OnClientClick="return confirm('Delete this ticket record?');"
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
