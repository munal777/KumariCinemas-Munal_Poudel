using System;
using System.Data;
using System.Globalization;
using System.Web.UI;
using System.Web.UI.WebControls;
using Oracle.ManagedDataAccess.Client;
using KumariCinemas.Infrastructure;

namespace KumariCinemas
{
    public partial class Tickets : Page
    {
        private static readonly string[] BookingTimeFormats = { "yyyy-MM-ddTHH:mm", "yyyy-MM-ddTHH:mm:ss" };

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindLookups();
                BindTickets();
                ResetForm();
                SetFocus(txtTicketId);
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            int ticketId;
            int bookingId;
            int showtimeId;
            decimal totalAmount;
            DateTime bookingTime;
            object bookingTimeValue = null;

            if (!int.TryParse(txtTicketId.Text.Trim(), out ticketId))
            {
                ShowStatus("Ticket ID must be a valid whole number.", false);
                return;
            }

            if (!int.TryParse(ddlBooking.SelectedValue, out bookingId))
            {
                ShowStatus("Select a booking.", false);
                return;
            }

            if (!int.TryParse(ddlShowtime.SelectedValue, out showtimeId))
            {
                ShowStatus("Select a showtime.", false);
                return;
            }

            if (!decimal.TryParse(txtTotalAmount.Text.Trim(), NumberStyles.AllowDecimalPoint, CultureInfo.InvariantCulture, out totalAmount) || totalAmount <= 0)
            {
                ShowStatus("Total amount must be greater than zero.", false);
                return;
            }

            if (!string.IsNullOrWhiteSpace(txtBookingTime.Text))
            {
                if (!DateTime.TryParseExact(txtBookingTime.Text, BookingTimeFormats, CultureInfo.InvariantCulture, DateTimeStyles.None, out bookingTime))
                {
                    ShowStatus("Booking time is invalid.", false);
                    return;
                }

                bookingTimeValue = bookingTime;
            }

            try
            {
                if (string.IsNullOrWhiteSpace(hfCurrentTicketId.Value))
                {
                    OracleDb.ExecuteNonQuery(
                        @"INSERT INTO TICKET (TicketID, BookingID, ShowtimeID, SeatNo, BookingTime, TotalAmount, TicketStatus)
                          VALUES (:TicketID, :BookingID, :ShowtimeID, :SeatNo, NVL(:BookingTime, SYSTIMESTAMP), :TotalAmount, :TicketStatus)",
                        OracleDb.Parameter("TicketID", OracleDbType.Int32, ticketId),
                        OracleDb.Parameter("BookingID", OracleDbType.Int32, bookingId),
                        OracleDb.Parameter("ShowtimeID", OracleDbType.Int32, showtimeId),
                        OracleDb.Parameter("SeatNo", OracleDbType.Varchar2, txtSeatNo.Text.Trim()),
                        OracleDb.Parameter("BookingTime", OracleDbType.TimeStamp, bookingTimeValue),
                        OracleDb.Parameter("TotalAmount", OracleDbType.Decimal, totalAmount),
                        OracleDb.Parameter("TicketStatus", OracleDbType.Varchar2, ddlTicketStatus.SelectedValue));

                    ShowStatus("Ticket added successfully.", true);
                }
                else
                {
                    OracleDb.ExecuteNonQuery(
                        @"UPDATE TICKET
                             SET BookingID = :BookingID,
                                 ShowtimeID = :ShowtimeID,
                                 SeatNo = :SeatNo,
                                 BookingTime = NVL(:BookingTime, BookingTime),
                                 TotalAmount = :TotalAmount,
                                 TicketStatus = :TicketStatus
                           WHERE TicketID = :TicketID",
                        OracleDb.Parameter("BookingID", OracleDbType.Int32, bookingId),
                        OracleDb.Parameter("ShowtimeID", OracleDbType.Int32, showtimeId),
                        OracleDb.Parameter("SeatNo", OracleDbType.Varchar2, txtSeatNo.Text.Trim()),
                        OracleDb.Parameter("BookingTime", OracleDbType.TimeStamp, bookingTimeValue),
                        OracleDb.Parameter("TotalAmount", OracleDbType.Decimal, totalAmount),
                        OracleDb.Parameter("TicketStatus", OracleDbType.Varchar2, ddlTicketStatus.SelectedValue),
                        OracleDb.Parameter("TicketID", OracleDbType.Int32, Convert.ToInt32(hfCurrentTicketId.Value)));

                    ShowStatus("Ticket updated successfully.", true);
                }

                BindTickets();
                ResetForm();
            }
            catch (Exception ex)
            {
                ShowStatus("Unable to save the ticket record. " + ex.Message, false);
            }
        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            ResetForm();
        }

