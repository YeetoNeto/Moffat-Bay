<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="com.moffatbay.dao.ContactMessageDAO" %>
<%@ page import="java.sql.SQLException" %>

<%
    request.setCharacterEncoding("UTF-8");

    String feedback = "";
    Boolean loggedIn = (Boolean) session.getAttribute("loggedIn");
    boolean success = false;

    if ("POST".equalsIgnoreCase(request.getMethod())) {

        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String subject = request.getParameter("subject");
        String message = request.getParameter("message");

        if (name == null || name.trim().isEmpty()
                || email == null || email.trim().isEmpty()
                || subject == null || subject.trim().isEmpty()
                || message == null || message.trim().isEmpty()) {

            feedback = "Please complete all required fields.";

        } else if (!email.trim().matches("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$")) {

            feedback = "Please enter a valid email address.";

        } else if (name.length() > 150 || email.length() > 254
                || subject.length() > 200 || message.length() > 2000) {

            feedback = "One or more fields exceed the character limit.";

        } else {

            try {
                ContactMessageDAO dao = new ContactMessageDAO();

                success = dao.saveMessage(
                        name.trim(),
                        email.trim(),
                        subject.trim(),
                        message.trim());

                if (success) {
                    feedback = "Thank you for contacting Moffat Bay Lodge! "
                            + "Your message has been received.";
                } else {
                    feedback = "Unable to submit your message. Please try again.";
                }

            } catch (SQLException e) {
                application.log("Unable to save contact message", e);
                feedback = "Unable to submit your message. Please try again.";
            }
        }
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Moffat Bay Lodge - Contact Us</title>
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
   				 <option value="logout.jsp?pageRedirect=contact">Logout</option>
				</select>
             <%   
            } else if(loggedIn == null  || !loggedIn) { %>
            <a href="login.jsp">Log in</a>
            <%} %>
    </nav>
</header>

<main>

    <section id="contact-section">

        <h2>Contact Us</h2>

        <p>
            Have questions about Moffat Bay Lodge?
            Fill out the form below to contact us.
        </p>

        <% if (!feedback.isEmpty()) { %>
            <p role="status"
               style="color: <%= success ? "green" : "red" %>;">
                <%= feedback %>
            </p>
        <% } %>

        <form id="contact-form" action="contact.jsp" method="post">

            <label for="name">Full Name:</label>
            <input type="text" id="name" name="name"
                   maxlength="150" required>

            <label for="email">Email Address:</label>
            <input type="email" id="email" name="email"
                   maxlength="254" required>

            <label for="subject">Subject:</label>
            <input type="text" id="subject" name="subject"
                   maxlength="200" required>

            <label for="message">Message:</label>
            <textarea id="message" name="message"
                      rows="5" maxlength="2000" required></textarea>

            <button type="submit">Submit Message</button>

        </form>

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
