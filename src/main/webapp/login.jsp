<%@ page import="courselane.ProfessorProfile" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<html>
<head>
  <title>Login - CourseLane</title>
  <link rel="stylesheet" href="styles.css">
</head>
<body>
<%@ include file="nav.jspf" %>
<div class="section" style="max-width:620px">
  <h2>Login</h2>
  <% String error = request.getParameter("error"); if (error != null) { %>
    <div class="error"><%= ProfessorProfile.esc(error) %></div>
  <% } %>
  <div class="card form-card">
    <form method="post" action="login">
      <label>Email <input type="email" name="email" required autofocus></label>
      <label>Password <input type="password" name="password" required></label>
      <button class="btn btn-primary" type="submit">Login</button>
    </form>
  </div>
  <p class="muted">Demo student: maria.lopez@sjsu.edu / password123<br>
  Demo admin: admin@courselane.edu / admin123</p>
  <p>No account yet? <a href="register.jsp">Create one</a>.</p>
</div>
</body>
</html>