        protected void gvTickets_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "SelectTicket")
            {
                LoadTicket(Convert.ToInt32(e.CommandArgument));
            }
            else if (e.CommandName == "DeleteTicket")
            {
                try
                {
                    OracleDb.ExecuteNonQuery("DELETE FROM TICKET WHERE TicketID = :TicketID",
                        OracleDb.Parameter("TicketID", OracleDbType.Int32, Convert.ToInt32(e.CommandArgument)));

                    BindTickets();
                    ResetForm();
                    ShowStatus("Ticket deleted successfully.", true);
                }
                catch (Exception ex)
                {
                    ShowStatus("Unable to delete the ticket record. " + ex.Message, false);
                }
            }
        }

        private void BindLookups()
        {
            ddlBooking.DataSource = OracleDb.ExecuteDataTable(
                @"SELECT b.BookingID,
                         b.BookingID || ' - ' || u.Username || ' (' || b.BookingStatus || ')' AS DisplayName
                    FROM BOOKING b
                    INNER JOIN USERS u ON u.UserID = b.UserID
                ORDER BY b.BookingDate DESC, b.BookingID DESC");
            ddlBooking.DataTextField = "DisplayName";
            ddlBooking.DataValueField = "BookingID";
            ddlBooking.DataBind();
            ddlBooking.Items.Insert(0, new ListItem("Select booking", string.Empty));

            ddlShowtime.DataSource = OracleDb.ExecuteDataTable(
                @"SELECT s.ShowtimeID,
                         s.ShowtimeID || ' - ' || m.Title || ' - ' || TO_CHAR(s.ShowDate, 'YYYY-MM-DD') || ' ' || s.ShowTime AS DisplayName
                    FROM SHOWTIME s
                    INNER JOIN MOVIE m ON m.MovieID = s.MovieID
                ORDER BY s.ShowDate DESC, s.ShowTime DESC, s.ShowtimeID DESC");
            ddlShowtime.DataTextField = "DisplayName";
            ddlShowtime.DataValueField = "ShowtimeID";
            ddlShowtime.DataBind();
            ddlShowtime.Items.Insert(0, new ListItem("Select showtime", string.Empty));
        }

        private void BindTickets()
        {
            gvTickets.DataSource = OracleDb.ExecuteDataTable(
                @"SELECT tk.TicketID,
                         b.BookingID || ' - ' || u.Username AS BookingInfo,
                         tk.ShowtimeID || ' - ' || m.Title || ' - ' || TO_CHAR(s.ShowDate, 'YYYY-MM-DD') || ' ' || s.ShowTime AS ShowtimeInfo,
                         tk.SeatNo,
                         TO_CHAR(tk.BookingTime, 'YYYY-MM-DD HH24:MI') AS BookingTime,
                         TO_CHAR(tk.TotalAmount, 'FM9999990.00') AS TotalAmount,
                         tk.TicketStatus
                    FROM TICKET tk
                    INNER JOIN BOOKING b ON b.BookingID = tk.BookingID
                    INNER JOIN USERS u ON u.UserID = b.UserID
                    INNER JOIN SHOWTIME s ON s.ShowtimeID = tk.ShowtimeID
                    INNER JOIN MOVIE m ON m.MovieID = s.MovieID
                ORDER BY tk.BookingTime DESC, tk.TicketID DESC");
            gvTickets.DataBind();
        }

        private void LoadTicket(int ticketId)
        {
            DataTable dataTable = OracleDb.ExecuteDataTable(
                @"SELECT TicketID, BookingID, ShowtimeID, SeatNo, BookingTime, TotalAmount, TicketStatus
                    FROM TICKET
                   WHERE TicketID = :TicketID",
                OracleDb.Parameter("TicketID", OracleDbType.Int32, ticketId));

            if (dataTable.Rows.Count == 0)
            {
                ShowStatus("The selected ticket could not be found.", false);
                return;
            }

            DataRow row = dataTable.Rows[0];
            hfCurrentTicketId.Value = Convert.ToString(row["TicketID"]);
            txtTicketId.Text = Convert.ToString(row["TicketID"]);
            txtTicketId.Enabled = false;
            SetDropDownValue(ddlBooking, Convert.ToString(row["BookingID"]));
            SetDropDownValue(ddlShowtime, Convert.ToString(row["ShowtimeID"]));
            txtSeatNo.Text = Convert.ToString(row["SeatNo"]);
            if (row["BookingTime"] != DBNull.Value)
            {
                txtBookingTime.Text = Convert.ToDateTime(row["BookingTime"]).ToString("yyyy-MM-ddTHH:mm");
            }
            else
            {
                txtBookingTime.Text = string.Empty;
            }

            txtTotalAmount.Text = Convert.ToDecimal(row["TotalAmount"]).ToString("0.##", CultureInfo.InvariantCulture);
            SetDropDownValue(ddlTicketStatus, Convert.ToString(row["TicketStatus"]));
            btnSave.Text = "Update Ticket";
            ShowStatus("Ticket loaded for editing.", true);
        }

        private void ResetForm()
        {
            hfCurrentTicketId.Value = string.Empty;
            txtTicketId.Text = string.Empty;
            txtTicketId.Enabled = true;
            ddlBooking.SelectedIndex = ddlBooking.Items.Count > 0 ? 0 : -1;
            ddlShowtime.SelectedIndex = ddlShowtime.Items.Count > 0 ? 0 : -1;
            txtSeatNo.Text = string.Empty;
            txtBookingTime.Text = string.Empty;
            txtTotalAmount.Text = string.Empty;
            ddlTicketStatus.SelectedValue = "Booked";
            btnSave.Text = "Add Ticket";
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