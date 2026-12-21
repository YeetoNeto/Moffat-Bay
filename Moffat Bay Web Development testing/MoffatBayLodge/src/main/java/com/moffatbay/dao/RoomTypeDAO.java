
package com.moffatbay.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import com.moffatbay.database.DatabaseConnection;
import com.moffatbay.model.RoomType;

public class RoomTypeDAO {

    public List<RoomType> getAllRoomTypes() throws SQLException {
        List<RoomType> rooms = new ArrayList<>();

        String sql = "SELECT room_type_id, room_type_name, " +
                     "description, nightly_rate, max_guests, image_path " +
                     "FROM Room_Types ORDER BY room_type_id";

        try (Connection connection = DatabaseConnection.getConnection();
             PreparedStatement statement = connection.prepareStatement(sql);
             ResultSet results = statement.executeQuery()) {

            while (results.next()) {
                RoomType room = new RoomType(
                    results.getInt("room_type_id"),
                    results.getString("room_type_name"),
                    results.getString("description"),
                    results.getDouble("nightly_rate"),
                    results.getInt("max_guests"),
                    results.getString("image_path")
                );

                rooms.add(room);
            }
        }

        return rooms;
    }
    
    public Integer getAvailableRooms(Integer roomTypeId, String checkIn, String checkOut) throws SQLException {

        String sql = """
            SELECT rt.room_availability - COUNT(r.reservation_id)
                AS available_rooms
            FROM Room_Types rt
            LEFT JOIN Reservations r
                ON r.room_type_id = rt.room_type_id
                AND r.reservation_status IN ('Pending', 'Confirmed')
                AND r.check_in_date < ?
                AND r.check_out_date > ?
            WHERE rt.room_type_id = ?
            GROUP BY rt.room_availability
            """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, checkOut);
            stmt.setString(2, checkIn);
            stmt.setInt(3, roomTypeId);

            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt("available_rooms");
                }
            }
        }

        return 0;
    }
}
