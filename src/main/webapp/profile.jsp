<%@ page import="java.util.*, java.net.URLEncoder, java.nio.charset.StandardCharsets, courselane.StudentProfile, courselane.DegreeAudit, courselane.ProfessorProfile" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%!
  String esc(String s) { return ProfessorProfile.esc(s); }
  String enc(String s) { return URLEncoder.encode(s == null ? "" : s, StandardCharsets.UTF_8); }
  Integer intOrNull(String raw) {
      if (raw == null || raw.isBlank()) return null;
      return Integer.parseInt(raw.trim());
  }
%>
<%
  request.setCharacterEncoding("UTF-8");
  Object sidObj = session.getAttribute("studentId");
  if (sidObj == null) { response.sendRedirect("login.jsp"); return; }
  int sid = ((Number) sidObj).intValue();

  if ("POST".equalsIgnoreCase(request.getMethod())) {
      String action = request.getParameter("action");
      String msg = null, err = null;
      try {
          if ("save_profile".equals(action)) {
              Integer gradYear = null;
              String gradSemester = null;
              String grad = request.getParameter("grad");
              if (grad != null && grad.contains("|")) {
                  String[] parts = grad.split("\\|");
                  gradYear = Integer.parseInt(parts[0]);
                  gradSemester = parts[1];
              }
              StudentProfile.update(sid,
                  request.getParameter("first_name").trim(), request.getParameter("last_name").trim(),
                  request.getParameter("email").trim(), request.getParameter("password"),
                  request.getParameter("major"), intOrNull(request.getParameter("degree_program_id")),
                  intOrNull(request.getParameter("preferred_credits")), gradYear, gradSemester);
              msg = "Profile saved.";
      } catch (Exception e) {
          err = e.getMessage();
      }
      response.sendRedirect("profile.jsp" + (msg != null ? "?msg=" + enc(msg) : "?err=" + enc(err)));
      return;
  }

  String message = request.getParameter("msg");
  String error = request.getParameter("err");
  StudentProfile.Student current = null;
  List<StudentProfile.Enrollment> history = new ArrayList<>();
  List<String[]> terms = new ArrayList<>();
  List<DegreeAudit.Program> programs = new ArrayList<>();
  try {
      current = StudentProfile.findById(sid);
      history = StudentProfile.history(sid);
      terms = StudentProfile.listTerms();
      programs = DegreeAudit.listPrograms();
      if (current == null) error = "Student record not found.";
  } catch (Exception e) {
      error = "Error: " + e.getMessage();
  }
%>
<html>
<head>
  <title>Profile - CourseLane</title>
  <link rel="stylesheet" href="styles.css">
</head>
<body>
<%@ include file="nav.jspf" %>

<div class="section">
  <h2>Academic Profile</h2>
  <% if (message != null) { %><div class="alert ok"><%= esc(message) %></div><% } %>
  <% if (error != null) { %><div class="error"><%= esc(error) %></div><% } %>

  <% if (current != null) { %>
  <div class="cols">
    <div class="card form-card">
      <h3>Account and preferences</h3>
      <form method="post" action="profile.jsp">
        <input type="hidden" name="action" value="save_profile">
        <label>First name<input name="first_name" required value="<%= esc(current.firstName) %>"></label>
        <label>Last name<input name="last_name" required value="<%= esc(current.lastName) %>"></label>
        <label>Email<input type="email" name="email" required value="<%= esc(current.email) %>"></label>
        <label>New password <span class="muted">(leave blank to keep current)</span>
          <input type="password" name="password"></label>
        <label>Major<input name="major" value="<%= esc(current.major) %>"></label>
        <label>Degree program
          <select name="degree_program_id">
            <option value="">-- none --</option>
            <% for (DegreeAudit.Program p : programs) { %>
              <option value="<%= p.id %>"<%= current.degreeProgramId != null && current.degreeProgramId == p.id ? " selected" : "" %>><%= esc(p.name) %></option>
            <% } %>
          </select>
        </label>
        <label>Preferred credits / term
          <input type="number" name="preferred_credits" min="1" max="25"
            value="<%= current.preferredCredits == null ? "" : current.preferredCredits %>"></label>
        <label>Anticipated graduation term
          <select name="grad">
            <option value="">-- none --</option>
            <% for (String[] t : terms) {
                 String v = t[0] + "|" + t[1];
                 boolean sel = current.gradYear != null && String.valueOf(current.gradYear).equals(t[0]) && t[1].equals(current.gradSemester);
            %>
              <option value="<%= v %>"<%= sel ? " selected" : "" %>><%= t[1] + " " + t[0] %></option>
            <% } %>
          </select>
        </label>
        <button class="btn btn-primary" type="submit">Save profile</button>
      </form>
    </div>

    <div class="card">
      <h3>Current record</h3>
      <p><strong><%= esc(current.displayName()) %></strong><br>
      <%= esc(current.email) %> &middot; <%= esc(current.major) %><br>
      Program: <%= esc(current.degreeProgramName == null ? "not selected" : current.degreeProgramName) %><br>
      Graduation: <%= current.gradYear == null ? "not set" : esc(current.gradSemester + " " + current.gradYear) %><br>
      Preferred credits/term: <%= current.preferredCredits == null ? "not set" : current.preferredCredits %></p>
      <p><a href="degree_audit.jsp">View degree audit</a> &middot; <a href="roadmap.jsp">Open roadmap</a></p>
    </div>
  </div>

  <% } %>
</div>

</body>
</html>
