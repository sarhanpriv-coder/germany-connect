using System.Data;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;

namespace GermanyConnect.Helpers;

public static class ProcRunner
{
    // Makes one input for a procedure. A C# null becomes SQL NULL.
    public static SqlParameter P(string name, object? value)
        => new SqlParameter(name, value ?? DBNull.Value);

    // Runs a stored procedure and returns everything it PRINTed.
    public static string Run(DbContext db, string procName, params SqlParameter[] inputs)
    {
        var conn = (SqlConnection)db.Database.GetDbConnection();
        var messages = new List<string>();
        SqlInfoMessageEventHandler listener = (sender, e) => messages.Add(e.Message);

        conn.InfoMessage += listener;              // start listening for PRINTs
        bool openedHere = conn.State != ConnectionState.Open;
        if (openedHere) conn.Open();
        try
        {
            using var cmd = conn.CreateCommand();
            cmd.CommandText = procName;
            cmd.CommandType = CommandType.StoredProcedure;
            cmd.Parameters.AddRange(inputs);

            // Some procedures also SELECT the new id; read through every
            // result so that all PRINT messages arrive.
            using var reader = cmd.ExecuteReader();
            do { while (reader.Read()) { } } while (reader.NextResult());
        }
        finally
        {
            conn.InfoMessage -= listener;          // stop listening
            if (openedHere) conn.Close();
        }
        return string.Join(" ", messages);
    }

    public static bool Succeeded(string message)
        => message.Contains("success", StringComparison.OrdinalIgnoreCase);
}
