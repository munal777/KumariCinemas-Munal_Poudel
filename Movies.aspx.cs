using System;
using System.Data;
using System.Globalization;
using System.Web.UI;
using Oracle.ManagedDataAccess.Client;
using KumariCinemas.Infrastructure;

namespace KumariCinemas
{
    public partial class Movies : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindMovies();
                ResetForm();
                SetFocus(txtMovieId);
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid)
            {
                return;
            }

            int movieId;
            int duration;
            if (!int.TryParse(txtMovieId.Text.Trim(), out movieId))
            {
                ShowStatus("Movie ID must be a valid whole number.", false);
                return;
            }

            if (!int.TryParse(txtDuration.Text.Trim(), out duration) || duration <= 0)
            {
                ShowStatus("Duration must be greater than zero.", false);
                return;
            }

            DateTime releaseDate;
            object releaseDateValue = null;
            if (!string.IsNullOrWhiteSpace(txtReleaseDate.Text))
            {
                if (!DateTime.TryParse(txtReleaseDate.Text, CultureInfo.InvariantCulture, DateTimeStyles.None, out releaseDate))
                {
                    ShowStatus("Release date is invalid.", false);
                    return;
                }

                releaseDateValue = releaseDate;
            }

            try
            {
                if (string.IsNullOrWhiteSpace(hfCurrentMovieId.Value))
                {
                    OracleDb.ExecuteNonQuery(
                        @"INSERT INTO MOVIE (MovieID, Title, Duration, Language, Genre, ReleaseDate, Description)
                          VALUES (:MovieID, :Title, :Duration, :Language, :Genre, :ReleaseDate, :Description)",
                        OracleDb.Parameter("MovieID", OracleDbType.Int32, movieId),
                        OracleDb.Parameter("Title", OracleDbType.Varchar2, txtTitle.Text.Trim()),
                        OracleDb.Parameter("Duration", OracleDbType.Int32, duration),
                        OracleDb.Parameter("Language", OracleDbType.Varchar2, txtLanguage.Text.Trim()),
                        OracleDb.Parameter("Genre", OracleDbType.Varchar2, ToNullable(txtGenre.Text)),
                        OracleDb.Parameter("ReleaseDate", OracleDbType.Date, releaseDateValue),
                        OracleDb.Parameter("Description", OracleDbType.Clob, ToNullable(txtDescription.Text)));

                    ShowStatus("Movie added successfully.", true);
                }
                else
                {
                    OracleDb.ExecuteNonQuery(
                        @"UPDATE MOVIE
                             SET Title = :Title,
                                 Duration = :Duration,
                                 Language = :Language,
                                 Genre = :Genre,
                                 ReleaseDate = :ReleaseDate,
                                 Description = :Description
                           WHERE MovieID = :MovieID",
                        OracleDb.Parameter("Title", OracleDbType.Varchar2, txtTitle.Text.Trim()),
                        OracleDb.Parameter("Duration", OracleDbType.Int32, duration),
                        OracleDb.Parameter("Language", OracleDbType.Varchar2, txtLanguage.Text.Trim()),
                        OracleDb.Parameter("Genre", OracleDbType.Varchar2, ToNullable(txtGenre.Text)),
                        OracleDb.Parameter("ReleaseDate", OracleDbType.Date, releaseDateValue),
                        OracleDb.Parameter("Description", OracleDbType.Clob, ToNullable(txtDescription.Text)),
                        OracleDb.Parameter("MovieID", OracleDbType.Int32, Convert.ToInt32(hfCurrentMovieId.Value)));

                    ShowStatus("Movie updated successfully.", true);
                }

                BindMovies();
                ResetForm();
            }
            catch (Exception ex)
            {
                ShowStatus("Unable to save the movie record. " + ex.Message, false);
            }
        }

        protected void btnClear_Click(object sender, EventArgs e)
        {
            ResetForm();
        }

        protected void gvMovies_RowCommand(object sender, System.Web.UI.WebControls.GridViewCommandEventArgs e)
        {
            if (e.CommandName == "SelectMovie")
            {
                LoadMovie(Convert.ToInt32(e.CommandArgument));
            }
            else if (e.CommandName == "DeleteMovie")
            {
                try
                {
                    OracleDb.ExecuteNonQuery("DELETE FROM MOVIE WHERE MovieID = :MovieID",
                        OracleDb.Parameter("MovieID", OracleDbType.Int32, Convert.ToInt32(e.CommandArgument)));

                    BindMovies();
                    ResetForm();
                    ShowStatus("Movie deleted successfully.", true);
                }
                catch (Exception ex)
                {
                    ShowStatus("Unable to delete the movie record. " + ex.Message, false);
                }
            }
        }

        private void BindMovies()
        {
            gvMovies.DataSource = OracleDb.ExecuteDataTable(
                @"SELECT MovieID,
                         Title,
                         Duration,
                         Language,
                         NVL(Genre, '') AS Genre,
                         CASE WHEN ReleaseDate IS NULL THEN '' ELSE TO_CHAR(ReleaseDate, 'YYYY-MM-DD') END AS ReleaseDate
                    FROM MOVIE
                ORDER BY MovieID");
            gvMovies.DataBind();
        }

        private void LoadMovie(int movieId)
        {
            DataTable dataTable = OracleDb.ExecuteDataTable(
                @"SELECT MovieID, Title, Duration, Language, Genre, ReleaseDate, Description
                    FROM MOVIE
                   WHERE MovieID = :MovieID",
                OracleDb.Parameter("MovieID", OracleDbType.Int32, movieId));

            if (dataTable.Rows.Count == 0)
            {
                ShowStatus("The selected movie could not be found.", false);
                return;
            }

            DataRow row = dataTable.Rows[0];
            hfCurrentMovieId.Value = Convert.ToString(row["MovieID"]);
            txtMovieId.Text = Convert.ToString(row["MovieID"]);
            txtMovieId.Enabled = false;
            txtTitle.Text = Convert.ToString(row["Title"]);
            txtDuration.Text = Convert.ToString(row["Duration"]);
            txtLanguage.Text = Convert.ToString(row["Language"]);
            txtGenre.Text = Convert.ToString(row["Genre"]);
            if (row["ReleaseDate"] != DBNull.Value)
            {
                txtReleaseDate.Text = Convert.ToDateTime(row["ReleaseDate"]).ToString("yyyy-MM-dd");
            }
            else
            {
                txtReleaseDate.Text = string.Empty;
            }

            txtDescription.Text = row["Description"] == DBNull.Value ? string.Empty : Convert.ToString(row["Description"]);
            btnSave.Text = "Update Movie";
            ShowStatus("Movie loaded for editing.", true);
        }

        private void ResetForm()
        {
            hfCurrentMovieId.Value = string.Empty;
            txtMovieId.Text = string.Empty;
            txtMovieId.Enabled = true;
            txtTitle.Text = string.Empty;
            txtDuration.Text = string.Empty;
            txtLanguage.Text = string.Empty;
            txtGenre.Text = string.Empty;
            txtReleaseDate.Text = string.Empty;
            txtDescription.Text = string.Empty;
            btnSave.Text = "Add Movie";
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
    }
}