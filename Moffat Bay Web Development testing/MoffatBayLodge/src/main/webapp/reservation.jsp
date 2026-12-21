<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.util.List" %>
<%@ page import="com.moffatbay.dao.RoomTypeDAO" %>
<%@ page import="com.moffatbay.model.RoomType" %>
<%@ page import="java.math.BigDecimal" %>
<%@ page import="java.time.LocalDate" %>
<%@ page import="java.time.temporal.ChronoUnit"%>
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
    int reservationId = database.addReservation(accountId, firstName, lastName, roomTypeId, numGuests, "Pending", date1, date2, requests, total);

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
    <title>Moffat Bay Lodge- Reservation</title>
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
    <div class="reservation-layout">
        <div class="reservation">
        	<div class="reservation-banner">
    		<img id="roomBanner" src="images/room1.jpg" alt="Selected room">
			</div>
			 <div class="reservation-content">
            <h2>Reservation Information</h2>
            <form method="POST">
            
            <div class="reservation-section">
            <h3>Guest Information</h3>
            <label for="firstName">First Name: </label>
            <input type="text" id="firstName" name="firstName" required>
            <label for="lastName">Last Name: </label>
            <input type="text" id="lastName" name="lastName" required>
            </div>
            
            <div class="reservation-section">
            <h3>Room Information</h3>
            <label for="guests">Number of Guests:</label>
			<select id="guests" name="numGuests">
    			<option value="1">1 Guest</option>
			</select>
            <label for="rooms">Reservation Room</label>
			<select id="rooms" name="roomTypeId">
   	 			<% if (rooms != null && !rooms.isEmpty()) { %>
        				<% for (RoomType room : rooms) { %>
            				<option value="<%= room.getRoomTypeId() %>"
            						data-room-name="<%= room.getRoomTypeName() %>"
            						data-rate="<%= room.getNightlyRate() %>"
        							data-max-guests="<%= room.getMaxGuests() %>"
        							data-image="<%= room.getRoomImagePath() %>"
        							<%= String.valueOf(room.getRoomTypeId()).equals(roomId) ? "selected" : "" %>>
    								<%= room.getRoomTypeName() %>
							</option>
        				<% } %>
    				<% } else { %>
        				<option value="1">Default Room, Other Room options unavailable</option>
    				<% } %>
			</select>
            <label for="date">Reservation Check In Date:</label>
            <input type="date" id="date1" name="date1" min="<%= todayDate %>"  required>
            <label for="date">Reservation Check out Date:</label>
            <input type="date" id="date2" name="date2" min="<%= todayDate %>"required>
            <label for="requests">Special Requests:</label>
            <textarea id="requests" name="requests" placeholder="Any special requests?" rows="4" cols="40" maxlength="500"></textarea>
            </div>
            <button type="submit" name="action" value="submit">Submit Reservation</button>
            </form>
            </div>
           </div>
           <div class="room-summary">
            <h2>Room Information</h2>

            <h3 id="summaryRoomName">Select a Room</h3>

            <p id="summaryRoomRate">Nightly Rate: --</p>
            
            <p id="summaryAvailability">Available Rooms: --</p>

            <hr>

            <h3>Stay Information</h3>

            <p>Check-in: <span id="summaryCheckIn">--</span></p>
            <p>Check-out: <span id="summaryCheckOut">--</span></p>
            <p>Nights: <span id="summaryNights">0</span></p>

            <hr>

            <h3>Estimated Total</h3>
            <h2 id="summaryTotal">$0.00</h2>
        </div>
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
function accountRedirect(select) {
    let destination = select.value;
    select.selectedIndex = 0;
    if (destination) {
        window.location.href = destination;
    }
}
</script>
<script>
/* For room image */
const roomBanner = document.getElementById("roomBanner");
function updateRoomBanner() {
    const selectedOption = roomDropdown.options[roomDropdown.selectedIndex];
    const imagePath = selectedOption.dataset.image;
    if (imagePath) {
        roomBanner.src = imagePath;
    }
}
roomDropdown.addEventListener("change", updateRoomBanner);
// Set the initial image
updateRoomBanner();
</script>
<script>
//Room Summary javascript
const summaryRoomName = document.getElementById("summaryRoomName");
const summaryRoomRate = document.getElementById("summaryRoomRate");
const summaryCheckIn = document.getElementById("summaryCheckIn");
const summaryCheckOut = document.getElementById("summaryCheckOut");
const summaryNights = document.getElementById("summaryNights");
const summaryTotal = document.getElementById("summaryTotal");
const checkInInput = document.getElementById("date1");
const checkOutInput = document.getElementById("date2");

