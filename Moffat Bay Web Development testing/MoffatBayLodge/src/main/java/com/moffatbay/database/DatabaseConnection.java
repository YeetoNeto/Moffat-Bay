package com.moffatbay.database;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import io.github.cdimascio.dotenv.Dotenv;

public class DatabaseConnection {

    public static Connection getConnection() throws SQLException {

        Dotenv dotenv = Dotenv.configure()
                .directory(System.getProperty("moffat.env.dir"))
                .load();

        String url = dotenv.get("MOFFAT_DB_URL");
        String username = dotenv.get("MOFFAT_DB_USER");
        String password = dotenv.get("MOFFAT_DB_PASSWORD");

        if (url == null || username == null || password == null) {
            throw new SQLException("Database credentials are not configured.");
        }

        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("MySQL JDBC driver not found", e);
        }

        return DriverManager.getConnection(url, username, password);
    }
}