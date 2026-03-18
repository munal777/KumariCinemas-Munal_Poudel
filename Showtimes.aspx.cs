using System;
using System.Data;
using System.Globalization;
using System.Web.UI;
using System.Web.UI.WebControls;
using Oracle.ManagedDataAccess.Client;
using KumariCinemas.Infrastructure;

namespace KumariCinemas
{
    public partial class Showtimes : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindLookups();
                BindShowtimes();
                ResetForm();
                SetFocus(txtShowtimeId);
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            int showtimeId;
            int movieId;
            int hallId;
            decimal basePrice;
            DateTime showDate;

            if (!int.TryParse(txtShowtimeId.Text.Trim(), out showtimeId))
            {
                ShowStatus("Showtime ID must be a valid whole number.", false);
                return;
            }

            if (!int.TryParse(ddlMovie.SelectedValue, out movieId))
            {
                ShowStatus("Select a movie.", false);
                return;
            }

            if (!int.TryParse(ddlHall.SelectedValue, out hallId))
            {
                ShowStatus("Select a hall.", false);
                return;
            }

            if (!DateTime.TryParse(txtShowDate.Text, CultureInfo.InvariantCulture, DateTimeStyles.None, out showDate))
            {
                ShowStatus("Show date is invalid.", false);
                return;
            }

            if (!decimal.TryParse(txtBaseTicketPrice.Text.Trim(), NumberStyles.AllowDecimalPoint, CultureInfo.InvariantCulture, out basePrice) || basePrice <= 0)
            {
                ShowStatus("Base ticket price must be greater than zero.", false);
                return;
            }

            object holidayPricingId = string.IsNullOrWhiteSpace(ddlHolidayPricing.SelectedValue)
                ? null
                : (object)Convert.ToInt32(ddlHolidayPricing.SelectedValue);

