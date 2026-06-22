Imports MySql.Data.MySqlClient
Module Module1
    Sub Main()
        Dim conn As New MySqlConnection("Server=localhost;Database=attendance;Uid=root;Pwd=;")
        conn.Open()
        Dim cmd As New MySqlCommand("ALTER TABLE InventoryRegistry ADD Brand VARCHAR(100), ADD Model VARCHAR(255);", conn)
        Try
            cmd.ExecuteNonQuery()
            Console.WriteLine("Added Brand and Model")
        Catch ex As Exception
            Console.WriteLine(ex.Message)
        End Try
        conn.Close()
    End Sub
End Module
