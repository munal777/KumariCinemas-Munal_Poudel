<%@ Page Title="Movie Occupancy Performer Report" Language="C#" MasterPageFile="~/Site.Master"
    AutoEventWireup="true" CodeBehind="MovieOccupancy.aspx.cs" Inherits="KumariCinemas.MovieOccupancy" %>

<asp:Content ID="HeadExtra" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
  <div class="report-page">

    <!-- Page Header -->
    <div class="report-header report-header-purple">
      <div class="report-header-icon">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
          <line x1="18" y1="20" x2="18" y2="10"/>
          <line x1="12" y1="20" x2="12" y2="4"/>
          <line x1="6"  y1="20" x2="6"  y2="14"/>
          <line x1="2"  y1="20" x2="22" y2="20"/>
        </svg>
      </div>
      <div>
        <div class="report-eyebrow">Analytics Report</div>
        <h1 class="report-title">Movie — Theater Occupancy Performer</h1>
        <p class="report-subtitle">
          Select a movie to see the <strong>top 3 theaters</strong> with the highest seat
          occupancy percentage, calculated from <em>paid tickets only</em> relative to hall capacity.
        </p>
      </div>
    </div>

    <!-- Filter Card -->
    <div class="report-filter-card">
      <h2 class="filter-heading">Select a Movie</h2>
      <div class="filter-row">
        <div class="filter-field">
          <label class="field-label" for="ddlMovie">Movie</label>
          <asp:DropDownList ID="ddlMovie" runat="server" CssClass="select-input" />
        </div>
        <div class="filter-actions">
          <asp:Button ID="btnSearch" runat="server" Text="Generate Report"
              CssClass="btn btn-primary" OnClick="btnSearch_Click" />
          <asp:Button ID="btnClear" runat="server" Text="Clear"
              CssClass="btn btn-outline-secondary" OnClick="btnClear_Click"
              CausesValidation="false" />
        </div>
      </div>
      <asp:RequiredFieldValidator ID="rfvMovie" runat="server"
          ControlToValidate="ddlMovie" InitialValue=""
          CssClass="field-error" ErrorMessage="Please select a movie." Display="Dynamic" />
    </div>

    <!-- Status Banner -->
    <asp:Panel ID="pnlStatus" runat="server" Visible="false" CssClass="status-banner status-warning">
      <asp:Label ID="lblStatus" runat="server" />
    </asp:Panel>

    <!-- Results Section -->
    <asp:Panel ID="pnlResults" runat="server" Visible="false">

      <!-- Movie Detail Card -->
      <div class="movie-detail-card">
        <div class="movie-detail-poster">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" width="56" height="56">
            <rect x="2" y="2" width="20" height="20" rx="2.18" ry="2.18"/>
            <line x1="7" y1="2" x2="7" y2="22"/><line x1="17" y1="2" x2="17" y2="22"/>
            <line x1="2" y1="12" x2="22" y2="12"/>
            <line x1="2" y1="7" x2="7" y2="7"/><line x1="17" y1="7" x2="22" y2="7"/>
            <line x1="2" y1="17" x2="7" y2="17"/><line x1="17" y1="17" x2="22" y2="17"/>
          </svg>
        </div>
        <div class="movie-detail-info">
          <h2 class="movie-detail-title"><asp:Label ID="lblMovieTitle" runat="server" /></h2>
          <div class="movie-detail-tags">
            <span class="movie-tag"><asp:Label ID="lblMovieGenre" runat="server" /></span>
            <span class="movie-tag"><asp:Label ID="lblMovieLanguage" runat="server" /></span>
            <span class="movie-tag"><asp:Label ID="lblMovieDuration" runat="server" /> min</span>
          </div>
        </div>
        <div class="movie-paid-stat">
          <span class="paid-stat-num"><asp:Label ID="lblTotalPaidTickets" runat="server" Text="0" /></span>
          <span class="paid-stat-label">Total Paid Tickets</span>
        </div>
      </div>

      <!-- Occupancy Info Banner -->
      <div class="occupancy-info-banner">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="18" height="18">
          <circle cx="12" cy="12" r="10"/>
          <line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/>
        </svg>
        Occupancy % = (Paid Tickets ÷ Hall Capacity) × 100 — Only tickets with status
        <strong>Paid</strong> are counted. Halls are ranked across <em>all</em> showtimes for this movie.
      </div>

      <!-- Top 3 Podium Cards -->
      <asp:Panel ID="pnlPodium" runat="server">
        <h3 class="podium-heading">Top 3 Performance Theaters</h3>
        <div class="podium-row">
          <!-- Rank 1 -->
          <asp:Panel ID="pnlRank1" runat="server" CssClass="podium-card podium-gold" Visible="false">
            <div class="podium-rank">🥇 #1</div>
            <div class="podium-theater-name"><asp:Label ID="lblRank1Theater" runat="server" /></div>
            <div class="podium-city"><asp:Label ID="lblRank1City" runat="server" /></div>
            <div class="podium-hall"><asp:Label ID="lblRank1Hall" runat="server" /></div>
            <div class="podium-capacity">Capacity: <asp:Label ID="lblRank1Capacity" runat="server" /></div>
            <div class="podium-paid">Paid tickets: <asp:Label ID="lblRank1Paid" runat="server" /></div>
            <div class="occ-bar-wrap">
              <div class="occ-bar" id="barRank1" runat="server"></div>
            </div>
            <div class="podium-pct"><asp:Label ID="lblRank1Pct" runat="server" />%</div>
          </asp:Panel>
          <!-- Rank 2 -->
          <asp:Panel ID="pnlRank2" runat="server" CssClass="podium-card podium-silver" Visible="false">
            <div class="podium-rank">🥈 #2</div>
            <div class="podium-theater-name"><asp:Label ID="lblRank2Theater" runat="server" /></div>
            <div class="podium-city"><asp:Label ID="lblRank2City" runat="server" /></div>
            <div class="podium-hall"><asp:Label ID="lblRank2Hall" runat="server" /></div>
            <div class="podium-capacity">Capacity: <asp:Label ID="lblRank2Capacity" runat="server" /></div>
            <div class="podium-paid">Paid tickets: <asp:Label ID="lblRank2Paid" runat="server" /></div>
            <div class="occ-bar-wrap">
              <div class="occ-bar" id="barRank2" runat="server"></div>
            </div>
            <div class="podium-pct"><asp:Label ID="lblRank2Pct" runat="server" />%</div>
          </asp:Panel>
          <!-- Rank 3 -->
          <asp:Panel ID="pnlRank3" runat="server" CssClass="podium-card podium-bronze" Visible="false">
            <div class="podium-rank">🥉 #3</div>
            <div class="podium-theater-name"><asp:Label ID="lblRank3Theater" runat="server" /></div>
            <div class="podium-city"><asp:Label ID="lblRank3City" runat="server" /></div>
            <div class="podium-hall"><asp:Label ID="lblRank3Hall" runat="server" /></div>
            <div class="podium-capacity">Capacity: <asp:Label ID="lblRank3Capacity" runat="server" /></div>
            <div class="podium-paid">Paid tickets: <asp:Label ID="lblRank3Paid" runat="server" /></div>
            <div class="occ-bar-wrap">
              <div class="occ-bar" id="barRank3" runat="server"></div>
            </div>
            <div class="podium-pct"><asp:Label ID="lblRank3Pct" runat="server" />%</div>
          </asp:Panel>
        </div>
      </asp:Panel>

      <!-- Full data table -->
      <div class="grid-card report-grid-card">
        <div class="grid-card-header">
          <h3 class="grid-card-title">All Venue Occupancy Data (Top 3)</h3>
          <span class="badge-count"><asp:Label ID="lblRowCount" runat="server" Text="0" /> records</span>
        </div>
        <div class="table-responsive">
            <asp:GridView ID="gvOccupancy" runat="server" CssClass="app-gridview table table-hover"
              OnRowDataBound="gvOccupancy_RowDataBound"
              AutoGenerateColumns="false" GridLines="None"
              EmptyDataText="No paid-ticket data found for this movie across any halls.">
            <Columns>
              <asp:TemplateField HeaderText="Rank">
                <ItemTemplate><%# Container.DataItemIndex + 1 %></ItemTemplate>
              </asp:TemplateField>
              <asp:BoundField DataField="TheaterName"  HeaderText="Theater"          />
              <asp:BoundField DataField="CityLocation" HeaderText="City"             />
              <asp:BoundField DataField="HallName"     HeaderText="Hall"             />
              <asp:BoundField DataField="HallCapacity" HeaderText="Capacity"         HeaderStyle-CssClass="col-sm" />
              <asp:BoundField DataField="PaidTickets"  HeaderText="Paid Tickets"     HeaderStyle-CssClass="col-sm" />
              <asp:TemplateField HeaderText="Occupancy %">
                <ItemTemplate>
                  <div class="inline-occ">
                    <div class="inline-occ-bar-wrap">
                      <asp:Panel ID="pnlInlineOccBar" runat="server" CssClass="inline-occ-bar"></asp:Panel>
                    </div>
                    <span class="inline-occ-pct"><%# string.Format("{0:N2}", Eval("OccupancyPct")) %>%</span>
                  </div>
                </ItemTemplate>
              </asp:TemplateField>
            </Columns>
          </asp:GridView>
        </div>
      </div>

    </asp:Panel>

  </div>
</asp:Content>
