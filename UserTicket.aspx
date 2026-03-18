<%@ Page Title="User Ticket Report" Language="C#" MasterPageFile="~/Site.Master"
AutoEventWireup="true" CodeBehind="UserTicket.aspx.cs"
Inherits="KumariCinemas.UserTicket" %>

<asp:Content ID="HeadExtra" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
  <div class="report-page">
    <!-- Page Header -->
    <div class="report-header report-header-blue">
      <div class="report-header-icon">
        <svg
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          stroke-width="2"
        >
          <path
            d="M20 7H4a2 2 0 0 0-2 2v10a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V9a2 2 0 0 0-2-2z"
          />
          <path d="M16 3H8a2 2 0 0 0-2 2v2h12V5a2 2 0 0 0-2-2z" />
          <line x1="12" y1="12" x2="12" y2="16" />
          <line x1="10" y1="14" x2="14" y2="14" />
        </svg>
      </div>
      <div>
        <div class="report-eyebrow">Analytics Report</div>
        <h1 class="report-title">User Ticket History</h1>
        <p class="report-subtitle">
          Select a user to view their complete profile and all tickets purchased
          within the last 6 months, including show details and payment status.
        </p>
      </div>
    </div>

    <!-- Filter Card -->
    <div class="report-filter-card">
      <h2 class="filter-heading">Select a User</h2>
      <div class="filter-row">
        <div class="filter-field">
          <label class="field-label" for="ddlUser">User</label>
          <asp:DropDownList
            ID="ddlUser"
            runat="server"
            CssClass="select-input"
          />
        </div>
        <div class="filter-actions">
          <asp:Button
            ID="btnSearch"
            runat="server"
            Text="Generate Report"
            CssClass="btn btn-primary"
            OnClick="btnSearch_Click"
          />
          <asp:Button
            ID="btnClear"
            runat="server"
            Text="Clear"
            CssClass="btn btn-outline-secondary"
            OnClick="btnClear_Click"
            CausesValidation="false"
          />
        </div>
      </div>
      <asp:RequiredFieldValidator
        ID="rfvUser"
        runat="server"
        ControlToValidate="ddlUser"
        InitialValue=""
        CssClass="field-error"
        ErrorMessage="Please select a user."
        Display="Dynamic"
      />
    </div>

    <!-- Status Banner -->
    <asp:Panel
      ID="pnlStatus"
      runat="server"
      Visible="false"
      CssClass="status-banner status-warning"
    >
      <asp:Label ID="lblStatus" runat="server" />
    </asp:Panel>

    <!-- Results Section -->
    <asp:Panel ID="pnlResults" runat="server" Visible="false">
      <!-- User Profile Card -->
      <div class="profile-card">
        <div class="profile-avatar">
          <asp:Label ID="lblAvatarInitial" runat="server" />
        </div>
        <div class="profile-body">
          <h2 class="profile-name">
            <asp:Label ID="lblProfileName" runat="server" />
          </h2>
          <div class="profile-meta-grid">
            <div class="profile-meta-item">
              <span class="profile-meta-label">User ID</span>
              <span class="profile-meta-val"
                ><asp:Label ID="lblProfileId" runat="server"
              /></span>
            </div>
            <div class="profile-meta-item">
              <span class="profile-meta-label">Email</span>
              <span class="profile-meta-val"
                ><asp:Label ID="lblProfileEmail" runat="server"
              /></span>
            </div>
            <div class="profile-meta-item">
              <span class="profile-meta-label">Phone</span>
              <span class="profile-meta-val"
                ><asp:Label ID="lblProfilePhone" runat="server"
              /></span>
            </div>
            <div class="profile-meta-item">
              <span class="profile-meta-label">Address</span>
              <span class="profile-meta-val"
                ><asp:Label ID="lblProfileAddress" runat="server"
              /></span>
            </div>
          </div>
        </div>
        <div class="profile-stat-block">
          <span class="profile-stat-num"
            ><asp:Label ID="lblTicketTotal" runat="server" Text="0"
          /></span>
          <span class="profile-stat-label">Tickets (6 months)</span>
        </div>
      </div>

      <!-- Period Info -->
      <div class="period-badge">
        <svg
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          stroke-width="2"
          width="16"
          height="16"
        >
          <rect x="3" y="4" width="18" height="18" rx="2" ry="2" />
          <line x1="16" y1="2" x2="16" y2="6" />
          <line x1="8" y1="2" x2="8" y2="6" />
          <line x1="3" y1="10" x2="21" y2="10" />
        </svg>
        <asp:Label ID="lblPeriod" runat="server" />
      </div>

      <!-- Tickets Grid -->
      <div class="grid-card report-grid-card">
        <div class="grid-card-header">
          <h3 class="grid-card-title">Ticket Purchase History</h3>
          <span class="badge-count"
            ><asp:Label ID="lblTicketCount" runat="server" Text="0" />
            tickets</span
          >
        </div>
        <div class="table-responsive">
          <asp:GridView
            ID="gvTickets"
            runat="server"
            CssClass="app-gridview table table-hover"
            AutoGenerateColumns="false"
            EmptyDataText="No tickets found for this user in the last 6 months."
            GridLines="None"
          >
            <Columns>
              <asp:BoundField
                DataField="TicketID"
                HeaderText="Ticket #"
                HeaderStyle-CssClass="col-sm"
              />
              <asp:BoundField
                DataField="MovieTitle"
                HeaderText="Movie"
                HeaderStyle-CssClass="col-lg"
              />
              <asp:BoundField DataField="TheaterName" HeaderText="Theater" />
              <asp:BoundField
                DataField="CityLocation"
                HeaderText="City"
                HeaderStyle-CssClass="col-sm"
              />
              <asp:BoundField
                DataField="HallName"
                HeaderText="Hall"
                HeaderStyle-CssClass="col-sm"
              />
              <asp:BoundField
                DataField="ShowDate"
                HeaderText="Show Date"
                HeaderStyle-CssClass="col-sm"
              />
              <asp:BoundField
                DataField="ShowTime"
                HeaderText="Show Time"
                HeaderStyle-CssClass="col-sm"
              />
              <asp:BoundField
                DataField="SeatNo"
                HeaderText="Seat"
                HeaderStyle-CssClass="col-sm"
              />
              <asp:BoundField
                DataField="TotalAmount"
                HeaderText="Amount (Rs)"
                DataFormatString="{0:N2}"
                HeaderStyle-CssClass="col-sm"
              />
              <asp:BoundField
                DataField="BookingTime"
                HeaderText="Booked On"
                DataFormatString="{0:yyyy-MM-dd HH:mm}"
              />
              <asp:TemplateField HeaderText="Status">
                <ItemTemplate>
                  <span class='ticket-status-pill <%# GetStatusClass(Eval("TicketStatus")) %>'>
                    <%# Eval("TicketStatus") %>
                  </span>
                </ItemTemplate>
              </asp:TemplateField>
            </Columns>
          </asp:GridView>
        </div>
      </div>

      <!-- Spend Summary -->
      <div class="summary-row">
        <div class="summary-stat-card accent-green">
          <span class="summary-stat-label">Total Spent</span>
          <span class="summary-stat-val"
            >Rs <asp:Label ID="lblTotalSpent" runat="server" Text="0.00"
          /></span>
        </div>
        <div class="summary-stat-card accent-blue">
          <span class="summary-stat-label">Paid Tickets</span>
          <span class="summary-stat-val"
            ><asp:Label ID="lblPaidCount" runat="server" Text="0"
          /></span>
        </div>
        <div class="summary-stat-card accent-orange">
          <span class="summary-stat-label">Booked / Pending</span>
          <span class="summary-stat-val"
            ><asp:Label ID="lblBookedCount" runat="server" Text="0"
          /></span>
        </div>
        <div class="summary-stat-card accent-red">
          <span class="summary-stat-label">Cancelled</span>
          <span class="summary-stat-val"
            ><asp:Label ID="lblCancelledCount" runat="server" Text="0"
          /></span>
        </div>
      </div>
    </asp:Panel>
  </div>
</asp:Content>
