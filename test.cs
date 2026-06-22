using System;
using System.Data;
using MySql.Data.MySqlClient;

class Program {
    static void Main() {
        string connStr = ""server=sg2plmcpnl503891.prod.sin2.secureserver.net;database=Attendance;uid=Designer;pwd=_(uhIso]@z?T;Charset=utf8mb4;"";
        using(var conn = new MySqlConnection(connStr)) {
            conn.Open();
            using(var cmd = new MySqlCommand("SELECT MAX(CAST(AutoId AS UNSIGNED)) AS NextId FROM SystemRegistry", conn)) {
                Console.WriteLine(cmd.ExecuteScalar());
            }
        }
    }
}
