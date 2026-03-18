<%@ Page Title="Home Page" Language="C#" MasterPageFile="~/Site.Master"
AutoEventWireup="true" CodeBehind="Default.aspx.cs"
Inherits="KumariCinemas._Default" %>

<asp:Content ID="HeadExtra" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="BodyContent" ContentPlaceHolderID="MainContent" runat="server">
<main class="dashboard-page">

  <!-- ═══ HERO BANNER ═══════════════════════════════════════════════════════ -->
  <section class="dash-hero">
    <div class="dash-hero-left">
      <div class="dash-eyebrow">
        <span class="dash-eyebrow-dot"></span>
        Cinema Operations Portal
      </div>
      <h1 class="dash-title">Kumari Cinemas</h1>
      <p class="dash-subtitle">
        Full-stack database administration — manage users, theaters, halls,
        movies, showtimes, tickets and run analytical reports all in one place.
      </p>
      <div class="hero-action-row">
        <a class="btn btn-primary btn-hero" href="Users.aspx">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
          Manage Users
        </a>
        <a class="btn btn-outline-light btn-hero" href="Showtimes.aspx">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
          Manage Showtimes
        </a>
        <a class="btn btn-ghost btn-hero" href="MovieOccupancy.aspx">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16"><line x1="18" y1="20" x2="18" y2="10"/><line x1="12" y1="20" x2="12" y2="4"/><line x1="6" y1="20" x2="6" y2="14"/></svg>
          View Reports
        </a>
      </div>
    </div>
    <div class="dash-hero-right">
      <div class="stat-grid">
        <div class="stat-tile tile-blue">
          <div class="stat-tile-icon">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M23 21v-2a4 4 0 0 0-3-3.87"/><path d="M16 3.13a4 4 0 0 1 0 7.75"/></svg>
          </div>
          <div class="stat-tile-body">
            <span class="stat-tile-num" data-target="<asp:Literal ID='litUserTarget' runat='server' Text='0' />">
              <asp:Label ID="lblUserCount" runat="server" Text="0" />
            </span>
            <span class="stat-tile-label">Registered Users</span>
          </div>
          <a href="Users.aspx" class="stat-tile-link">View all →</a>
        </div>
        <div class="stat-tile tile-green">
          <div class="stat-tile-icon">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="2" width="20" height="20" rx="2"/><line x1="7" y1="2" x2="7" y2="22"/><line x1="17" y1="2" x2="17" y2="22"/><line x1="2" y1="12" x2="22" y2="12"/></svg>
          </div>
          <div class="stat-tile-body">
            <span class="stat-tile-num"><asp:Label ID="lblMovieCount" runat="server" Text="0" /></span>
            <span class="stat-tile-label">Movies in Catalog</span>
          </div>
          <a href="Movies.aspx" class="stat-tile-link">View all →</a>
        </div>
        <div class="stat-tile tile-orange">
          <div class="stat-tile-icon">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
          </div>
          <div class="stat-tile-body">
            <span class="stat-tile-num"><asp:Label ID="lblShowtimeCount" runat="server" Text="0" /></span>
            <span class="stat-tile-label">Active Showtimes</span>
          </div>
          <a href="Showtimes.aspx" class="stat-tile-link">View all →</a>
        </div>
        <div class="stat-tile tile-purple">
          <div class="stat-tile-icon">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 12V22H4V12"/><path d="M22 7H2v5h20V7z"/><path d="M12 22V7"/><path d="M12 7H7.5a2.5 2.5 0 0 1 0-5C11 2 12 7 12 7z"/><path d="M12 7h4.5a2.5 2.5 0 0 0 0-5C13 2 12 7 12 7z"/></svg>
          </div>
          <div class="stat-tile-body">
            <span class="stat-tile-num"><asp:Label ID="lblTicketCount" runat="server" Text="0" /></span>
            <span class="stat-tile-label">Total Tickets</span>
          </div>
          <a href="Tickets.aspx" class="stat-tile-link">View all →</a>
        </div>
        <div class="stat-tile tile-teal">
          <div class="stat-tile-icon">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><polyline points="9 22 9 12 15 12 15 22"/></svg>
          </div>
          <div class="stat-tile-body">
            <span class="stat-tile-num"><asp:Label ID="lblTheaterCount" runat="server" Text="0" /></span>
            <span class="stat-tile-label">Theater Venues</span>
          </div>
          <a href="TheaterCityHall.aspx" class="stat-tile-link">View all →</a>
        </div>
        <div class="stat-tile tile-rose">
          <div class="stat-tile-icon">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/><rect x="14" y="14" width="7" height="7"/><rect x="3" y="14" width="7" height="7"/></svg>
          </div>
          <div class="stat-tile-body">
            <span class="stat-tile-num"><asp:Label ID="lblHallCount" runat="server" Text="0" /></span>
            <span class="stat-tile-label">Screening Halls</span>
          </div>
          <a href="TheaterCityHall.aspx" class="stat-tile-link">View all →</a>
        </div>
      </div>
    </div>
  </section>

  <!-- ═══ STATUS BANNER ══════════════════════════════════════════════════════ -->
  <asp:Panel ID="pnlDashboardStatus" runat="server" Visible="false"
      CssClass="status-banner status-warning mt-4">
    <asp:Label ID="lblDashboardStatus" runat="server" />
  </asp:Panel>

  <!-- ═══ OCCUPANCY SPOTLIGHT ═══════════════════════════════════════════════ -->
  <section class="spotlight-section">
    <h2 class="section-heading">
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="20" height="20">
        <polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/>
      </svg>
      Live Occupancy Spotlight
    </h2>
    <div class="occ-spotlight-grid">
      <asp:Repeater ID="rptOccupancy" runat="server" OnItemDataBound="rptOccupancy_ItemDataBound">
        <ItemTemplate>
          <div class="occ-spot-card">
            <div class="occ-spot-rank"><%# Container.ItemIndex + 1 %></div>
            <div class="occ-spot-info">
              <div class="occ-spot-theater"><%# Eval("TheaterName") %></div>
              <div class="occ-spot-movie"><%# Eval("MovieTitle") %></div>
              <div class="occ-spot-hall"><%# Eval("HallName") %> · <%# Eval("CityLocation") %></div>
            </div>
            <div class="occ-spot-pct-col">
              <div class="occ-spot-bar-wrap">
                <asp:Panel ID="pnlOccSpotBar" runat="server" CssClass="occ-spot-bar"></asp:Panel>
              </div>
              <span class="occ-spot-pct-label"><%# string.Format("{0:N1}", Eval("OccupancyPct")) %>%</span>
            </div>
          </div>
        </ItemTemplate>
      </asp:Repeater>
      <asp:Panel ID="pnlNoOccupancy" runat="server" Visible="false">
        <div class="occ-spot-empty">No paid ticket data available yet.</div>
      </asp:Panel>
    </div>
    <div class="spotlight-footer">
      <a href="MovieOccupancy.aspx" class="btn btn-outline-primary btn-sm">Full Occupancy Report →</a>
    </div>
  </section>

  <!-- ═══ MODULE CARDS ═══════════════════════════════════════════════════════ -->
  <section class="module-section">
    <h2 class="section-heading">
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="20" height="20">
        <rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/>
        <rect x="14" y="14" width="7" height="7"/><rect x="3" y="14" width="7" height="7"/>
      </svg>
      Data Management
    </h2>
    <div class="module-grid">
      <a class="module-card mc-blue" href="Users.aspx">
        <div class="mc-icon">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
        </div>
        <div class="mc-body">
          <div class="mc-title">Users</div>
          <div class="mc-desc">Manage customer accounts and contact details</div>
        </div>
        <div class="mc-arrow">→</div>
      </a>
      <a class="module-card mc-teal" href="TheaterCityHall.aspx">
        <div class="mc-icon">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><polyline points="9 22 9 12 15 12 15 22"/></svg>
        </div>
        <div class="mc-body">
          <div class="mc-title">Theater &amp; Hall</div>
          <div class="mc-desc">Venues, cities, halls and their capacities</div>
        </div>
        <div class="mc-arrow">→</div>
      </a>
      <a class="module-card mc-green" href="Movies.aspx">
        <div class="mc-icon">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="2" width="20" height="20" rx="2"/><line x1="7" y1="2" x2="7" y2="22"/><line x1="17" y1="2" x2="17" y2="22"/><line x1="2" y1="12" x2="22" y2="12"/></svg>
        </div>
        <div class="mc-body">
          <div class="mc-title">Movies</div>
          <div class="mc-desc">Film catalog, genres, languages and duration</div>
        </div>
        <div class="mc-arrow">→</div>
      </a>
      <a class="module-card mc-orange" href="Showtimes.aspx">
        <div class="mc-icon">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
        </div>
        <div class="mc-body">
          <div class="mc-title">Showtimes</div>
          <div class="mc-desc">Schedule shows with halls, pricing and status</div>
        </div>
        <div class="mc-arrow">→</div>
      </a>
      <a class="module-card mc-purple" href="Tickets.aspx">
        <div class="mc-icon">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 12V22H4V12"/><path d="M22 7H2v5h20V7z"/><path d="M12 22V7"/></svg>
        </div>
        <div class="mc-body">
          <div class="mc-title">Tickets</div>
          <div class="mc-desc">Ticket records, seat numbers and payment status</div>
        </div>
        <div class="mc-arrow">→</div>
      </a>
    </div>
  </section>

  <!-- ═══ ANALYTICS REPORT CARDS ════════════════════════════════════════════ -->
  <section class="module-section">
    <h2 class="section-heading">
      <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="20" height="20">
        <line x1="18" y1="20" x2="18" y2="10"/><line x1="12" y1="20" x2="12" y2="4"/>
        <line x1="6" y1="20" x2="6" y2="14"/><line x1="2" y1="20" x2="22" y2="20"/>
      </svg>
      Analytics &amp; Reports
    </h2>
    <div class="module-grid module-grid-reports">
      <a class="module-card mc-report-blue" href="UserTicket.aspx">
        <div class="mc-icon">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 7H4a2 2 0 0 0-2 2v10a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V9a2 2 0 0 0-2-2z"/><path d="M16 3H8a2 2 0 0 0-2 2v2h12V5a2 2 0 0 0-2-2z"/></svg>
        </div>
        <div class="mc-body">
          <div class="mc-title">User Ticket History</div>
          <div class="mc-desc">View a user's ticket purchases for the last 6 months — movie, hall, seat and spend summary</div>
          <div class="mc-sql-chip">SQL: USERS ⋈ BOOKING ⋈ TICKET ⋈ SHOWTIME ⋈ MOVIE ⋈ HALL ⋈ THEATER</div>
        </div>
        <div class="mc-arrow">→</div>
      </a>
      <a class="module-card mc-report-teal" href="TheaterCityHallMovie.aspx">
        <div class="mc-icon">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/></svg>
        </div>
        <div class="mc-body">
          <div class="mc-title">Theater Movie Schedule</div>
          <div class="mc-desc">For any theater, see each hall's movie schedule with showtime details and ticket sales count</div>
          <div class="mc-sql-chip">SQL: THEATER ⋈ HALL ⋈ SHOWTIME ⋈ MOVIE + TICKET subquery</div>
        </div>
        <div class="mc-arrow">→</div>
      </a>
      <a class="module-card mc-report-purple" href="MovieOccupancy.aspx">
        <div class="mc-icon">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="18" y1="20" x2="18" y2="10"/><line x1="12" y1="20" x2="12" y2="4"/><line x1="6" y1="20" x2="6" y2="14"/></svg>
        </div>
        <div class="mc-body">
          <div class="mc-title">Seat Occupancy Performer</div>
          <div class="mc-desc">Top 3 theaters with the highest paid-ticket occupancy % for any selected movie</div>
          <div class="mc-sql-chip">SQL: MOVIE ⋈ SHOWTIME ⋈ HALL ⋈ THEATER + COUNT(PAID) / CAPACITY</div>
        </div>
        <div class="mc-arrow">→</div>
      </a>
    </div>
  </section>

</main>
</asp:Content>
