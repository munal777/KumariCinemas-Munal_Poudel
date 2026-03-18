using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using KumariCinemas.Infrastructure;
using Oracle.ManagedDataAccess.Client;

namespace KumariCinemas
{
    public partial class MovieOccupancy : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindMovieDropdown();
            }
        }

        private void BindMovieDropdown()
        {
            try
            {
                DataTable dt = OracleDb.ExecuteDataTable(
                    "SELECT MovieID, Title FROM MOVIE ORDER BY Title");
                ddlMovie.Items.Clear();
                ddlMovie.Items.Add(new System.Web.UI.WebControls.ListItem("-- Select Movie --", ""));
                foreach (DataRow row in dt.Rows)
                {
                    ddlMovie.Items.Add(new System.Web.UI.WebControls.ListItem(
                        row["Title"].ToString(),
                        row["MovieID"].ToString()));
                }
            }
            catch (Exception ex)
            {
                ShowStatus("Could not load movies: " + ex.Message, "error");
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            int movieId;
            if (!int.TryParse(ddlMovie.SelectedValue, out movieId))
            {
                ShowStatus("Please select a valid movie.", "warning");
                return;
            }

            try
            {
                LoadMovieInfo(movieId);
                LoadOccupancy(movieId);
                pnlResults.Visible = true;
                pnlStatus.Visible = false;
            }
            catch (Exception ex)
            {
                ShowStatus("Error generating report: " + ex.Message, "error");
                pnlResults.Visible = false;
            }
        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            ddlMovie.SelectedIndex = 0;
            pnlResults.Visible = false;
            pnlStatus.Visible = false;
        }

        private void LoadMovieInfo(int movieId)
        {
            DataTable dt = OracleDb.ExecuteDataTable(
                "SELECT Title, Genre, Language, Duration FROM MOVIE WHERE MovieID = :MID",
                OracleDb.Parameter("MID", OracleDbType.Int32, movieId));

            if (dt.Rows.Count == 0)
            {
                ShowStatus("Movie not found.", "warning");
                pnlResults.Visible = false;
                return;
            }

            DataRow row = dt.Rows[0];
            lblMovieTitle.Text = row["Title"]?.ToString() ?? "–";
            lblMovieGenre.Text = row["Genre"]?.ToString() ?? "–";
            lblMovieLanguage.Text = row["Language"]?.ToString() ?? "–";
            lblMovieDuration.Text = row["Duration"]?.ToString() ?? "–";

            object paid = OracleDb.ExecuteScalar(
                @"SELECT COUNT(t.TicketID)
                  FROM TICKET t
                  JOIN SHOWTIME st ON st.ShowtimeID = t.ShowtimeID
                  WHERE st.MovieID = :MID AND t.TicketStatus = 'Paid'",
                OracleDb.Parameter("MID", OracleDbType.Int32, movieId));
            lblTotalPaidTickets.Text = Convert.ToString(paid);
        }

        private void LoadOccupancy(int movieId)
        {
            string sql = @"
                SELECT TheaterName, CityLocation, HallName, HallCapacity, PaidTickets, OccupancyPct
                FROM (
                    SELECT
                        th.TheaterName,
                        th.CityLocation,
                        h.HallName,
                        h.HallCapacity,
                        COUNT(t.TicketID) AS PaidTickets,
                        ROUND(COUNT(t.TicketID) * 100.0 / NULLIF(h.HallCapacity, 0), 2) AS OccupancyPct
                    FROM THEATER  th
                    JOIN HALL     h  ON h.TheaterID   = th.TheaterID
                    JOIN SHOWTIME st ON st.HallID      = h.HallID
                    JOIN TICKET   t  ON t.ShowtimeID   = st.ShowtimeID
                                    AND t.TicketStatus = 'Paid'
                    WHERE st.MovieID = :MID
                    GROUP BY th.TheaterID, th.TheaterName, th.CityLocation,
                             h.HallID, h.HallName, h.HallCapacity
                    ORDER BY OccupancyPct DESC, PaidTickets DESC
                )
                WHERE ROWNUM <= 3";

            DataTable dt = OracleDb.ExecuteDataTable(sql,
                OracleDb.Parameter("MID", OracleDbType.Int32, movieId));

            gvOccupancy.DataSource = dt;
            gvOccupancy.DataBind();
            lblRowCount.Text = dt.Rows.Count.ToString();

            PopulatePodiumCard(pnlRank1, barRank1, dt, 0,
                lblRank1Theater, lblRank1City, lblRank1Hall,
                lblRank1Capacity, lblRank1Paid, lblRank1Pct);

            PopulatePodiumCard(pnlRank2, barRank2, dt, 1,
                lblRank2Theater, lblRank2City, lblRank2Hall,
                lblRank2Capacity, lblRank2Paid, lblRank2Pct);

            PopulatePodiumCard(pnlRank3, barRank3, dt, 2,
                lblRank3Theater, lblRank3City, lblRank3Hall,
                lblRank3Capacity, lblRank3Paid, lblRank3Pct);
        }

        private static void PopulatePodiumCard(
            System.Web.UI.WebControls.Panel panel,
            System.Web.UI.HtmlControls.HtmlGenericControl barCtrl,
            DataTable dt,
            int rowIndex,
            System.Web.UI.WebControls.Label lblTheater,
            System.Web.UI.WebControls.Label lblCity,
            System.Web.UI.WebControls.Label lblHall,
            System.Web.UI.WebControls.Label lblCapacity,
            System.Web.UI.WebControls.Label lblPaid,
            System.Web.UI.WebControls.Label lblPct)
        {
            if (rowIndex >= dt.Rows.Count)
            {
                panel.Visible = false;
                return;
            }

            DataRow row = dt.Rows[rowIndex];
            double pct = 0;
            double.TryParse(row["OccupancyPct"]?.ToString(), out pct);

            panel.Visible = true;
            barCtrl.Style["width"] = Math.Min(100, Math.Max(0, pct)).ToString("F2") + "%";
            lblTheater.Text = row["TheaterName"]?.ToString() ?? "–";
            lblCity.Text = row["CityLocation"]?.ToString() ?? "–";
            lblHall.Text = row["HallName"]?.ToString() ?? "–";
            lblCapacity.Text = row["HallCapacity"]?.ToString() ?? "–";
            lblPaid.Text = row["PaidTickets"]?.ToString() ?? "0";
            lblPct.Text = string.Format("{0:N2}", row["OccupancyPct"]);
        }

        public string SafePct(object raw)
        {
            if (raw == null) return "0";
            double val;
            if (double.TryParse(raw.ToString(), out val))
                return Math.Min(100, Math.Max(0, val)).ToString("F2");
            return "0";
        }

        protected void gvOccupancy_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType != DataControlRowType.DataRow)
            {
                return;
            }

            var bar = e.Row.FindControl("pnlInlineOccBar") as Panel;
            if (bar == null) return;

            var data = e.Row.DataItem as DataRowView;
            if (data == null) return;

            double pct;
            double.TryParse(Convert.ToString(data["OccupancyPct"]), out pct);
            pct = Math.Max(0, Math.Min(100, pct));
            bar.Style["width"] = pct.ToString("F2") + "%";
        }

        private void ShowStatus(string message, string type)
        {
            pnlStatus.Visible = true;
            pnlStatus.CssClass = "status-banner status-" + type;
            lblStatus.Text = message;
        }
    }
}
