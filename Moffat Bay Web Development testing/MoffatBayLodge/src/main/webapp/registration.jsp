<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="org.mindrot.jbcrypt.BCrypt" %>
<%@ page import="io.github.cdimascio.dotenv.Dotenv" %>

<%!
	private String escapeHtml(String value) {
		if (value == null) {
			return "";
		}
		
		return value.replace("&", "&amp;")
					.replace("<", "&lt;")
					.replace(">", "&gt;")
					.replace("\"", "&quot;")
					.replace("'", "&#39;");
}
%>

<%
    /*
     * Name: Brady Heinz
     * Project: Moffat Bay Lodge
     * Description: Registers new customer accounts.
     */

    String message = "";
    boolean success = false;
    int registeredAccountId = -1;

    if ("POST".equals(request.getMethod())) {

        request.setCharacterEncoding("UTF-8");

        String firstName = request.getParameter("firstName").trim();
        String lastName = request.getParameter("lastName").trim();
        String email = request.getParameter("email").trim();
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");

        if (firstName.isEmpty() || lastName.isEmpty()
                || email.isEmpty() || password.isEmpty()) {

            message = "Please complete all required fields.";

        } else if (firstName.length() > 50 || lastName.length() > 100) {

            message = "First or last name is too long.";

        } else if (!email.matches("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$")
                || email.length() > 32) {

            message = "Enter a valid email address of 32 characters or fewer.";

        } else if (!password.matches("^(?=.*[a-z])(?=.*[A-Z])(?=.*\\d).{8,}$")
                || password.getBytes(java.nio.charset.StandardCharsets.UTF_8).length > 72) {

            message = "Password must contain at least 8 characters, "
                    + "an uppercase letter, a lowercase letter, "
                    + "and a number, and cannot exceed 72 bytes.";

        } else if (!password.equals(confirmPassword)) {

            message = "Passwords do not match.";

        } else {

            try {
                Dotenv dotenv = Dotenv.configure()
                        .directory(System.getProperty("moffat.env.dir"))
                        .load();

                String url = dotenv.get("MOFFAT_DB_URL");
                String dbUser = dotenv.get("MOFFAT_DB_USER");
                String dbPassword = dotenv.get("MOFFAT_DB_PASSWORD");

                Class.forName("com.mysql.cj.jdbc.Driver");

                try (Connection conn = DriverManager.getConnection(
                        url, dbUser, dbPassword)) {

                    conn.setAutoCommit(false);

                    try {
                        String checkSQL =
                                "SELECT account_id FROM Users WHERE username = ?";

                        boolean exists;

                        try (PreparedStatement check = conn.prepareStatement(checkSQL)) {
                            check.setString(1, email);

                            try (ResultSet results = check.executeQuery()) {
                                exists = results.next();
                            }
                        }

                        if (exists) {

                            message = "An account with this email already exists.";
                            conn.rollback();

                        } else {

                            String hash = BCrypt.hashpw(password, BCrypt.gensalt());

                            String userSQL =
                                    "INSERT INTO Users (username, password) VALUES (?, ?)";

                            int accountId;

                            try (PreparedStatement user = conn.prepareStatement(
                                    userSQL, Statement.RETURN_GENERATED_KEYS)) {

                                user.setString(1, email);
                                user.setString(2, hash);
                                user.executeUpdate();

                                try (ResultSet keys = user.getGeneratedKeys()) {
                                    if (!keys.next()) {
                                        throw new SQLException("Account ID not generated.");
                                    }

                                    accountId = keys.getInt(1);
                                }
                            }

                            String infoSQL =
                                    "INSERT INTO Account_Information "
                                    + "(account_id, first_name, last_name, email) "
                                    + "VALUES (?, ?, ?, ?)";

                            try (PreparedStatement info = conn.prepareStatement(infoSQL)) {

                                info.setInt(1, accountId);
                                info.setString(2, firstName);
                                info.setString(3, lastName);
                                info.setString(4, email);
                                info.executeUpdate();
                            }

                            conn.commit();

                            registeredAccountId = accountId;
                            success = true;
                            message = "Your account has been created successfully!";
                        }

                    } catch (Exception ex) {
                        conn.rollback();
                        throw ex;
                    }
                }

            } catch (Exception ex) {
                application.log("Registration error", ex);
                success = false;
                message = "Registration could not be completed.";
            }
        }
    }

    // Automatically log in after the registration transaction succeeds.
    if (success && registeredAccountId > 0) {
        request.changeSessionId();
        session.setAttribute("accountId", registeredAccountId);
        session.setAttribute("loggedIn", true);
        session.setMaxInactiveInterval(30 * 60);
        response.sendRedirect("reservations.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Moffat Bay Lodge - Registration</title>
    <link rel="stylesheet" href="style.css">
</head>

<body>

    <header>
        <h1>Moffat Bay Lodge</h1>

        <nav aria-label="Main navigation">
            <a href="index.jsp">Home</a>
            <a href="about.jsp">About Us</a>
            <a href="#accommodations">Accommodations</a>
            <a href="attractions.jsp">Attractions</a>
            <a href="login.jsp">Log in</a>
        </nav>
    </header>

    <main>

        <section id="registration-section">

            <h2>Create an Account</h2>

            <p>Register for an account with Moffat Bay Lodge.</p>

            <% if (!message.isEmpty()) { %>

                <p role="status" style="color: <%= success ? "green" : "red" %>;">
                    <%= message %>
                </p>

            <% } %>

            <% if (!success) { %>

                <form id="registration-form"
                      action="registration.jsp" method="POST">

                    <label for="firstName">First Name:</label>
					<input type="text" id="firstName"
       					   name="firstName" maxlength="50"
       					   value="<%= escapeHtml(request.getParameter("firstName")) %>"
      				       required>

					<label for="lastName">Last Name:</label>
					<input type="text" id="lastName"
					       name="lastName" maxlength="100"
					       value="<%= escapeHtml(request.getParameter("lastName")) %>"
					       required>
					
					<label for="email">Email Address:</label>
					<input type="email" id="email"
					       name="email" maxlength="32"
					       value="<%= escapeHtml(request.getParameter("email")) %>"
					       required>

                    <label for="password">Password:</label>
                    <input type="password" id="password"
                           name="password" minlength="8"
                           autocomplete="new-password" required>

                    <label for="confirmPassword">Confirm Password:</label>
                    <input type="password" id="confirmPassword"
                           name="confirmPassword"
                           autocomplete="new-password" required>

                    <p>
                        Password must contain at least 8 characters,
                        an uppercase letter, a lowercase letter,
                        and a number.
                    </p>

                    <button type="submit">Create Account</button>

                </form>

            <% } %>

            <p>Already have an account?
                <a href="login.jsp">Log In</a>
            </p>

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

</body>
</html>
