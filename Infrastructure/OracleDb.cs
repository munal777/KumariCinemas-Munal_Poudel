using System;
using System.Configuration;
using System.Data;
using Oracle.ManagedDataAccess.Client;

namespace KumariCinemas.Infrastructure
{
    public static class OracleDb
    {
        private static string ConnectionString
        {
            get
            {
                ConnectionStringSettings settings = ConfigurationManager.ConnectionStrings["OracleConn"];
                if (settings == null || string.IsNullOrWhiteSpace(settings.ConnectionString))
                {
                    throw new ConfigurationErrorsException("Connection string 'OracleConn' was not found.");
                }

                return settings.ConnectionString;
            }
        }

        public static DataTable ExecuteDataTable(string sql, params OracleParameter[] parameters)
        {
            using (OracleConnection connection = new OracleConnection(ConnectionString))
            using (OracleCommand command = CreateCommand(connection, sql, parameters))
            using (OracleDataAdapter adapter = new OracleDataAdapter(command))
            {
                DataTable dataTable = new DataTable();
                adapter.Fill(dataTable);
                return dataTable;
            }
        }

        public static int ExecuteNonQuery(string sql, params OracleParameter[] parameters)
        {
            using (OracleConnection connection = new OracleConnection(ConnectionString))
            using (OracleCommand command = CreateCommand(connection, sql, parameters))
            {
                connection.Open();
                return command.ExecuteNonQuery();
            }
        }

        public static object ExecuteScalar(string sql, params OracleParameter[] parameters)
        {
            using (OracleConnection connection = new OracleConnection(ConnectionString))
            using (OracleCommand command = CreateCommand(connection, sql, parameters))
            {
                connection.Open();
                return command.ExecuteScalar();
            }
        }

        public static OracleParameter Parameter(string name, OracleDbType type, object value)
        {
            OracleParameter parameter = new OracleParameter(name, type);
            parameter.Value = value ?? DBNull.Value;
            return parameter;
        }

        private static OracleCommand CreateCommand(OracleConnection connection, string sql, OracleParameter[] parameters)
        {
            OracleCommand command = connection.CreateCommand();
            command.BindByName = true;
            command.CommandText = sql;
            if (parameters != null)
            {
                command.Parameters.AddRange(parameters);
            }

            return command;
        }
    }
}