using System;
using System.Data;
using System.Web.UI;
using System.Web.UI.WebControls;
using Oracle.ManagedDataAccess.Client;
using KumariCinemas.Infrastructure;

namespace KumariCinemas
{
    public partial class TheaterCityHall : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindTheaters();
                BindHallTheaterLookup();
                BindHalls();
                ResetTheaterForm();
                ResetHallForm();
                SetFocus(txtTheaterId);
            }
        }

        protected void btnSaveTheater_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            int theaterId;
            if (!int.TryParse(txtTheaterId.Text.Trim(), out theaterId))
            {
                ShowStatus("Theater ID must be a valid whole number.", false);
                return;
            }

            try
            {
                if (string.IsNullOrWhiteSpace(hfCurrentTheaterId.Value))
                {
                    OracleDb.ExecuteNonQuery(
                        @"INSERT INTO THEATER (TheaterID, TheaterName, CityLocation, ContactNo)
                          VALUES (:TheaterID, :TheaterName, :CityLocation, :ContactNo)",
                        OracleDb.Parameter("TheaterID", OracleDbType.Int32, theaterId),
                        OracleDb.Parameter("TheaterName", OracleDbType.Varchar2, txtTheaterName.Text.Trim()),
                        OracleDb.Parameter("CityLocation", OracleDbType.Varchar2, txtCityLocation.Text.Trim()),
                        OracleDb.Parameter("ContactNo", OracleDbType.Varchar2, ToNullable(txtContactNo.Text)));

                    ShowStatus("Theater added successfully.", true);
                }
                else
                {
                    OracleDb.ExecuteNonQuery(
                        @"UPDATE THEATER
                             SET TheaterName = :TheaterName,
                                 CityLocation = :CityLocation,
                                 ContactNo = :ContactNo
                           WHERE TheaterID = :TheaterID",
                        OracleDb.Parameter("TheaterName", OracleDbType.Varchar2, txtTheaterName.Text.Trim()),
                        OracleDb.Parameter("CityLocation", OracleDbType.Varchar2, txtCityLocation.Text.Trim()),
                        OracleDb.Parameter("ContactNo", OracleDbType.Varchar2, ToNullable(txtContactNo.Text)),
                        OracleDb.Parameter("TheaterID", OracleDbType.Int32, Convert.ToInt32(hfCurrentTheaterId.Value)));

                    ShowStatus("Theater updated successfully.", true);
                }

                BindTheaters();
                BindHallTheaterLookup();
                BindHalls();
                ResetTheaterForm();
            }
            catch (Exception ex)
            {
                ShowStatus("Unable to save the theater record. " + ex.Message, false);
            }
        }

        protected void btnClearTheater_Click(object sender, EventArgs e)
        {
            ResetTheaterForm();
        }

        protected void btnSaveHall_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            int hallId;
            int capacity;
            int theaterId;
            if (!int.TryParse(txtHallId.Text.Trim(), out hallId))
            {
                ShowStatus("Hall ID must be a valid whole number.", false);
                return;
            }

            if (!int.TryParse(ddlHallTheater.SelectedValue, out theaterId))
            {
                ShowStatus("Select a theater for the hall.", false);
                return;
            }

            if (!int.TryParse(txtHallCapacity.Text.Trim(), out capacity) || capacity <= 0)
            {
                ShowStatus("Hall capacity must be greater than zero.", false);
                return;
            }

            try
            {
                if (string.IsNullOrWhiteSpace(hfCurrentHallId.Value))
                {
                    OracleDb.ExecuteNonQuery(
                        @"INSERT INTO HALL (HallID, TheaterID, HallName, HallCapacity, HallType, HallStatus)
                          VALUES (:HallID, :TheaterID, :HallName, :HallCapacity, :HallType, :HallStatus)",
                        OracleDb.Parameter("HallID", OracleDbType.Int32, hallId),
                        OracleDb.Parameter("TheaterID", OracleDbType.Int32, theaterId),
                        OracleDb.Parameter("HallName", OracleDbType.Varchar2, txtHallName.Text.Trim()),
                        OracleDb.Parameter("HallCapacity", OracleDbType.Int32, capacity),
                        OracleDb.Parameter("HallType", OracleDbType.Varchar2, ToNullable(txtHallType.Text)),
                        OracleDb.Parameter("HallStatus", OracleDbType.Varchar2, ddlHallStatus.SelectedValue));

                    ShowStatus("Hall added successfully.", true);
                }
                else
                {
                    OracleDb.ExecuteNonQuery(
                        @"UPDATE HALL
                             SET TheaterID = :TheaterID,
                                 HallName = :HallName,
                                 HallCapacity = :HallCapacity,
                                 HallType = :HallType,
                                 HallStatus = :HallStatus
                           WHERE HallID = :HallID",
                        OracleDb.Parameter("TheaterID", OracleDbType.Int32, theaterId),
                        OracleDb.Parameter("HallName", OracleDbType.Varchar2, txtHallName.Text.Trim()),
                        OracleDb.Parameter("HallCapacity", OracleDbType.Int32, capacity),
                        OracleDb.Parameter("HallType", OracleDbType.Varchar2, ToNullable(txtHallType.Text)),
                        OracleDb.Parameter("HallStatus", OracleDbType.Varchar2, ddlHallStatus.SelectedValue),
                        OracleDb.Parameter("HallID", OracleDbType.Int32, Convert.ToInt32(hfCurrentHallId.Value)));

                    ShowStatus("Hall updated successfully.", true);
                }

                BindHalls();
                ResetHallForm();
            }
            catch (Exception ex)
            {
                ShowStatus("Unable to save the hall record. " + ex.Message, false);
            }
        }

        protected void btnClearHall_Click(object sender, EventArgs e)
        {
            ResetHallForm();
        }

        protected void gvTheaters_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "SelectTheater")
            {
                LoadTheater(Convert.ToInt32(e.CommandArgument));
            }
            else if (e.CommandName == "DeleteTheater")
            {
                try
                {
                    OracleDb.ExecuteNonQuery("DELETE FROM THEATER WHERE TheaterID = :TheaterID",
                        OracleDb.Parameter("TheaterID", OracleDbType.Int32, Convert.ToInt32(e.CommandArgument)));

                    BindTheaters();
                    BindHallTheaterLookup();
                    BindHalls();
                    ResetTheaterForm();
                    ShowStatus("Theater deleted successfully.", true);
                }
                catch (Exception ex)
                {
                    ShowStatus("Unable to delete the theater record. " + ex.Message, false);
                }
            }
        }

        protected void gvHalls_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName == "SelectHall")
            {
                LoadHall(Convert.ToInt32(e.CommandArgument));
            }
            else if (e.CommandName == "DeleteHall")
            {
                try
                {
                    OracleDb.ExecuteNonQuery("DELETE FROM HALL WHERE HallID = :HallID",
                        OracleDb.Parameter("HallID", OracleDbType.Int32, Convert.ToInt32(e.CommandArgument)));

                    BindHalls();
                    ResetHallForm();
                    ShowStatus("Hall deleted successfully.", true);
                }
                catch (Exception ex)
                {
                    ShowStatus("Unable to delete the hall record. " + ex.Message, false);
                }
            }
        }

        private void BindTheaters()
        {
            gvTheaters.DataSource = OracleDb.ExecuteDataTable(
                @"SELECT TheaterID, TheaterName, CityLocation, NVL(ContactNo, '') AS ContactNo
                    FROM THEATER
                ORDER BY TheaterID");
            gvTheaters.DataBind();
        }

        private void BindHallTheaterLookup()
        {
            DataTable theaters = OracleDb.ExecuteDataTable(
                @"SELECT TheaterID, TheaterName || ' - ' || CityLocation AS DisplayName
                    FROM THEATER
                ORDER BY TheaterName");

            ddlHallTheater.DataSource = theaters;
            ddlHallTheater.DataTextField = "DisplayName";
            ddlHallTheater.DataValueField = "TheaterID";
            ddlHallTheater.DataBind();
            ddlHallTheater.Items.Insert(0, new ListItem("Select theater", string.Empty));
        }

        private void BindHalls()
        {
            gvHalls.DataSource = OracleDb.ExecuteDataTable(
                @"SELECT h.HallID,
                         t.TheaterName,
                         h.HallName,
                         h.HallCapacity,
                         NVL(h.HallType, '') AS HallType,
                         h.HallStatus
                    FROM HALL h
                    INNER JOIN THEATER t ON t.TheaterID = h.TheaterID
                ORDER BY h.HallID");
            gvHalls.DataBind();
        }

        private void LoadTheater(int theaterId)
        {
            DataTable dataTable = OracleDb.ExecuteDataTable(
                @"SELECT TheaterID, TheaterName, CityLocation, ContactNo
                    FROM THEATER
                   WHERE TheaterID = :TheaterID",
                OracleDb.Parameter("TheaterID", OracleDbType.Int32, theaterId));

            if (dataTable.Rows.Count == 0)
            {
                ShowStatus("The selected theater could not be found.", false);
                return;
            }

            DataRow row = dataTable.Rows[0];
            hfCurrentTheaterId.Value = Convert.ToString(row["TheaterID"]);
            txtTheaterId.Text = Convert.ToString(row["TheaterID"]);
            txtTheaterId.Enabled = false;
            txtTheaterName.Text = Convert.ToString(row["TheaterName"]);
            txtCityLocation.Text = Convert.ToString(row["CityLocation"]);
            txtContactNo.Text = Convert.ToString(row["ContactNo"]);
            btnSaveTheater.Text = "Update Theater";
            ShowStatus("Theater loaded for editing.", true);
        }

        private void LoadHall(int hallId)
        {
            DataTable dataTable = OracleDb.ExecuteDataTable(
                @"SELECT HallID, TheaterID, HallName, HallCapacity, HallType, HallStatus
                    FROM HALL
                   WHERE HallID = :HallID",
                OracleDb.Parameter("HallID", OracleDbType.Int32, hallId));

            if (dataTable.Rows.Count == 0)
            {
                ShowStatus("The selected hall could not be found.", false);
                return;
            }

            DataRow row = dataTable.Rows[0];
            hfCurrentHallId.Value = Convert.ToString(row["HallID"]);
            txtHallId.Text = Convert.ToString(row["HallID"]);
            txtHallId.Enabled = false;
            SetDropDownValue(ddlHallTheater, Convert.ToString(row["TheaterID"]));
            txtHallName.Text = Convert.ToString(row["HallName"]);
            txtHallCapacity.Text = Convert.ToString(row["HallCapacity"]);
            txtHallType.Text = Convert.ToString(row["HallType"]);
            SetDropDownValue(ddlHallStatus, Convert.ToString(row["HallStatus"]));
            btnSaveHall.Text = "Update Hall";
            ShowStatus("Hall loaded for editing.", true);
        }

        private void ResetTheaterForm()
        {
            hfCurrentTheaterId.Value = string.Empty;
            txtTheaterId.Text = string.Empty;
            txtTheaterId.Enabled = true;
            txtTheaterName.Text = string.Empty;
            txtCityLocation.Text = string.Empty;
            txtContactNo.Text = string.Empty;
            btnSaveTheater.Text = "Add Theater";
        }

        private void ResetHallForm()
        {
            hfCurrentHallId.Value = string.Empty;
            txtHallId.Text = string.Empty;
            txtHallId.Enabled = true;
            ddlHallTheater.SelectedIndex = ddlHallTheater.Items.Count > 0 ? 0 : -1;
            txtHallName.Text = string.Empty;
            txtHallCapacity.Text = string.Empty;
            txtHallType.Text = string.Empty;
            ddlHallStatus.SelectedValue = "Active";
            btnSaveHall.Text = "Add Hall";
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

        private static object ToNullable(string value)
        {
            return string.IsNullOrWhiteSpace(value) ? (object)null : value.Trim();
        }
    }
}