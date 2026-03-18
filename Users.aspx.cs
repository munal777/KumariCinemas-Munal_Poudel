using System;
using System.Data;
using System.Web.UI;
using Oracle.ManagedDataAccess.Client;
using Oracle.ManagedDataAccess.Types;
using KumariCinemas.Infrastructure;

namespace KumariCinemas
{
    public partial class Users : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindUsers();
                ResetForm();
                SetFocus(txtUserId);
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            int userId;
            if (!int.TryParse(txtUserId.Text.Trim(), out userId))
            {
                ShowStatus("User ID must be a valid whole number.", false);
                return;
            }

            try
            {
                if (string.IsNullOrWhiteSpace(hfCurrentUserId.Value))
                {
                    OracleDb.ExecuteNonQuery(
                        @"INSERT INTO USERS (UserID, Username, Address, Email, Phone)
                          VALUES (:UserID, :Username, :Address, :Email, :Phone)",
                        OracleDb.Parameter("UserID", OracleDbType.Int32, userId),
                        OracleDb.Parameter("Username", OracleDbType.Varchar2, txtUsername.Text.Trim()),
                        OracleDb.Parameter("Address", OracleDbType.Varchar2, ToNullable(txtAddress.Text)),
                        OracleDb.Parameter("Email", OracleDbType.Varchar2, txtEmail.Text.Trim()),
                        OracleDb.Parameter("Phone", OracleDbType.Varchar2, ToNullable(txtPhone.Text)));

                    ShowStatus("User added successfully.", true);
                }
                else
                {
                    OracleDb.ExecuteNonQuery(
                        @"UPDATE USERS
                             SET Username = :Username,
                                 Address = :Address,
                                 Email = :Email,
                                 Phone = :Phone
                           WHERE UserID = :UserID",
                        OracleDb.Parameter("Username", OracleDbType.Varchar2, txtUsername.Text.Trim()),
                        OracleDb.Parameter("Address", OracleDbType.Varchar2, ToNullable(txtAddress.Text)),
                        OracleDb.Parameter("Email", OracleDbType.Varchar2, txtEmail.Text.Trim()),
                        OracleDb.Parameter("Phone", OracleDbType.Varchar2, ToNullable(txtPhone.Text)),
                        OracleDb.Parameter("UserID", OracleDbType.Int32, Convert.ToInt32(hfCurrentUserId.Value)));

                    ShowStatus("User updated successfully.", true);
                }

                BindUsers();
                ResetForm();
            }
            catch (Exception ex)
            {
                ShowStatus("Unable to save the user record. " + GetErrorMessage(ex), false);
            }
        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            ResetForm();
        }

        protected void gvUsers_RowCommand(object sender, System.Web.UI.WebControls.GridViewCommandEventArgs e)
        {
            if (e.CommandName == "SelectUser")
            {
                LoadUser(Convert.ToInt32(e.CommandArgument));
            }
            else if (e.CommandName == "DeleteUser")
            {
                try
                {
                    OracleDb.ExecuteNonQuery("DELETE FROM USERS WHERE UserID = :UserID",
                        OracleDb.Parameter("UserID", OracleDbType.Int32, Convert.ToInt32(e.CommandArgument)));

                    BindUsers();
                    ResetForm();
                    ShowStatus("User deleted successfully.", true);
                }
                catch (Exception ex)
                {
                    ShowStatus("Unable to delete the user record. " + GetErrorMessage(ex), false);
                }
            }
        }

        private void BindUsers()
        {
            gvUsers.DataSource = OracleDb.ExecuteDataTable(
                @"SELECT UserID, Username, NVL(Address, '') AS Address, Email, NVL(Phone, '') AS Phone
                    FROM USERS
                ORDER BY UserID");
            gvUsers.DataBind();
        }

        private void LoadUser(int userId)
        {
            DataTable dataTable = OracleDb.ExecuteDataTable(
                @"SELECT UserID, Username, Address, Email, Phone
                    FROM USERS
                   WHERE UserID = :UserID",
                OracleDb.Parameter("UserID", OracleDbType.Int32, userId));

            if (dataTable.Rows.Count == 0)
            {
                ShowStatus("The selected user could not be found.", false);
                return;
            }

            DataRow row = dataTable.Rows[0];
            hfCurrentUserId.Value = Convert.ToString(row["UserID"]);
            txtUserId.Text = Convert.ToString(row["UserID"]);
            txtUserId.Enabled = false;
            txtUsername.Text = Convert.ToString(row["Username"]);
            txtAddress.Text = Convert.ToString(row["Address"]);
            txtEmail.Text = Convert.ToString(row["Email"]);
            txtPhone.Text = Convert.ToString(row["Phone"]);
            btnSave.Text = "Update User";
            ShowStatus("User loaded for editing.", true);
        }

        private void ResetForm()
        {
            hfCurrentUserId.Value = string.Empty;
            txtUserId.Text = string.Empty;
            txtUserId.Enabled = true;
            txtUsername.Text = string.Empty;
            txtAddress.Text = string.Empty;
            txtEmail.Text = string.Empty;
            txtPhone.Text = string.Empty;
            btnSave.Text = "Add User";
        }

        private void ShowStatus(string message, bool success)
        {
            pnlStatus.Visible = true;
            pnlStatus.CssClass = success ? "status-banner status-success" : "status-banner status-error";
            lblStatus.Text = message;
        }

        private static object ToNullable(string value)
        {
            return string.IsNullOrWhiteSpace(value) ? (object)null : value.Trim();
        }

        private static string GetErrorMessage(Exception ex)
        {
            OracleException oracleException = ex as OracleException;
            if (oracleException != null)
            {
                return oracleException.Message;
            }

            OracleNullValueException oracleNullValueException = ex as OracleNullValueException;
            if (oracleNullValueException != null)
            {
                return oracleNullValueException.Message;
            }

            return ex.Message;
        }
    }
}