            try
            {
                if (string.IsNullOrWhiteSpace(hfCurrentShowtimeId.Value))
                {
                    OracleDb.ExecuteNonQuery(
                        @"INSERT INTO SHOWTIME (ShowtimeID, MovieID, HallID, HolidayPricingID, ShowDate, ShowTime, BaseTicketPrice, ShowStatus)
                          VALUES (:ShowtimeID, :MovieID, :HallID, :HolidayPricingID, :ShowDate, :ShowTime, :BaseTicketPrice, :ShowStatus)",
                        OracleDb.Parameter("ShowtimeID", OracleDbType.Int32, showtimeId),
                        OracleDb.Parameter("MovieID", OracleDbType.Int32, movieId),
                        OracleDb.Parameter("HallID", OracleDbType.Int32, hallId),
                        OracleDb.Parameter("HolidayPricingID", OracleDbType.Int32, holidayPricingId),
                        OracleDb.Parameter("ShowDate", OracleDbType.Date, showDate),
                        OracleDb.Parameter("ShowTime", OracleDbType.Varchar2, txtShowTime.Text.Trim()),
                        OracleDb.Parameter("BaseTicketPrice", OracleDbType.Decimal, basePrice),
                        OracleDb.Parameter("ShowStatus", OracleDbType.Varchar2, ddlShowStatus.SelectedValue));

                    ShowStatus("Showtime added successfully.", true);
                }
                else
                {
                    OracleDb.ExecuteNonQuery(
                        @"UPDATE SHOWTIME
                             SET MovieID = :MovieID,
                                 HallID = :HallID,
                                 HolidayPricingID = :HolidayPricingID,
                                 ShowDate = :ShowDate,
                                 ShowTime = :ShowTime,
                                 BaseTicketPrice = :BaseTicketPrice,
                                 ShowStatus = :ShowStatus
                           WHERE ShowtimeID = :ShowtimeID",
                        OracleDb.Parameter("MovieID", OracleDbType.Int32, movieId),
                        OracleDb.Parameter("HallID", OracleDbType.Int32, hallId),
                        OracleDb.Parameter("HolidayPricingID", OracleDbType.Int32, holidayPricingId),
                        OracleDb.Parameter("ShowDate", OracleDbType.Date, showDate),
                        OracleDb.Parameter("ShowTime", OracleDbType.Varchar2, txtShowTime.Text.Trim()),
                        OracleDb.Parameter("BaseTicketPrice", OracleDbType.Decimal, basePrice),
                        OracleDb.Parameter("ShowStatus", OracleDbType.Varchar2, ddlShowStatus.SelectedValue),
                        OracleDb.Parameter("ShowtimeID", OracleDbType.Int32, Convert.ToInt32(hfCurrentShowtimeId.Value)));

                    ShowStatus("Showtime updated successfully.", true);
                }

                BindShowtimes();
                ResetForm();
            }
            catch (Exception ex)
            {
                ShowStatus("Unable to save the showtime record. " + ex.Message, false);
            }
        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            ResetForm();
        }

        protected void gvShowtimes_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "SelectShowtime")
            {
                LoadShowtime(Convert.ToInt32(e.CommandArgument));
            }
            else if (e.CommandName == "DeleteShowtime")
            {
                try
                {
                    OracleDb.ExecuteNonQuery("DELETE FROM SHOWTIME WHERE ShowtimeID = :ShowtimeID",
                        OracleDb.Parameter("ShowtimeID", OracleDbType.Int32, Convert.ToInt32(e.CommandArgument)));

                    BindShowtimes();
                    ResetForm();
                    ShowStatus("Showtime deleted successfully.", true);
                }
                catch (Exception ex)
                {
                    ShowStatus("Unable to delete the showtime record. " + ex.Message, false);
                }
            }
        }

        private void BindLookups()
        {
            ddlMovie.DataSource = OracleDb.ExecuteDataTable(
                @"SELECT MovieID, Title || ' (' || Language || ')' AS DisplayName
                    FROM MOVIE
                ORDER BY Title");
            ddlMovie.DataTextField = "DisplayName";
            ddlMovie.DataValueField = "MovieID";
            ddlMovie.DataBind();
            ddlMovie.Items.Insert(0, new ListItem("Select movie", string.Empty));

            ddlHall.DataSource = OracleDb.ExecuteDataTable(
                @"SELECT h.HallID, t.TheaterName || ' - ' || h.HallName AS DisplayName
                    FROM HALL h
                    INNER JOIN THEATER t ON t.TheaterID = h.TheaterID
                ORDER BY t.TheaterName, h.HallName");
            ddlHall.DataTextField = "DisplayName";
            ddlHall.DataValueField = "HallID";
            ddlHall.DataBind();
            ddlHall.Items.Insert(0, new ListItem("Select hall", string.Empty));

            ddlHolidayPricing.DataSource = OracleDb.ExecuteDataTable(
                @"SELECT HolidayPricingID,
                         HolidayName || ' (' || TO_CHAR(HolidayDate, 'YYYY-MM-DD') || ')' AS DisplayName
                    FROM HOLIDAYPRICING
                ORDER BY HolidayDate DESC");
            ddlHolidayPricing.DataTextField = "DisplayName";
            ddlHolidayPricing.DataValueField = "HolidayPricingID";
            ddlHolidayPricing.DataBind();
            ddlHolidayPricing.Items.Insert(0, new ListItem("Standard pricing", string.Empty));
        }

        private void BindShowtimes()
        {
            gvShowtimes.DataSource = OracleDb.ExecuteDataTable(
                @"SELECT s.ShowtimeID,
                         m.Title AS MovieTitle,
                         t.TheaterName || ' - ' || h.HallName AS HallName,
                         NVL(hp.HolidayName, 'Standard') AS HolidayName,
                         TO_CHAR(s.ShowDate, 'YYYY-MM-DD') AS ShowDate,
                         s.ShowTime,
                         TO_CHAR(s.BaseTicketPrice, 'FM9999990.00') AS BaseTicketPrice,
                         s.ShowStatus
                    FROM SHOWTIME s
                    INNER JOIN MOVIE m ON m.MovieID = s.MovieID
                    INNER JOIN HALL h ON h.HallID = s.HallID
                    INNER JOIN THEATER t ON t.TheaterID = h.TheaterID
                    LEFT JOIN HOLIDAYPRICING hp ON hp.HolidayPricingID = s.HolidayPricingID
                ORDER BY s.ShowDate DESC, s.ShowTime, s.ShowtimeID");
            gvShowtimes.DataBind();
        }

        private void LoadShowtime(int showtimeId)
        {
            DataTable dataTable = OracleDb.ExecuteDataTable(
                @"SELECT ShowtimeID, MovieID, HallID, HolidayPricingID, ShowDate, ShowTime, BaseTicketPrice, ShowStatus
                    FROM SHOWTIME
                   WHERE ShowtimeID = :ShowtimeID",
                OracleDb.Parameter("ShowtimeID", OracleDbType.Int32, showtimeId));

            if (dataTable.Rows.Count == 0)
            {
                ShowStatus("The selected showtime could not be found.", false);
                return;
            }

            DataRow row = dataTable.Rows[0];
            hfCurrentShowtimeId.Value = Convert.ToString(row["ShowtimeID"]);
            txtShowtimeId.Text = Convert.ToString(row["ShowtimeID"]);
            txtShowtimeId.Enabled = false;
            SetDropDownValue(ddlMovie, Convert.ToString(row["MovieID"]));
            SetDropDownValue(ddlHall, Convert.ToString(row["HallID"]));
            SetDropDownValue(ddlHolidayPricing, row["HolidayPricingID"] == DBNull.Value ? string.Empty : Convert.ToString(row["HolidayPricingID"]));
            txtShowDate.Text = Convert.ToDateTime(row["ShowDate"]).ToString("yyyy-MM-dd");
            txtShowTime.Text = Convert.ToString(row["ShowTime"]);
            txtBaseTicketPrice.Text = Convert.ToDecimal(row["BaseTicketPrice"]).ToString("0.##", CultureInfo.InvariantCulture);
            SetDropDownValue(ddlShowStatus, Convert.ToString(row["ShowStatus"]));
            btnSave.Text = "Update Showtime";
            ShowStatus("Showtime loaded for editing.", true);
        }

        private void ResetForm()
        {
            hfCurrentShowtimeId.Value = string.Empty;
            txtShowtimeId.Text = string.Empty;
            txtShowtimeId.Enabled = true;
            ddlMovie.SelectedIndex = ddlMovie.Items.Count > 0 ? 0 : -1;
            ddlHall.SelectedIndex = ddlHall.Items.Count > 0 ? 0 : -1;
            ddlHolidayPricing.SelectedIndex = ddlHolidayPricing.Items.Count > 0 ? 0 : -1;
            txtShowDate.Text = string.Empty;
            txtShowTime.Text = string.Empty;
            txtBaseTicketPrice.Text = string.Empty;
            ddlShowStatus.SelectedValue = "Scheduled";
            btnSave.Text = "Add Showtime";
        }

        private void ShowStatus(string message, bool success)
        {
            pnlStatus.Visible = true;
            pnlStatus.CssClass = success ? "status-banner status-success" : "status-banner status-error";
            lblStatus.Text = message;
        }

        private static void SetDropDownValue(DropDownList dropDownList, string value)
        {
            ListItem item = dropDownList.Items.FindByValue(value);
            if (item != null)
            {
                dropDownList.ClearSelection();
                item.Selected = true;
            }
        }
    }
}