
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
/*
 * Name: Brady Heinz
 * Project: Moffat Bay Lodge
 * Assignment: Module 7
 * Description: Displays the About Us page, including lodge
 * information, amenities, location, and contact information.
 */

// About Us page information
String pageTitle = "About Moffat Bay Lodge";

String welcomeMessage = "Welcome to Moffat Bay Lodge, a relaxing "
        + "destination for guests looking to enjoy nature, "
        + "comfortable accommodations, and outdoor activities.";

String storyMessage = "Moffat Bay Lodge offers guests a peaceful "
        + "getaway surrounded by natural beauty. Our goal is to "
        + "provide a welcoming environment for families, couples, "
        + "and travelers.";
       	//Login session tracking
        Boolean loggedIn = (Boolean) session.getAttribute("loggedIn");
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Moffat Bay Lodge - About Us</title>
    <link rel="stylesheet" href="style.css">
</head>

<body>

<header>
    <h1>Moffat Bay Lodge</h1>

    <nav aria-label="Main navigation">
         <a href="index.jsp">Home</a>
            <a href="about.jsp" aria-current="page">About Us</a>
            <a href="index.jsp#accommodations">Accommodations</a>
            <a href="attractions.jsp">Attractions</a>
            <% if (loggedIn != null  && loggedIn) { %>
                <select onchange="accountRedirect(this)">
   				 <option value="" selected disabled hidden>Account</option>
   				 <option value="myAccount.jsp">My Account</option>
    			 <option value="reservations.jsp">My Reservations</option>
   				 <option value="logout.jsp?pageRedirect=about">Logout</option>
				</select>
             <%   
            } else if(loggedIn == null  || !loggedIn) { %>
            <a href="login.jsp">Log in</a>
            <%} %>
    </nav>
</header>

<main>

    <!-- About Us Introduction -->
    <section id="about-intro">
        <h2><%= pageTitle %></h2>
        <p><%= welcomeMessage %></p>
    </section>

    <!-- Our Story -->
    <section id="our-story">
        <h2>Our Story</h2>
        <p><%= storyMessage %></p>
    </section>

    <!-- Amenities -->
    <section id="amenities">
        <h2>Our Amenities</h2>

        <ul>
            <li>Comfortable guest accommodations</li>
            <li>Outdoor recreational activities</li>
            <li>Scenic surroundings</li>
            <li>Relaxing atmosphere</li>
        </ul>
    </section>

    <!-- Location -->
    <section id="about-page-location">
        <h2>Our Location</h2>       
        <a href="https://maps.app.goo.gl/iQV1HLu45goiPrra7" class="image-link">
        <img class="image-placeholder" src="<%= request.getContextPath() + "/Images/Map.jpg" %>"alt="Map of the Moffat Bay Lodge area">
        </a>
        <p><b>1624 Rosario Rd, Eastsound, WA 98245</b></p>
    </section>

    <!-- Contact Information -->
    <section id="contact-section">
        <h2>Contact Information</h2>

        <p>
            Have questions about Moffat Bay Lodge?
            Reach out to us using the information below.
        </p>
        <p>Phone: (360) 519-5800</p>
        <p>Email: moffatbaylodge@gmail.com</p>
        <p>Have Questions? You can also directly contact us <a href="contact.jsp">here</a> </p>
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
