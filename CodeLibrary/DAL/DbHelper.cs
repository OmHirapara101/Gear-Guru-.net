using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace GearGuruWeb.DAL
{
    /// <summary>
    /// Central ADO.NET helper. Every DAL class routes its stored-procedure calls
    /// through this class so connection handling, parameterization and disposal
    /// are implemented in exactly one place (Single Responsibility / DRY).
    /// </summary>
    public sealed class DbHelper
    {
        private static readonly string ConnectionString =
            ConfigurationManager.ConnectionStrings["GearGuruConnection"].ConnectionString;

        /// <summary>Executes a stored procedure and returns the results as a DataTable.</summary>
        public static DataTable ExecuteTable(string spName, params SqlParameter[] parameters)
        {
            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(spName, conn) { CommandType = CommandType.StoredProcedure })
            {
                if (parameters != null) cmd.Parameters.AddRange(parameters);
                var table = new DataTable();
                using (var adapter = new SqlDataAdapter(cmd))
                {
                    adapter.Fill(table);
                }
                return table;
            }
        }

        /// <summary>Executes a stored procedure that returns no result set (INSERT/UPDATE/DELETE).</summary>
        public static int ExecuteNonQuery(string spName, params SqlParameter[] parameters)
        {
            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(spName, conn) { CommandType = CommandType.StoredProcedure })
            {
                if (parameters != null) cmd.Parameters.AddRange(parameters);
                conn.Open();
                return cmd.ExecuteNonQuery();
            }
        }

        /// <summary>Executes a stored procedure and returns a single scalar value.</summary>
        public static object ExecuteScalar(string spName, params SqlParameter[] parameters)
        {
            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(spName, conn) { CommandType = CommandType.StoredProcedure })
            {
                if (parameters != null) cmd.Parameters.AddRange(parameters);
                conn.Open();
                return cmd.ExecuteScalar();
            }
        }

        /// <summary>
        /// Executes a stored procedure that has one or more OUTPUT parameters (e.g. new identity value)
        /// and returns the SqlCommand's Parameters collection so callers can read the output values.
        /// </summary>
        public static SqlParameterCollection ExecuteWithOutput(string spName, params SqlParameter[] parameters)
        {
            using (var conn = new SqlConnection(ConnectionString))
            using (var cmd = new SqlCommand(spName, conn) { CommandType = CommandType.StoredProcedure })
            {
                if (parameters != null) cmd.Parameters.AddRange(parameters);
                conn.Open();
                cmd.ExecuteNonQuery();
                var outputCopy = new List<SqlParameter>();
                return cmd.Parameters;
            }
        }

        public static SqlParameter Param(string name, object value)
        {
            return new SqlParameter(name, value ?? DBNull.Value);
        }

        public static SqlParameter OutputParam(string name, SqlDbType type, int size = 0)
        {
            var p = size > 0 ? new SqlParameter(name, type, size) : new SqlParameter(name, type);
            p.Direction = ParameterDirection.Output;
            return p;
        }
    }
}
