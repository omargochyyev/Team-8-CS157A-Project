<%@ page import="java.util.*, courselane.DegreeAudit, courselane.StudentProfile, courselane.ProfessorProfile" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%!
  String esc(String s) { return ProfessorProfile.esc(s); }
%>
<%
  List<DegreeAudit.Program> programs = new ArrayList<>();
  List<String[]> terms = new ArrayList<>();
  String loadError = null;
  try {
      programs = DegreeAudit.listPrograms();
      terms = StudentProfile.listTerms();
  } catch (Exception e) { loadError = e.getMessage(); }
  String error = request.getParameter("error");
%>
<html>
<head>
  <title>Create Account - CourseLane</title>
  <link rel="stylesheet" href="styles.css">
</head>
<body>
<%@ include file="nav.jspf" %>
<div class="section" style="max-width:720px">
  <h2>Create account</h2>
  <% if (error != null) { %><div class="error"><%= esc(error) %></div><% } %>
  <% if (loadError != null) { %><div class="error"><%= esc(loadError) %></div><% } %>
  <div class="card form-card">
    <form method="post" action="register">
      <label>First name<input name="first_name" required></label>
      <label>Last name<input name="last_name" required></label>
      <label>Email<input type="email" name="email" required></label>
      <label>Password<input type="password" name="password" required minlength="8"></label>
      <label>Major<input name="major" value="Computer Science"></label>
      <label>Degree program
        <select name="degree_program_id">
          <% for (DegreeAudit.Program p : programs) { %>
            <option value="<%= p.id %>"><%= esc(p.name) %></option>
          <% } %>
        </select>
      </label>
      <label>Preferred credits / term<input type="number" name="preferred_credits" min="1" max="25" value="15"></label>
      <label>Anticipated graduation term
        <select name="grad">
          <option value="">-- none --</option>
          <% for (String[] t : terms) { %>
            <option value="<%= t[0] + "|" + t[1] %>"><%= t[1] + " " + t[0] %></option>
          <% } %>
        </select>
      </label>
      <button class="btn btn-primary" type="submit">Create account</button>
    </form>
  </div>
</div>
</body>
</html>
