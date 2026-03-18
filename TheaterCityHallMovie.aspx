<%@ Page Title="Theater Movie & Showtime Report" Language="C#"
MasterPageFile="~/Site.Master" AutoEventWireup="true"
CodeBehind="TheaterCityHallMovie.aspx.cs"
Inherits="KumariCinemas.TheaterCityHallMovie" %>

<asp:Content ID="HeadExtra" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
  <div class="report-page">
    <!-- Page Header -->
    <div class="report-header report-header-teal">
      <div class="report-header-icon">
        <svg
          viewBox="0 0 24 24"
          fill="none"
          stroke="currentColor"
          stroke-width="2"
        >
          <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z" />
          <polyline points="9 22 9 12 15 12 15 22" />
        </svg>
      </div>
      <div>
        <div class="report-eyebrow">Analytics Report</div>
        <h1 class="report-title">Theater, City & Hall — Movie Schedule</h1>
        <p class="report-subtitle">
          Select a theater to view its halls, every movie currently or
          previously scheduled, showtime details, and live ticket sales count.
        </p>
      </div>
    </div>

    <!-- Filter Card -->
    <div class="report-filter-card">
      <h2 class="filter-heading">Select a Theater</h2>
      <div class="filter-row">
        <div class="filter-field">
          <label class="field-label" for="ddlTheater">Theater</label>
          <asp:DropDownList
            ID="ddlTheater"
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
        ID="rfvTheater"
        runat="server"
        ControlToValidate="ddlTheater"
        InitialValue=""
        CssClass="field-error"
        ErrorMessage="Please select a theater."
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
      <!-- Theater Detail Card -->
      <div class="venue-card">
        <div class="venue-icon">
          <svg
            viewBox="0 0 24 24"
            fill="none"
            stroke="currentColor"
            stroke-width="2"
          >
            <polygon points="23 7 16 12 23 17 23 7" />
            <rect x="1" y="5" width="15" height="14" rx="2" ry="2" />
          </svg>
        </div>
        <div class="venue-details">
          <h2 class="venue-name">
            <asp:Label ID="lblTheaterName" runat="server" />
          </h2>
          <div class="venue-meta">
            <span class="venue-meta-tag">
              <svg
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="2"
                width="14"
                height="14"
              >
                <path d="M21 10c0 7-9 13-9 13S3 17 3 10a9 9 0 1 1 18 0z" />
                <circle cx="12" cy="10" r="3" />
              </svg>
              <asp:Label ID="lblTheaterCity" runat="server" />
            </span>
            <span class="venue-meta-tag">
              <svg
                viewBox="0 0 24 24"
                fill="none"
                stroke="currentColor"
                stroke-width="2"
                width="14"
                height="14"
              >
                <path
                  d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07A19.5 19.5 0 0 1 4.69 14 19.79 19.79 0 0 1 1.61 5.36 2 2 0 0 1 3.6 3h3a2 2 0 0 1 2 1.72c.127.96.361 1.903.7 2.81a2 2 0 0 1-.45 2.11L7.91 10.9a16 16 0 0 0 6.18 6.18l.92-.92a2 2 0 0 1 2.11-.45c.907.339 1.85.573 2.81.7A2 2 0 0 1 22 18.4z"
                />
              </svg>
              <asp:Label ID="lblTheaterContact" runat="server" />
            </span>
          </div>
        </div>
        <div class="venue-stats-row">
          <div class="venue-stat">
            <span class="venue-stat-num"
              ><asp:Label ID="lblHallCount" runat="server" Text="0"
            /></span>
            <span class="venue-stat-label">Halls</span>
          </div>
          <div class="venue-stat">
            <span class="venue-stat-num"
              ><asp:Label ID="lblShowtimeCount" runat="server" Text="0"
            /></span>
            <span class="venue-stat-label">Showtimes</span>
          </div>
          <div class="venue-stat">
            <span class="venue-stat-num"
              ><asp:Label ID="lblTotalTickets" runat="server" Text="0"
            /></span>
            <span class="venue-stat-label">Tickets Sold</span>
          </div>
        </div>
      </div>

      <!-- Showtimes Grid -->
      <div class="grid-card report-grid-card">
        <div class="grid-card-header">
          <h3 class="grid-card-title">Movie & Showtime Schedule</h3>
          <span class="badge-count"
            ><asp:Label ID="lblRowCount" runat="server" Text="0" />
            records</span
          >
        </div>
        <div class="table-responsive">
          <asp:GridView
            ID="gvSchedule"
            runat="server"
            CssClass="app-gridview table table-hover"
            AutoGenerateColumns="false"
            GridLines="None"
            EmptyDataText="No showtimes found for this theater."
          >
            <Columns>
              <asp:BoundField DataField="HallName" HeaderText="Hall" />
              <asp:BoundField
                DataField="HallCapacity"
                HeaderText="Capacity"
                HeaderStyle-CssClass="col-sm"
              />
              <asp:BoundField
                DataField="HallType"
                HeaderText="Type"
                HeaderStyle-CssClass="col-sm"
              />
              <asp:BoundField DataField="MovieTitle" HeaderText="Movie" />
              <asp:BoundField
                DataField="Language"
                HeaderText="Language"
                HeaderStyle-CssClass="col-sm"
              />
              <asp:BoundField
                DataField="Genre"
                HeaderText="Genre"
                HeaderStyle-CssClass="col-sm"
              />
              <asp:BoundField
                DataField="Duration"
                HeaderText="Duration (min)"
                HeaderStyle-CssClass="col-sm"
              />
              <asp:BoundField
                DataField="ShowDate"
                HeaderText="Show Date"
                HeaderStyle-CssClass="col-sm"
              />
              <asp:BoundField
                DataField="ShowTime"
                HeaderText="Time"
                HeaderStyle-CssClass="col-sm"
              />
              <asp:BoundField
                DataField="BaseTicketPrice"
                HeaderText="Price (Rs)"
                DataFormatString="{0:N2}"
                HeaderStyle-CssClass="col-sm"
              />
              <asp:BoundField
                DataField="TicketsSold"
                HeaderText="Tickets Sold"
                HeaderStyle-CssClass="col-sm"
              />
              <asp:TemplateField HeaderText="Show Status">
                <ItemTemplate>
                  <span
                    class="show-status-pill ss-<%# GetShowStatusClass(Eval("ShowStatus")) %>"
                  >
                    <%# Eval("ShowStatus") %>
                  </span>
                </ItemTemplate>
              </asp:TemplateField>
              <asp:TemplateField HeaderText="Hall Status">
                <ItemTemplate>
                  <span
                    class="hall-status-pill hs-<%# GetHallStatusClass(Eval("HallStatus")) %>"
                  >
                    <%# Eval("HallStatus") %>
                  </span>
                </ItemTemplate>
              </asp:TemplateField>
            </Columns>
          </asp:GridView>
        </div>
      </div>
    </asp:Panel>
  </div>
</asp:Content>