function updateRoomSummary() {
    // Get selected room
    const selectedRoom = roomDropdown.options[roomDropdown.selectedIndex];
    const roomName = selectedRoom.dataset.roomName;
    const nightlyRate = parseFloat(selectedRoom.dataset.rate);
    // Get selected dates
    const checkIn = checkInInput.value;
    const checkOut = checkOutInput.value;
    // Update room information
    summaryRoomName.textContent = roomName || "Select a Room";

    summaryRoomRate.textContent = Number.isFinite(nightlyRate)
        ? "Nightly Rate: $" + nightlyRate.toFixed(2)
        : "Nightly Rate: --";

    // Update dates
    summaryCheckIn.textContent = checkIn || "--";
    summaryCheckOut.textContent = checkOut || "--";

    // Calculate nights
    let nights = 0;

    if (checkIn && checkOut) {
        const start = new Date(checkIn + "T00:00:00");
        const end = new Date(checkOut + "T00:00:00");

        const difference = Math.round(
            (end - start) / 86400000
        );
        if (difference > 0) {
            nights = difference;
        }
    }
    summaryNights.textContent = nights;
    // Calculate total
    const total = Number.isFinite(nightlyRate)
        ? nightlyRate * nights
        : 0;

    summaryTotal.textContent = "$" + total.toFixed(2);
}
// Update whenever room or dates change
roomDropdown.addEventListener("change", updateRoomSummary);
checkInInput.addEventListener("change", updateRoomSummary);
checkOutInput.addEventListener("change", updateRoomSummary);
// Initial update when page loads
updateRoomSummary();
</script>

<script>
const summaryAvailability = document.getElementById("summaryAvailability");
async function updateAvailability() {
    console.log("Checking availability...");
    const selectedRoom = roomDropdown.options[roomDropdown.selectedIndex];
    const roomId = selectedRoom.value;
    const checkIn = checkInInput.value;
    const checkOut = checkOutInput.value;

    if (!roomId || !checkIn || !checkOut) {
        summaryAvailability.textContent = "Availability: --";
        return;
    }
    if (checkOut <= checkIn) {
        summaryAvailability.textContent = "Available Rooms: Invalid dates";
        return;
    }
    try {
    	const url = "checkAvailability.jsp?roomTypeId=" + encodeURIComponent(roomId) + "&checkIn=" + encodeURIComponent(checkIn) + "&checkOut=" + encodeURIComponent(checkOut);

        console.log("Request URL:", url);

        const response = await fetch(url);

        console.log("Response status:", response.status);

        if (!response.ok) {
            throw new Error("HTTP error: " + response.status);
        }

        const availableRooms = await response.text();
        console.log("Availability response:", availableRooms);
        console.log("HTTP Status:", response.status);

        console.log("Available rooms:", availableRooms);

        summaryAvailability.textContent =
            "Available Rooms: " + availableRooms;

    } catch (error) {

        console.error("Availability error:", error);

        summaryAvailability.textContent =
            "Availability: Unable to check";
    }
}
roomDropdown.addEventListener("change", updateAvailability);
checkInInput.addEventListener("change", updateAvailability);
checkOutInput.addEventListener("change", updateAvailability);

updateAvailability();
</script>

</body>
</html>