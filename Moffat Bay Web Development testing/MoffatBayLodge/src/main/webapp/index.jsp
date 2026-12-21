<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.moffatbay.dao.RoomTypeDAO" %>
<%@ page import="com.moffatbay.model.RoomType" %>
<%@ page import="java.sql.SQLException" %>

<%
//Login session tracking
Boolean loggedIn = (Boolean) session.getAttribute("loggedIn");

    List<RoomType> rooms = null;

    try {
        RoomTypeDAO roomDAO = new RoomTypeDAO();
        rooms = roomDAO.getAllRoomTypes();
    } catch (SQLException e) {
        application.log("Unable to load room types", e);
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
            <a href="index.jsp" aria-current="page">Home</a>
            <a href="about.jsp">About Us</a>
            <a href="#accommodations">Accommodations</a>
            <a href="attractions.jsp">Attractions</a>
            <% if (loggedIn != null  && loggedIn) { %>
                <select onchange="accountRedirect(this)">
   				 <option value="" selected disabled hidden>Account</option>
   				 <option value="myAccount.jsp">My Account</option>
    			 <option value="reservations.jsp">My Reservations</option>
   				 <option value="logout.jsp?pageRedirect=index">Logout</option>
				</select>
             <%   
            } else if(loggedIn == null  || !loggedIn) { %>
            <a href="login.jsp">Log in</a>
            <%} %>
        </nav>
    </header>

    <main>
        <section id="hero">
            <h2>Welcome to Moffat Bay Lodge</h2>

            <img src="<%= request.getContextPath() + "/Images/Fih.png" %>"alt="Fish Image/ Logo Image">

            <p class = "hero-p">
                Experience a relaxing getaway at Moffat Bay Lodge.
            </p>

            <a href="reservation.jsp">Book Now</a>
        </section>
		
		<section id="accommodations">
		    <h2>Accommodations</h2>
		
		    <% if (rooms != null && !rooms.isEmpty()) { %>
		        <% for (RoomType room : rooms) { %>
		            <div class="room">
		                <h3><%= room.getRoomTypeName() %></h3>
		                <a href="reservation.jsp?roomId=<%= room.getRoomTypeId() %>" class="image-link">
		                <img src="<%= request.getContextPath() + "/" + room.getRoomImagePath() %>" alt="<%= room.getRoomTypeName() %>">
		                </a>
		                <p><%= room.getDescription() %></p>
		                <p>Nightly Rate: $<%= String.format("%.2f", room.getNightlyRate()) %></p>
		                <p>Maximum Guests: <%= room.getMaxGuests() %></p>
		            </div>
		        <% } %>
		    <% } else { %>
		        <p>Room information is currently unavailable.</p>
		    <% } %>
		</section>

        <section id="activities">
            <h2>Activities</h2>

            <div class="activity">
                <h3>Hiking</h3>
                <a href="attractions.jsp#hiking" class="image-link"> 
                <img class="image-placeholder" src="<%= request.getContextPath() + "/Images/Hiking.jpg" %>"alt="Hiking image">
                </a>
                <p>Explore scenic trails through lush forests and enjoy beautiful views of Orcas Island.</p>
            </div>

            <div class="activity">
                <h3>Kayaking</h3>
                <a href="attractions.jsp#kayaking" class="image-link">
                <img class="image-placeholder" src="<%= request.getContextPath() + "/Images/Kayaking.jpg" %>"alt="Kayaking image">
                </a>
                <p>Paddle along scenic coastlines and enjoy the peaceful waters of the San Juan Islands.</p>
            </div>

            <div class="activity">
                <h3>Whale Watching</h3>
                <a href="attractions.jsp#whale-watching" class="image-link">
                <img class="image-placeholder" src="<%= request.getContextPath() + "/Images/Whale_Watching.jpg" %>"alt="Whale image ">
                </a>
                <p>Experience the excitement of spotting whales and other marine wildlife in their natural habitat.</p>
            </div>
            <div class="activity">
                <h3>Scuba Diving</h3>
                <a href="attractions.jsp#scuba-diving" class="image-link">
                <img class="image-placeholder" src="<%= request.getContextPath() + "/Images/Scuba_Diving.jpg" %>"alt="Scuba Diving image with coral">
                </a>
                <p>Discover underwater landscapes and diverse marine life in the waters of the Pacific Northwest.</p>
            </div>
        </section>

        <section id="about-location">
            <h2>About / Location</h2>

            <div class="location">
                <h3>Our Location</h3>
                <a href="https://maps.app.goo.gl/iQV1HLu45goiPrra7" class="image-link">
                <img class="image-placeholder" src="<%= request.getContextPath() + "/Images/Map.jpg" %>"alt="Map of the Moffat Bay Lodge area">
                </a>
                <p><b>1624 Rosario Rd, Eastsound, WA 98245</b></p>
            </div>

            <div class="about">
                <h3>About Moffat Bay Lodge</h3>
                <p>Experience the beauty of Washington's San Juan Islands at Moffat Bay Lodge.
                 Enjoy comfortable waterfront accommodations, breathtaking coastal scenery, and unforgettable outdoor adventures in the heart of the Pacific Northwest.</p>
                <a href="about.jsp">Learn More About Us</a>
            </div>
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
