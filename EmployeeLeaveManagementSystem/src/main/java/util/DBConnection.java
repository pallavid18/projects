package util;

import java.sql.*;

public class DBConnection {
    public static Connection getConnection() {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            return DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/leave_db",
                "root",
                "pallavi2015"
            );
        } catch (Exception e) {
            e.printStackTrace();
        }
        return null;
    }
}