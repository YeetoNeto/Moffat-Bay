package database;


import java.sql.*;
import java.util.*;
import org.mindrot.jbcrypt.BCrypt;
import java.io.Serializable;
import java.math.BigDecimal;
import io.github.cdimascio.dotenv.Dotenv;

public class databaseInfo {
	
	public Integer getLogin(String login_user, String login_pass) {
		try {
		    Dotenv dotenv = Dotenv.configure()
		        .directory(System.getProperty("moffat.env.dir"))
		        .load();

		    String url = dotenv.get("MOFFAT_DB_URL");
		    String username = dotenv.get("MOFFAT_DB_USER");
		    String password = dotenv.get("MOFFAT_DB_PASSWORD");
			Class.forName("com.mysql.cj.jdbc.Driver");
			Connection conn = DriverManager.getConnection(url,username, password);
			String sql = "SELECT account_id, password FROM users WHERE username = ?";
			java.sql.PreparedStatement ps = conn.prepareStatement(sql);
			ps.setString(1, login_user);
			ResultSet rs = ps.executeQuery();
			if (rs.next()) {
			    // User exists
				String hashPass = rs.getString("password");
				int accountId = rs.getInt("account_id");
				if (BCrypt.checkpw(login_pass, hashPass)) {
					conn.close();
					System.out.println("Password is correct");
					return accountId;
				}
				else {
					conn.close();
					System.out.println("Password is incorrect");
					return -1;
				}
			} 
			else {
				conn.close();
				System.out.println("User not found!");
			    return -2;
			}
		} catch (ClassNotFoundException e) {
		    e.printStackTrace();
		    return -3;
		} catch (SQLException e) {
			e.printStackTrace();
			return -4;
		}
	}
	
	public Integer addReservation(Integer accountId, String firstName, String lastName, Integer roomTypeId, Integer guests, String status, String date1, String date2,  String requests, BigDecimal total) {
		Dotenv dotenv = Dotenv.configure()
		        .directory(System.getProperty("moffat.env.dir"))
		        .load();

		String url = dotenv.get("MOFFAT_DB_URL");
		String username = dotenv.get("MOFFAT_DB_USER");
		String password = dotenv.get("MOFFAT_DB_PASSWORD");
		Connection conn = null;
		java.sql.PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			Class.forName("com.mysql.cj.jdbc.Driver");
			conn = DriverManager.getConnection(url,username, password);
			String sql = "INSERT INTO reservations " + "(account_id, room_type_id, check_in_date, check_out_date, number_of_guests, reservation_status, total_price, special_requests, first_name, last_name) " + "VALUES (? , ?,?, ?, ?, ?, ?, ?, ?, ?)";
			ps = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS);
			ps.setInt(1, accountId);
			ps.setInt(2, roomTypeId);
			ps.setDate(3, java.sql.Date.valueOf(date1));
			ps.setDate(4, java.sql.Date.valueOf(date2));
			ps.setInt(5, guests);
			ps.setString(6, status);
			ps.setBigDecimal(7, total);
			ps.setString(8, requests);
			ps.setString(9, firstName);
			ps.setString(10, lastName);

			ps.executeUpdate();
			
			// Retrieve generated reservation ID
			rs = ps.getGeneratedKeys();
			if (rs.next()) {
				return rs.getInt(1);
			} 
			else {
				System.out.println("Reservation not found!");
			    return -1;
			}
		} catch (ClassNotFoundException e) {
		    e.printStackTrace();
		    return -2;
		} catch (SQLException e) {
			e.printStackTrace();
			return -3;
		} finally {
			try {
		        if (rs != null) rs.close();
		        if (ps != null) ps.close();
		        if (conn != null) conn.close();

		    } catch (SQLException e) {
		    	e.printStackTrace();
		    }
		}
		
	}
       
	public boolean changePassword(Integer accountId, String currentPassword, String newPassword) {

	    Dotenv dotenv = Dotenv.configure()
	            .directory(System.getProperty("moffat.env.dir"))
	            .load();

	    String url = dotenv.get("MOFFAT_DB_URL");
	    String username = dotenv.get("MOFFAT_DB_USER");
	    String password = dotenv.get("MOFFAT_DB_PASSWORD");

	    String sql = "SELECT password FROM users WHERE account_id = ?";

	    try {
	        Class.forName("com.mysql.cj.jdbc.Driver");

	        try (Connection conn = DriverManager.getConnection(url, username, password);
	             PreparedStatement ps = conn.prepareStatement(sql)) {

	            ps.setInt(1, accountId);

	            try (ResultSet rs = ps.executeQuery()) {

	                if (!rs.next()) {
	                    return false;
	                }

	                String storedHash = rs.getString("password");

	                // Verify the current password
	                if (!BCrypt.checkpw(currentPassword, storedHash)) {
	                    return false;
	                }

	                // Hash the new password
	                String newHash = BCrypt.hashpw(newPassword, BCrypt.gensalt(12));

	                String updateSql = "UPDATE users SET password = ? WHERE account_id = ?";

	                try (PreparedStatement updatePs = conn.prepareStatement(updateSql)) {

	                    updatePs.setString(1, newHash);
	                    updatePs.setInt(2, accountId);

	                    return updatePs.executeUpdate() == 1;
	                }
	            }
	        }

	    } catch (ClassNotFoundException | SQLException e) {
	        e.printStackTrace();
	        return false;
	    }
	}
}

