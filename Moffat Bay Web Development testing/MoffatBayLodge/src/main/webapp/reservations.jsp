<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="com.moffatbay.dao.RoomTypeDAO" %>
<%@ page import="com.moffatbay.model.RoomType" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="database.ReservationDAO" %>
<%@ page import="com.moffatbay.model.Reservation" %>
<jsp:useBean id="database" class="database.databaseInfo" scope="session" />
<%
Boolean loggedIn = (Boolean) session.getAttribute("loggedIn");

if (loggedIn == null || !loggedIn) {
    response.sendRedirect("login.jsp");
    return;
}

Integer accountId = (Integer) session.getAttribute("accountId");

List<Reservation> reservations = new ArrayList<>();

String search = request.getParameter("search");

ReservationDAO reservationDAO = new ReservationDAO();

if (accountId != null) {
    try {
        if (search != null && !search.trim().isEmpty()) {

            reservations = reservationDAO.searchReservations(
                accountId,
                search.trim()
            );

        } else {

            reservations = reservationDAO.getReservationsByAccountId(accountId);

        }

    } catch (Exception e) {
        e.printStackTrace();
    }
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Moffat Bay Lodge- Reservations</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <header>
        <h1>Moffat Bay Lodge</h1>

         <nav aria-label="Main navigation">
             <a href="index.jsp">Home</a>
            <a href="about.jsp">About Us</a>
            <a href="index.jsp#accommodations">Accommodations</a>
            <a href="attractions.jsp">Attractions</a>
            <select onchange="accountRedirect(this)">
   				 <option value="" selected disabled hidden>Account</option>
   				 <option value="myAccount.jsp">My Account</option>
    			 <option value="reservations.jsp">My Reservations</option>
   				 <option value="logout.jsp">Logout</option>
				</select>
        </nav>
    </header>
    <main>
    <div class="reservation-search">
    <form action="reservations.jsp" method="GET">

        <input
            type="text"
            name="search"
            placeholder="Search by reservation ID or email..."
            value="<%= request.getParameter("search") != null
                ? request.getParameter("search") : "" %>"
        >
        <button type="submit">Search</button>
        <button type="button" onclick="window.location.href='reservations.jsp'"> Clear Search </button>
    </form>
</div>
        <h2>Reservations</h2>
        <section id="reservations-list" aria-label="Reservation">
        <% if (reservations != null && !reservations.isEmpty()) { %>
        <% for (Reservation reservation : reservations) { %>
            <article class="reservations-card" id="<%= reservation.getReservationId() %>">
            <div class="reservation-card-header">
    			<h2>Reserved for <%= reservation.getFirstName() %> <%= reservation.getLastName() %></h2>
				</div>
				<div class="reservation-card-content">
                <img class="reservation-image-placeholder"src="<%= request.getContextPath() + "/" + reservation.getRoomImagePath() %>"alt="Reservation room image">    
                <% if ("Cancelled".equalsIgnoreCase(reservation.getReservationStatus())) { %>
        		<div class="cancelled-overlay">CANCELLED</div>
   				 <% } %>            
                <div class="reservations-info">
                <p><b>Reservation ID: <%= reservation.getReservationId()%></b></p>
               	<p><b>Check In: <%= reservation.getCheckIn()%></b></p>
               	<p><b>Check Out: <%= reservation.getCheckOut() %></b></p>
               	<p><b>Room Type: <%= reservation.getRoomType() %></b></p>
				<p><b>Guests: <%= reservation.getNumberOfGuests() %></b></p>
                </div>
                <a class="view-reservation-btn" href="reservationSummary.jsp?reservationId=<%= reservation.getReservationId() %>"> View Reservation</a>
                </div>
            </article>
           <%  
           } 
        }	
        else{%>
        	<% if (search != null && !search.trim().isEmpty()) { %>
        <p>No reservations found matching your search.</p>
    <% } else { %>
        <p>You currently have no reservations.</p>
    <% } %>
<% } %>
        
        </section>
    </main>

<footer>
        <div class="contact-info">
            <h3>Contact Information</h3>
            <p>Address: 1624 Rosario Rd, Eastsound, WA 98245</p>
            <p>Phone: (360) 519-5800</p>
            <p>Email: moffatbaylodge@gmail.com</p>
        </div>

        <div class="quick-links">
            <h3>Quick Links</h3>
			<a href="index.jsp">Home</a>
            <a href="about.jsp">About Us</a>
            <a href="contact.jsp">Contact Us</a>
            <a href="attractions.jsp">Attractions</a>
        </div>

        <div class="social-media">
            <h3>Social Media</h3>
            <a href="https://x.com/moffat_bay460">Twitter/X</a>
            <a href="https://www.instagram.com/moffat_bay460/">Instagram</a>
            <a href="https://www.facebook.com/moffat_bay460/">Facebook</a>
        </div>

        <p class="copyright">&copy; 2026 Moffat Bay Lodge. All rights reserved.</p>
    </footer>
<script>
function accountRedirect(select) {
    let destination = select.value;
    select.selectedIndex = 0;
    if (destination) {
        window.location.href = destination;
    }
}
</script>
</body>
</html>