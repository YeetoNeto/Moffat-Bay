<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.SQLException" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.ArrayList" %>
<%@ page import="com.moffatbay.dao.AccountDAO" %>
<%@ page import="database.databaseInfo" %>
<%@ page import="com.moffatbay.model.Account" %>
<%!
    private String escapeHtml(String value) {
        if (value == null) return "";

        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>
<%
Boolean loggedIn = (Boolean) session.getAttribute("loggedIn");

if (loggedIn == null || !loggedIn) {
    response.sendRedirect("login.jsp");
    return;
}

Integer accountId = (Integer) session.getAttribute("accountId");
if (accountId == null) {
    response.sendRedirect("login.jsp");
    return;
}
AccountDAO accountDAO = new AccountDAO();

String message = "";
String messageType = "";

if ("POST".equalsIgnoreCase(request.getMethod())) {

    String action = request.getParameter("action");

    try {

        // PROFILE UPDATE
        if ("updateProfile".equals(action)) {

            Account updatedAccount = new Account();

            updatedAccount.setAccountId(accountId);
            updatedAccount.setUsername(request.getParameter("username"));
            updatedAccount.setFirstName(request.getParameter("firstName"));
            updatedAccount.setLastName(request.getParameter("lastName"));
            updatedAccount.setDateOfBirth(request.getParameter("dateOfBirth"));
            updatedAccount.setEmail(request.getParameter("email"));
            updatedAccount.setAddressLine1(request.getParameter("addressLine1"));
            updatedAccount.setAddressLine2(request.getParameter("addressLine2"));
            updatedAccount.setCity(request.getParameter("city"));
            updatedAccount.setState(request.getParameter("state"));
            updatedAccount.setZipCode(request.getParameter("zipCode"));
            updatedAccount.setCountry(request.getParameter("country"));

            if (updatedAccount.getUsername() == null ||
                updatedAccount.getUsername().isBlank() ||
                updatedAccount.getFirstName() == null ||
                updatedAccount.getFirstName().isBlank() ||
                updatedAccount.getLastName() == null ||
                updatedAccount.getLastName().isBlank() ||
                updatedAccount.getEmail() == null ||
                updatedAccount.getEmail().isBlank()) {

                throw new IllegalArgumentException(
                    "Please complete all required fields."
                );
            }

            if (accountDAO.updateAccount(updatedAccount)) {
                response.sendRedirect("myAccount.jsp?updated=true");
                return;
            }

            throw new Exception("Unable to update account.");

        }

        // PASSWORD CHANGE
        else if ("changePassword".equals(action)) {

            String currentPassword = request.getParameter("currentPassword");
            String newPassword = request.getParameter("newPassword");
            String confirmPassword = request.getParameter("confirmPassword");

            if (currentPassword == null || currentPassword.isBlank() ||
                newPassword == null || newPassword.isBlank() ||
                confirmPassword == null || confirmPassword.isBlank()) {

                throw new IllegalArgumentException(
                    "Please complete all password fields."
                );
            }

            if (!newPassword.equals(confirmPassword)) {
                throw new IllegalArgumentException(
                    "Your new passwords do not match."
                );
            }

            if (newPassword.length() < 8) {
                throw new IllegalArgumentException(
                    "Your new password must be at least 8 characters."
                );
            }

            databaseInfo db = new databaseInfo();

            if (db.changePassword(accountId, currentPassword, newPassword)) {
                response.sendRedirect("myAccount.jsp?passwordUpdated=true");
                return;
            }

            throw new IllegalArgumentException(
                "Your current password is incorrect or the password could not be updated."
            );
        }

    } catch (IllegalArgumentException e) {
        message = e.getMessage();
        messageType = "error";

    } catch (Exception e) {
        e.printStackTrace();
        message = "Unable to process your request. Please try again.";
        messageType = "error";
    }
}
if ("true".equals(request.getParameter("updated"))) {
    message = "Your account information was successfully updated!";
    messageType = "success";
}

if ("true".equals(request.getParameter("passwordUpdated"))) {
    message = "Your password was successfully changed!";
    messageType = "success";
}
Account account = accountDAO.getAccountById(accountId);

if (account == null) {
    throw new Exception("Account information could not be found.");
}
%>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Moffat Bay Lodge- Account Information</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>
    <header>
        <h1>Moffat Bay Lodge</h1>

        <nav aria-label="Main navigation">
            <a href="index.jsp" >Home</a>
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
    
    <main class="account-container">

    <h1>My Account</h1>

    <p>Manage your personal information and account details.</p>

    <% if (!message.isEmpty()) { %>
        <div class="account-message <%= messageType %>">
            <%= escapeHtml(message) %>
        </div>
    <% } %>
    <div class="account-form-container">
    <form method="post" action="myAccount.jsp">
			 <input type="hidden" name="action" value="updateProfile">
        <section class="account-section">

            <h2>Personal Information</h2>

            <div class="account-grid">

                <div class="account-field">
                    <label for="firstName">First Name *</label>
                    <input type="text" id="firstName"
                           name="firstName" required
                           value="<%= escapeHtml(account.getFirstName()) %>">
                </div>

                <div class="account-field">
                    <label for="lastName">Last Name *</label>
                    <input type="text" id="lastName"
                           name="lastName" required
                           value="<%= escapeHtml(account.getLastName()) %>">
                </div>

                <div class="account-field">
                    <label for="dateOfBirth">Date of Birth</label>
                    <input type="date" id="dateOfBirth"
                           name="dateOfBirth"
                           value="<%= escapeHtml(account.getDateOfBirth()) %>">
                </div>

                <div class="account-field">
                    <label for="email">Email Address *</label>
                    <input type="email" id="email"
                           name="email" required
                           value="<%= escapeHtml(account.getEmail()) %>">
                </div>

            </div>

        </section>

        <section class="account-section">

            <h2>Address Information</h2>

            <div class="account-grid">

                <div class="account-field">
                    <label for="addressLine1">Address Line 1</label>
                    <input type="text" id="addressLine1"
                           name="addressLine1"
                           value="<%= escapeHtml(account.getAddressLine1()) %>">
                </div>

                <div class="account-field">
                    <label for="addressLine2">Address Line 2</label>
                    <input type="text" id="addressLine2"
                           name="addressLine2"
                           value="<%= escapeHtml(account.getAddressLine2()) %>">
                </div>

                <div class="account-field">
                    <label for="city">City</label>
                    <input type="text" id="city"
                           name="city"
                           value="<%= escapeHtml(account.getCity()) %>">
                </div>

                <div class="account-field">
                    <label for="state">State</label>
                    <input type="text" id="state"
                           name="state"
                           value="<%= escapeHtml(account.getState()) %>">
                </div>

                <div class="account-field">
                    <label for="zipCode">ZIP Code</label>
                    <input type="text" id="zipCode"
                           name="zipCode"
                           value="<%= escapeHtml(account.getZipCode()) %>">
                </div>

                <div class="account-field">
                    <label for="country">Country</label>
                    <input type="text" id="country"
                           name="country"
                           value="<%= escapeHtml(account.getCountry()) %>">
                </div>

            </div>

        </section>
        <section class="account-section">
            <h2>Account Credentials</h2>
            <div class="account-grid">
                <div class="account-field">
                    <label for="username">Username *</label>
                    <input type="text" id="username"
                           name="username" required
                           value="<%= escapeHtml(account.getUsername()) %>">
                </div>
            </div>
        </section>
        <div class="account-buttons">
            <button type="reset" class="cancel-button"> Reset Changes</button>
            <button type="submit" class="save-button">   Save Changes</button>
        </div>
    </form>
    <section class="account-section password-section">

    <h2>Change Password</h2>

    <form method="post" action="myAccount.jsp">

        <input type="hidden" name="action" value="changePassword">

        <div class="account-grid">

            <div class="account-field">
                <label for="currentPassword">Current Password</label>
                <input
                    type="password"
                    id="currentPassword"
                    name="currentPassword"
                    autocomplete="current-password"
                    required>
            </div>

            <div class="account-field">
                <label for="newPassword">New Password</label>
                <input
                    type="password"
                    id="newPassword"
                    name="newPassword"
                    minlength="8"
                    autocomplete="new-password"
                    required>
            </div>

            <div class="account-field">
                <label for="confirmPassword">Confirm New Password</label>
                <input
                    type="password"
                    id="confirmPassword"
                    name="confirmPassword"
                    minlength="8"
                    autocomplete="new-password"
                    required>
            </div>

        </div>

        <div class="password-buttons">
        <br>
            <button type="reset" class="cancel-button">
                Reset
            </button>

            <button type="submit" class="save-button">
                Change Password
            </button>
        </div>

    </form>

</section>

</div>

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