<%
    session.invalidate();
    String pageRedirect = request.getParameter("pageRedirect");

    if ("index".equals(pageRedirect) || "about".equals(pageRedirect) || "contact".equals(pageRedirect) || "attractions".equals(pageRedirect)) {
    	response.sendRedirect(pageRedirect + ".jsp");
    }
    else{
    	response.sendRedirect( "login.jsp");
    }
%>