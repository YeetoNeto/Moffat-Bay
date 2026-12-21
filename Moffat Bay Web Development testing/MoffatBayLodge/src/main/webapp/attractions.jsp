<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Moffat Bay Lodge - Attractions</title>
    <link rel="stylesheet" href="style.css">
</head>
<% //Login session tracking
Boolean loggedIn = (Boolean) session.getAttribute("loggedIn"); %>
<body>
    <header>
        <h1>Moffat Bay Lodge</h1>
        <nav aria-label="Main navigation">
             <a href="index.jsp">Home</a>
            <a href="about.jsp">About Us</a>
            <a href="index.jsp#accommodations ">Accommodations</a>
            <a href="attractions.jsp" aria-current="page">Attractions</a>
            <% if (loggedIn != null  && loggedIn) { %>
                <select onchange="accountRedirect(this)">
   				 <option value="" selected disabled hidden>Account</option>
   				 <option value="myAccount.jsp">My Account</option>
    			 <option value="reservations.jsp">My Reservations</option>
   				 <option value="logout.jsp?pageRedirect=attractions">Logout</option>
				</select>
             <%   
            } else if(loggedIn == null  || !loggedIn) { %>
            <a href="login.jsp">Log in</a>
            <%} %>
        </nav>
    </header>

    <main>
        <section id="attractions-intro">
            <h2>Explore Attractions Near Moffat Bay Lodge</h2>
            <p>Make the most of your stay by exploring outdoor activities around Moffat Bay Lodge. Whether you prefer relaxing on the water or exploring nature, there is something for everyone.</p>
        </section>

        <section id="attractions-list" aria-label="Available activities">
            <article class="attraction-card" id="hiking">
                <img class="image-placeholder" src="<%= request.getContextPath() + "/Images/Hiking.jpg" %>"alt="Kayaking image">
                <h3>Hiking</h3>
                <p>Explore scenic trails and enjoy the natural surroundings. Hiking is a great way to spend time outdoors during your visit.</p>
            </article>
            <article class="attraction-card" id="kayaking">
                <img class="image-placeholder" src="<%= request.getContextPath() + "/Images/Kayaking.jpg" %>"alt="Kayaking image">
                <h3>Kayaking</h3>
                <p>Get out on the water and take in the scenery while kayaking. It is a fun activity for guests who enjoy being active outdoors.</p>
            </article>
            <article class="attraction-card" id="whale-watching">
                <img class="image-placeholder" src="<%= request.getContextPath() + "/Images/Whale_Watching.jpg" %>"alt="Kayaking image">
                <h3>Whale Watching</h3>
                <p>Enjoy the opportunity to see marine wildlife in the surrounding area. Whale watching can be a memorable part of your trip.</p>
            </article>
            <article class="attraction-card" id="scuba-diving">
                <img class="image-placeholder" src="<%= request.getContextPath() + "/Images/Scuba_Diving.jpg" %>"alt="Kayaking image">
                <h3>Scuba Diving</h3>
                <p>Discover what is beneath the water's surface. Guests interested in underwater adventures can explore local scuba diving opportunities.</p>
            </article>
        </section>

        <section id="attractions-next-step">
            <h2>Ready to Plan Your Stay?</h2>
            <p>Learn more about our accommodations or contact the lodge with questions about your visit.</p>
            <a class="attraction-button" href="index.jsp#accommodations">View Accommodations</a>
            <a class="attraction-button" href="about.jsp#contact-section">Contact Us</a>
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
