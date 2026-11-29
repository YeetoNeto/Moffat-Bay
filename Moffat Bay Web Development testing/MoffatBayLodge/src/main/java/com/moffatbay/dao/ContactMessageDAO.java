package com.moffatbay.dao;

import com.moffatbay.database.DatabaseConnection;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

public class ContactMessageDAO {
	
	public boolean saveMessage(String name, String email,
							   String subject, String message)
			throws SQLException {
		
		String sql = "INSERT INTO Contact_Messages "
				+ "(full_name, email, subject, message) "
				+ "VALUES (?, ?, ?, ?)";
		
		try (Connection conn = DatabaseConnection.getConnection();
			PreparedStatement stmt = conn.prepareStatement(sql)) {
			
			stmt.setString(1, name);
			stmt.setString(2, email);
			stmt.setString(3, subject);
			stmt.setString(4,  message);
			
			return stmt.executeUpdate() == 1;
		}
	}
}
