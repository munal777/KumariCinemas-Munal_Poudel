using System;
using System.Data;
using System.Web.UI;
using KumariCinemas.Infrastructure;
using Oracle.ManagedDataAccess.Client;

namespace KumariCinemas
{
    public partial class TheaterCityHallMovie : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindTheaterDropdown();
            }
        }

        private void BindTheaterDropdown()
        {
            try
            {
                DataTable dt = OracleDb.ExecuteDataTable(
                    "SELECT TheaterID, TheaterName || ' – ' || CityLocation AS DisplayName " +
                    "FROM THEATER ORDER BY TheaterName");
                ddlTheater.Items.Clear();
                ddlTheater.Items.Add(new System.Web.UI.WebControls.ListItem("-- Select Theater --", ""));
                foreach (DataRow row in dt.Rows)
                {
                    ddlTheater.Items.Add(new System.Web.UI.WebControls.ListItem(
                        row["DisplayName"].ToString(),
                        row["TheaterID"].ToString()));
                }
            }
            catch (Exception ex)
            {
                ShowStatus("Could not load theaters: " + ex.Message, "error");
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            int theaterId;
            if (!int.TryParse(ddlTheater.SelectedValue, out theaterId))
            {
                ShowStatus("Please select a valid theater.", "warning");
                return;
            }

            try
            {
                LoadTheaterInfo(theaterId);
                LoadSchedule(theaterId);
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
            ddlTheater.SelectedIndex = 0;
            pnlResults.Visible = false;
            pnlStatus.Visible = false;
        }

        private void LoadTheaterInfo(int theaterId)
        {
            DataTable dt = OracleDb.ExecuteDataTable(
                "SELECT TheaterName, CityLocation, ContactNo FROM THEATER WHERE TheaterID = :ThID",
                OracleDb.Parameter("ThID", OracleDbType.Int32, theaterId));

            if (dt.Rows.Count == 0)
            {
                ShowStatus("Theater not found.", "warning");
                pnlResults.Visible = false;
                return;
            }

            DataRow row = dt.Rows[0];
            lblTheaterName.Text = row["TheaterName"]?.ToString() ?? "–";
            lblTheaterCity.Text = row["CityLocation"]?.ToString() ?? "–";
            lblTheaterContact.Text = row["ContactNo"]?.ToString() ?? "N/A";

            // Count halls for this theater
            object hallCount = OracleDb.ExecuteScalar(
                "SELECT COUNT(*) FROM HALL WHERE TheaterID = :ThID",
                OracleDb.Parameter("ThID", OracleDbType.Int32, theaterId));
            lblHallCount.Text = Convert.ToString(hallCount);
        }

        private void LoadSchedule(int theaterId)
        {
            string sql = @"
                SELECT
                    h.HallName,
                    h.HallCapacity,
                    h.HallType,
                    h.HallStatus,
                    m.Title          AS MovieTitle,
                    m.Language,
                    m.Genre,
                    m.Duration,
                    TO_CHAR(st.ShowDate, 'YYYY-MM-DD') AS ShowDate,
                    st.ShowTime,
                    st.BaseTicketPrice,
                    st.ShowStatus,
                    (SELECT COUNT(*) FROM TICKET t
                     WHERE t.ShowtimeID = st.ShowtimeID)  AS TicketsSold
                FROM HALL     h
                JOIN SHOWTIME st ON st.HallID   = h.HallID
                JOIN MOVIE    m  ON m.MovieID   = st.MovieID
                WHERE h.TheaterID = :ThID
                ORDER BY st.ShowDate, st.ShowTime";

            DataTable dt = OracleDb.ExecuteDataTable(sql,
                OracleDb.Parameter("ThID", OracleDbType.Int32, theaterId));

            gvSchedule.DataSource = dt;
            gvSchedule.DataBind();

            int rowCount = dt.Rows.Count;
            lblRowCount.Text = rowCount.ToString();
            lblShowtimeCount.Text = rowCount.ToString();

            // Total tickets sold across all shows
            long totalTickets = 0;
            foreach (DataRow row in dt.Rows)
                if (!row.IsNull("TicketsSold"))
                    totalTickets += Convert.ToInt64(row["TicketsSold"]);
            lblTotalTickets.Text = totalTickets.ToString();
        }

        public string GetShowStatusClass(object statusValue)
        {
            string status = statusValue == null ? string.Empty : statusValue.ToString();
            return status.ToLower().Replace(" ", string.Empty);
        }

        public string GetHallStatusClass(object statusValue)
        {
            string status = statusValue == null ? string.Empty : statusValue.ToString();
            return status.ToLower();
        }

        private void ShowStatus(string message, string type)
        {
            pnlStatus.Visible = true;
            pnlStatus.CssClass = "status-banner status-" + type;
            lblStatus.Text = message;
        }
    }
}
