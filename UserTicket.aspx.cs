using System;
using System.Data;
using System.Web.UI;
using KumariCinemas.Infrastructure;
using Oracle.ManagedDataAccess.Client;

namespace KumariCinemas
{
    public partial class UserTicket : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindUserDropdown();
            }
        }

        private void BindUserDropdown()
        {
            try
            {
                DataTable dt = OracleDb.ExecuteDataTable(
                    "SELECT UserID, Username FROM USERS ORDER BY Username");
                ddlUser.Items.Clear();
                ddlUser.Items.Add(new System.Web.UI.WebControls.ListItem("-- Select User --", ""));
                foreach (DataRow row in dt.Rows)
                {
                    ddlUser.Items.Add(new System.Web.UI.WebControls.ListItem(
                        row["Username"].ToString(),
                        row["UserID"].ToString()));
                }
            }
            catch (Exception ex)
            {
                ShowStatus("Could not load users: " + ex.Message, "error");
            }
        }

        protected void btnSearch_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            int userId;
            if (!int.TryParse(ddlUser.SelectedValue, out userId))
            {
                ShowStatus("Please select a valid user.", "warning");
                return;
            }

            try
            {
                LoadUserProfile(userId);
                LoadTickets(userId);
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
            ddlUser.SelectedIndex = 0;
            pnlResults.Visible = false;
            pnlStatus.Visible = false;
        }

        private void LoadUserProfile(int userId)
        {
            DataTable dt = OracleDb.ExecuteDataTable(
                "SELECT UserID, Username, Address, Email, Phone FROM USERS WHERE UserID = :UserID",
                OracleDb.Parameter("UserID", OracleDbType.Int32, userId));

            if (dt.Rows.Count == 0)
            {
                ShowStatus("User not found.", "warning");
                pnlResults.Visible = false;
                return;
            }

            DataRow row = dt.Rows[0];
            string name = row["Username"]?.ToString() ?? "–";
            lblProfileName.Text = name;
            lblProfileId.Text = row["UserID"]?.ToString() ?? "–";
            lblProfileEmail.Text = row["Email"]?.ToString() ?? "–";
            lblProfilePhone.Text = row["Phone"]?.ToString() ?? "–";
            lblProfileAddress.Text = row["Address"]?.ToString() ?? "–";
            lblAvatarInitial.Text = name.Length > 0 ? name[0].ToString().ToUpper() : "?";
        }

        private void LoadTickets(int userId)
        {
            string sql = @"
                SELECT
                    t.TicketID,
                    t.SeatNo,
                    t.BookingTime,
                    t.TotalAmount,
                    t.TicketStatus,
                    m.Title          AS MovieTitle,
                    th.TheaterName,
                    th.CityLocation,
                    h.HallName,
                    TO_CHAR(st.ShowDate, 'YYYY-MM-DD') AS ShowDate,
                    st.ShowTime
                FROM TICKET t
                JOIN BOOKING  b  ON b.BookingID  = t.BookingID
                JOIN SHOWTIME st ON st.ShowtimeID = t.ShowtimeID
                JOIN MOVIE    m  ON m.MovieID     = st.MovieID
                JOIN HALL     h  ON h.HallID      = st.HallID
                JOIN THEATER  th ON th.TheaterID  = h.TheaterID
                WHERE b.UserID = :UserID
                  AND t.BookingTime >= ADD_MONTHS(SYSDATE, -6)
                ORDER BY t.BookingTime DESC";

            DataTable dt = OracleDb.ExecuteDataTable(sql,
                OracleDb.Parameter("UserID", OracleDbType.Int32, userId));

            gvTickets.DataSource = dt;
            gvTickets.DataBind();

            int count = dt.Rows.Count;
            lblTicketCount.Text = count.ToString();
            lblTicketTotal.Text = count.ToString();

            // Compute summary stats
            decimal totalSpent = 0m;
            int paid = 0, booked = 0, cancelled = 0;
            foreach (DataRow row in dt.Rows)
            {
                if (!row.IsNull("TotalAmount"))
                    totalSpent += Convert.ToDecimal(row["TotalAmount"]);
                string status = row["TicketStatus"]?.ToString() ?? "";
                if (status == "Paid") paid++;
                else if (status == "Cancelled") cancelled++;
                else booked++;
            }

            lblTotalSpent.Text = totalSpent.ToString("N2");
            lblPaidCount.Text = paid.ToString();
            lblBookedCount.Text = booked.ToString();
            lblCancelledCount.Text = cancelled.ToString();

            // Period label
            DateTime from = DateTime.Today.AddMonths(-6);
            DateTime to = DateTime.Today;
            lblPeriod.Text = $"Showing tickets from {from:dd MMM yyyy} to {to:dd MMM yyyy}";
        }

        // Called from ItemTemplate in markup
        public string GetStatusClass(object statusValue)
        {
            string status = statusValue == null ? string.Empty : statusValue.ToString();
            switch (status)
            {
                case "Paid": return "ts-paid";
                case "Cancelled": return "ts-cancelled";
                default: return "ts-booked";
            }
        }

        private void ShowStatus(string message, string type)
        {
            pnlStatus.Visible = true;
            pnlStatus.CssClass = "status-banner status-" + type;
            lblStatus.Text = message;
        }
    }
}
