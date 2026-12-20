<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.util.List" %>
<%@ page import="com.moffatbay.dao.RoomTypeDAO" %>
<%@ page import="com.moffatbay.model.RoomType" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.temporal.ChronoUnit"%>
<%@ page import="java.math.BigDecimal" %>
<jsp:useBean id="database" class="database.databaseInfo" scope="session" />
<%
Boolean loggedIn = (Boolean) session.getAttribute("loggedIn");

if (loggedIn == null || !loggedIn) {
    response.sendRedirect("login.jsp");
    return;
}
List<RoomType> rooms = null;
String todayDate = LocalDate.now().toString();
String roomId = request.getParameter("roomId");
if (roomId == null || roomId.isEmpty()) {
    roomId = "1";
}
String selectedRoomId = request.getParameter("roomId");
try {
    RoomTypeDAO roomDAO = new RoomTypeDAO();
    rooms = roomDAO.getAllRoomTypes();
} catch (SQLException e) {
    application.log("Unable to load room types", e);
}

if ("POST".equalsIgnoreCase(request.getMethod())) {
	String action = request.getParameter("action");
	if ("cancel".equals(action)) {
        response.sendRedirect("index.jsp");
        return;
    }
	Integer accountId = (Integer) session.getAttribute("accountId");
	String firstName = request.getParameter("firstName");
    String lastName = request.getParameter("lastName");

    Integer numGuests = Integer.parseInt(request.getParameter("numGuests"));
    Integer roomTypeId = Integer.parseInt(request.getParameter("roomTypeId"));

    String date1 = request.getParameter("date1");
    String date2 = request.getParameter("date2");
    

    String requests = request.getParameter("requests");
    BigDecimal total = null;

    LocalDate checkIn = LocalDate.parse(date1);
    LocalDate checkOut = LocalDate.parse(date2);

    long nights = ChronoUnit.DAYS.between(checkIn, checkOut);

    for (RoomType room : rooms) {
        if (room.getRoomTypeId() == roomTypeId) {
            total = BigDecimal.valueOf(room.getNightlyRate())
                              .multiply(BigDecimal.valueOf(nights));
            break;
        }
    }

 // "Confirmed" is status we are skipping payment section
    int reservationId = database.addReservation(accountId, firstName, lastName, roomTypeId, numGuests, "Confirmed", date1, date2, requests, total);

    if (reservationId > 0) {
        response.sendRedirect(
            "reservationSummary.jsp?reservationId=" + reservationId
        );
        return;
    }
}
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Moffat Bay Lodge- Home</title>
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
    			 <option value="reservations.jsp">My Reservations</option>
   				 <option value="logout.jsp">Logout</option>
				</select>
        </nav>
    </header>

    <main>
        <div class="reservation">
            <h2>Reservation Information</h2>
            <form method="POST">
            
            <label for="firstName">First Name: </label>
            <input type="text" id="firstName" name="firstName">
            <br><br>
            <label for="lastName">Last Name: </label>
            <input type="text" id="lastName" name="lastName">
            <br><br>
            <br><br>
            <label for="guests">Number of Guests:</label>
			<select id="guests" name="numGuests">
    			<option value="1">1 Guest</option>
			</select>

            <br><br>
            <label for="rooms">Reservation Room</label>
			<select id="rooms" name="roomTypeId">
   	 			<% if (rooms != null && !rooms.isEmpty()) { %>
        				<% for (RoomType room : rooms) { %>
            				<option value="<%= room.getRoomTypeId() %>"
                				data-max-guests="<%= room.getMaxGuests() %>"
                				<%= String.valueOf(room.getRoomTypeId()).equals(roomId) ? "selected" : "" %>>
                				<%= room.getRoomTypeName() + " $" + String.format(java.util.Locale.US, "%.2f", room.getNightlyRate()) %>
            				</option>
        				<% } %>
    				<% } else { %>
        				<option value="1">Default Room, Other Room options unavailable</option>
    				<% } %>
			</select>
            <br><br>
            <label for="date">Reservation Check In Date:</label>
            <input type="date" id="date1" name="date1" min="<%= todayDate %>"  required>
            <br><br>
            <label for="date">Reservation Check out Date:</label>
            <input type="date" id="date2" name="date2" min="<%= todayDate %>"required>
            <br><br>
            <label for="requests">Special Requests:</label>
            <br>
            <textarea id="requests" name="requests" placeholder="Any special requests?" rows="4" cols="40" maxlength="500"></textarea>
            <br><br>
            <h2>Payment Information</h2>

            <label for="cardName">Name on Card:</label>
            <input type="text" id="cardName">
            <br><br>
            <label for="cardNumber">Card Number:</label>
            <input type="text" id="cardNumber" minlength="19" maxlength="19" required>
            <br><br>
            <label for="expiration">Expiration Date:</label>
            <input type="text" id="expiration" placeholder="MM/YY" maxlength="5" required> 
            <br><br>
            <label for="cvv">CVV:</label>
            <input type="text" id="cvv" maxlength="3" required>
            <br><br>
            <button type="submit" name="action" value="cancel"> Cancel Reservation</button> 
            <button type="submit" name="action" value="submit"> Submit Reservation</button>
            </form>
        </div>
        <br>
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

        <p>&copy; 2026 Moffat Bay Lodge. All rights reserved.</p>
    </footer>
<script>
// This is to dynamically update the max guests dropdown based off selected room
const roomDropdown = document.getElementById("rooms");
const guestDropdown = document.getElementById("guests");

function updateGuestLimit() {
    const selectedRoom = roomDropdown.options[roomDropdown.selectedIndex];
    const maxGuests = parseInt(selectedRoom.dataset.maxGuests);

    guestDropdown.innerHTML = "";

    for (let i = 1; i <= maxGuests; i++) {
        const option = document.createElement("option");
        option.value = i;
        option.textContent = i + (i === 1 ? " Guest" : " Guests");

        guestDropdown.appendChild(option);
    }
}

roomDropdown.addEventListener("change", updateGuestLimit);

// Set initial guest limit
updateGuestLimit();
</script>
<script>
//This is to force a / for MM/YY for card payment
document.getElementById("expiration").addEventListener("input", function() {
    let value = this.value.replace(/\D/g, "");

    if (value.length > 2) {
        value = value.substring(0, 2) + "/" + value.substring(2, 4);
    }

    this.value = value;
});
</script>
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