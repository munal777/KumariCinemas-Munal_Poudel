<%@ Page Title="Movies" Language="C#" MasterPageFile="~/Site.Master"
AutoEventWireup="true" CodeBehind="Movies.aspx.cs"
Inherits="KumariCinemas.Movies" %>

<asp:Content
  ID="MoviesContent"
  ContentPlaceHolderID="MainContent"
  runat="server"
>
  <main class="crud-page">
    <section class="page-header">
      <h1>Movie Details</h1>
      <p>
        Maintain the movie catalog with release data, duration, language, genre,
        and description.
      </p>
    </section>

    <asp:Panel ID="pnlStatus" runat="server" Visible="false">
      <asp:Label ID="lblStatus" runat="server" />
    </asp:Panel>

    <asp:ValidationSummary
      ID="vsMovies"
      runat="server"
      CssClass="status-banner status-error validation-summary"
      ValidationGroup="MoviesGroup"
    />

    <section class="crud-layout">
      <article class="form-card">
        <h2 class="card-title">Movie Form</h2>
        <asp:HiddenField ID="hfCurrentMovieId" runat="server" />
        <div class="form-grid">
          <div class="field-span-6">
            <label class="field-label" for="<%= txtMovieId.ClientID %>"
              >Movie ID</label
            >
            <asp:TextBox
              ID="txtMovieId"
              runat="server"
              CssClass="text-input"
              TextMode="Number"
            />
            <asp:RequiredFieldValidator
              ID="rfvMovieId"
              runat="server"
              ControlToValidate="txtMovieId"
              ErrorMessage="Movie ID is required."
              CssClass="field-error"
              ValidationGroup="MoviesGroup"
              Display="Dynamic"
            />
          </div>
          <div class="field-span-6">
            <label class="field-label" for="<%= txtDuration.ClientID %>"
              >Duration (minutes)</label
            >
            <asp:TextBox
              ID="txtDuration"
              runat="server"
              CssClass="text-input"
              TextMode="Number"
            />
            <asp:RequiredFieldValidator
              ID="rfvDuration"
              runat="server"
              ControlToValidate="txtDuration"
              ErrorMessage="Duration is required."
              CssClass="field-error"
              ValidationGroup="MoviesGroup"
              Display="Dynamic"
            />
            <asp:RangeValidator
              ID="rvDuration"
              runat="server"
              ControlToValidate="txtDuration"
              ErrorMessage="Duration must be greater than zero."
              CssClass="field-error"
              ValidationGroup="MoviesGroup"
              Display="Dynamic"
              Type="Integer"
              MinimumValue="1"
              MaximumValue="99999"
            />
          </div>
          <div class="field-span-12">
            <label class="field-label" for="<%= txtTitle.ClientID %>"
              >Title</label
            >
            <asp:TextBox
              ID="txtTitle"
              runat="server"
              CssClass="text-input"
              MaxLength="200"
            />
            <asp:RequiredFieldValidator
              ID="rfvTitle"
              runat="server"
              ControlToValidate="txtTitle"
              ErrorMessage="Title is required."
              CssClass="field-error"
              ValidationGroup="MoviesGroup"
              Display="Dynamic"
            />
          </div>
          <div class="field-span-6">
            <label class="field-label" for="<%= txtLanguage.ClientID %>"
              >Language</label
            >
            <asp:TextBox
              ID="txtLanguage"
              runat="server"
              CssClass="text-input"
              MaxLength="50"
            />
            <asp:RequiredFieldValidator
              ID="rfvLanguage"
              runat="server"
              ControlToValidate="txtLanguage"
              ErrorMessage="Language is required."
              CssClass="field-error"
              ValidationGroup="MoviesGroup"
              Display="Dynamic"
            />
          </div>
          <div class="field-span-6">
            <label class="field-label" for="<%= txtGenre.ClientID %>"
              >Genre</label
            >
            <asp:TextBox
              ID="txtGenre"
              runat="server"
              CssClass="text-input"
              MaxLength="100"
            />
          </div>
          <div class="field-span-12">
            <label class="field-label" for="<%= txtReleaseDate.ClientID %>"
              >Release Date</label
            >
            <asp:TextBox
              ID="txtReleaseDate"
              runat="server"
              CssClass="text-input"
              TextMode="Date"
            />
          </div>
          <div class="field-span-12">
            <label class="field-label" for="<%= txtDescription.ClientID %>"
              >Description</label
            >
            <asp:TextBox
              ID="txtDescription"
              runat="server"
              CssClass="textarea-input"
              TextMode="MultiLine"
              Rows="5"
            />
          </div>
        </div>
        <div class="action-row">
          <asp:Button
            ID="btnSave"
            runat="server"
            Text="Add Movie"
            CssClass="btn btn-primary"
            ValidationGroup="MoviesGroup"
            OnClick="btnSave_Click"
          />
          <asp:Button
            ID="btnClear"
            runat="server"
            Text="Clear"
            CssClass="btn btn-outline-secondary"
            CausesValidation="false"
            OnClick="btnClear_Click"
          />
        </div>
      </article>

      <article class="grid-card">
        <h2 class="card-title">Movie Catalog</h2>
        <p class="card-subtitle">
          Edit an item by loading it into the form, or delete it from the list
          directly.
        </p>
        <div class="table-responsive">
          <asp:GridView
            ID="gvMovies"
            runat="server"
            AutoGenerateColumns="False"
            CssClass="table table-striped table-hover app-gridview"
            DataKeyNames="MovieID"
            OnRowCommand="gvMovies_RowCommand"
            EmptyDataText="No movie records found."
          >
            <Columns>
              <asp:BoundField DataField="MovieID" HeaderText="Movie ID" />
              <asp:BoundField DataField="Title" HeaderText="Title" />
              <asp:BoundField DataField="Duration" HeaderText="Duration" />
              <asp:BoundField DataField="Language" HeaderText="Language" />
              <asp:BoundField DataField="Genre" HeaderText="Genre" />
              <asp:BoundField
                DataField="ReleaseDate"
                HeaderText="Release Date"
              />
              <asp:TemplateField HeaderText="Actions">
                <ItemTemplate>
                  <div class="grid-actions">
                    <asp:LinkButton
                      ID="btnEditRow"
                      runat="server"
                      Text="Edit"
                      CommandName="SelectMovie"
                      CommandArgument='<%# Eval("MovieID") %>'
                      CssClass="btn btn-sm btn-outline-primary"
                      CausesValidation="false"
                    />
                    <asp:LinkButton
                      ID="btnDeleteRow"
                      runat="server"
                      Text="Delete"
                      CommandName="DeleteMovie"
                      CommandArgument='<%# Eval("MovieID") %>'
                      CssClass="btn btn-sm btn-outline-danger"
                      CausesValidation="false"
                      OnClientClick="return confirm('Delete this movie record?');"
                    />
                  </div>
                </ItemTemplate>
              </asp:TemplateField>
            </Columns>
          </asp:GridView>
        </div>
      </article>
    </section>
  </main>
</asp:Content>
