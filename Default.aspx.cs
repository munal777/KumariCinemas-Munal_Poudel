using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using KumariCinemas.Infrastructure;
using Oracle.ManagedDataAccess.Client;

namespace KumariCinemas
{
    public partial class _Default : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                LoadDashboardMetrics();
                LoadOccupancySpotlight();
            }
        }

        private void LoadDashboardMetrics()
        {
            try
            {
                lblUserCount.Text = GetCount("USERS");
                lblMovieCount.Text = GetCount("MOVIE");
                lblShowtimeCount.Text = GetCount("SHOWTIME");
                lblTicketCount.Text = GetCount("TICKET");
                lblTheaterCount.Text = GetCount("THEATER");
                lblHallCount.Text = GetCount("HALL");
                pnlDashboardStatus.Visible = false;
            }
            catch (Exception ex)
            {
                pnlDashboardStatus.Visible = true;
                lblDashboardStatus.Text = "Dashboard metrics could not be loaded. " + ex.Message;
            }
        }

        private void LoadOccupancySpotlight()
        {
            try
            {
                string sql = @"
                    SELECT TheaterName, CityLocation, HallName, MovieTitle, OccupancyPct
                    FROM (
                        SELECT
                            th.TheaterName,
                            th.CityLocation,
                            h.HallName,
                            m.Title  AS MovieTitle,
                            ROUND(COUNT(t.TicketID) * 100.0 / NULLIF(h.HallCapacity, 0), 1) AS OccupancyPct
                        FROM THEATER  th
                        JOIN HALL     h  ON h.TheaterID   = th.TheaterID
                        JOIN SHOWTIME st ON st.HallID      = h.HallID
                        JOIN MOVIE    m  ON m.MovieID      = st.MovieID
                        JOIN TICKET   t  ON t.ShowtimeID   = st.ShowtimeID
                                        AND t.TicketStatus = 'Paid'
                        GROUP BY th.TheaterID, th.TheaterName, th.CityLocation,
                                 h.HallID, h.HallName, h.HallCapacity,
                                 m.MovieID, m.Title
                        ORDER BY OccupancyPct DESC, COUNT(t.TicketID) DESC
                    )
                    WHERE ROWNUM <= 5";

                DataTable dt = OracleDb.ExecuteDataTable(sql);
                if (dt.Rows.Count == 0)
                {
                    pnlNoOccupancy.Visible = true;
                }
                else
                {
                    rptOccupancy.DataSource = dt;
                    rptOccupancy.DataBind();
                }
            }
            catch
            {
                // Spotlight is non-critical — silently hide it on error
                pnlNoOccupancy.Visible = true;
            }
        }

        private static string GetCount(string tableName)
        {
            object value = OracleDb.ExecuteScalar("SELECT COUNT(*) FROM " + tableName);
            return Convert.ToString(value);
        }

        protected void rptOccupancy_ItemDataBound(object sender, RepeaterItemEventArgs e)
        {
            if (e.Item.ItemType != ListItemType.Item && e.Item.ItemType != ListItemType.AlternatingItem)
            {
                return;
            }

            var bar = e.Item.FindControl("pnlOccSpotBar") as Panel;
            if (bar == null) return;

            var data = e.Item.DataItem as DataRowView;
            if (data == null) return;

            double pct;
            double.TryParse(Convert.ToString(data["OccupancyPct"]), out pct);
            pct = Math.Max(0, Math.Min(100, pct));
            bar.Style["width"] = pct.ToString("F1") + "%";
        }
    }
}
