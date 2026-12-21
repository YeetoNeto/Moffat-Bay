package com.moffatbay.dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Date;

import com.moffatbay.model.Account;

public class AccountDAO {

    private Connection getConnection() throws SQLException {

        String url = "jdbc:mysql://localhost:3306/moffat_bay";
        String username = System.getenv("MOFFAT_DB_USER");
        String password = System.getenv("MOFFAT_DB_PASSWORD");

        return DriverManager.getConnection(url, username, password);
    }

    public Account getAccountById(int accountId) throws SQLException {
        String sql = """
            SELECT
                u.username,
                ai.first_name,
                ai.last_name,
                ai.date_of_birth,
                ai.email,
                ai.address_line_1,
                ai.address_line_2,
                ai.city,
                ai.state,
                ai.zip_code,
                ai.country
            FROM users u
            JOIN account_information ai
                ON u.account_id = ai.account_id
            WHERE u.account_id = ?
        """;

        try (Connection conn = getConnection();
        		PreparedStatement stmt = conn.prepareStatement(sql)) {stmt.setInt(1, accountId);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    Account account = new Account();
                    account.setAccountId(accountId);
                    account.setUsername(rs.getString("username"));
                    account.setFirstName(rs.getString("first_name"));
                    account.setLastName(rs.getString("last_name"));

                    Date dob = rs.getDate("date_of_birth");
                    account.setDateOfBirth(
                        dob == null ? "" : dob.toString()
                    );
                    account.setEmail(rs.getString("email"));
                    account.setAddressLine1(rs.getString("address_line_1"));
                    account.setAddressLine2(rs.getString("address_line_2"));
                    account.setCity(rs.getString("city"));
                    account.setState(rs.getString("state"));
                    account.setZipCode(rs.getString("zip_code"));
                    account.setCountry(rs.getString("country"));

                    return account;
                }
            }
        }
        return null;
    }

    public boolean updateAccount(Account account) throws SQLException {

        String accountSQL = """
            UPDATE account_information
            SET first_name = ?,
                last_name = ?,
                date_of_birth = ?,
                email = ?,
                address_line_1 = ?,
                address_line_2 = ?,
                city = ?,
                state = ?,
                zip_code = ?,
                country = ?
            WHERE account_id = ?
        """;

        String userSQL = """
            UPDATE users
            SET username = ?
            WHERE account_id = ?
        """;

        try (Connection conn = getConnection()) {
            conn.setAutoCommit(false);
            try {
                int accountRows;
                int userRows;
                try (PreparedStatement stmt = conn.prepareStatement(accountSQL)) {
                    stmt.setString(1, account.getFirstName());
                    stmt.setString(2, account.getLastName());

                    if (account.getDateOfBirth() == null ||
                        account.getDateOfBirth().isBlank()) {
                        stmt.setNull(3, java.sql.Types.DATE);
                    } else {
                        stmt.setDate(3, Date.valueOf(account.getDateOfBirth()));
                    }
                    stmt.setString(4, account.getEmail());
                    stmt.setString(5, account.getAddressLine1());
                    stmt.setString(6, account.getAddressLine2());
                    stmt.setString(7, account.getCity());
                    stmt.setString(8, account.getState());
                    stmt.setString(9, account.getZipCode());
                    stmt.setString(10, account.getCountry());
                    stmt.setInt(11, account.getAccountId());

                    accountRows = stmt.executeUpdate();
                }
                try (PreparedStatement stmt =
                         conn.prepareStatement(userSQL)) {

                    stmt.setString(1, account.getUsername());
                    stmt.setInt(2, account.getAccountId());

                    userRows = stmt.executeUpdate();
                }
                if (accountRows != 1 || userRows != 1) {
                    throw new SQLException("Account update failed.");
                }
                conn.commit();
                return true;
            } catch (Exception e) {
               conn.rollback();
                if (e instanceof SQLException) {
                    throw (SQLException) e;
                }
                throw new SQLException("Unable to update account.", e);
            } finally {
                conn.setAutoCommit(true);
            }
        }
    }
}