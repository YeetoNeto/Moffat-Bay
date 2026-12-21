<%@ page contentType="text/plain;charset=UTF-8" %>
<%@ page import="com.moffatbay.dao.RoomTypeDAO" %>

<%
    String roomTypeId = request.getParameter("roomTypeId");
    String checkIn = request.getParameter("checkIn");
    String checkOut = request.getParameter("checkOut");

    try {
        RoomTypeDAO dao = new RoomTypeDAO();

        Integer available = dao.getAvailableRooms(
            Integer.parseInt(roomTypeId),
            checkIn,
            checkOut
        );

        out.print(available);

    } catch (Exception e) {
        application.log("Availability lookup failed", e);
        response.setStatus(500);
    }
%>