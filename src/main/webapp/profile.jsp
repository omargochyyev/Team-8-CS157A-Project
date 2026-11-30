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
          } else if ("add_enrollment".equals(action)) {
              String[] p = request.getParameter("section").split("\\|", -1);
              if (p.length != 5) throw new IllegalArgumentException("Pick a valid section.");
              String grade = request.getParameter("grade");
              StudentProfile.upsertEnrollment(sid, p[0], p[1], Integer.parseInt(p[2]), p[3], p[4],
                  request.getParameter("status"), grade == null || grade.isBlank() ? null : grade.trim());
              msg = "Enrollment record saved.";
          } else if ("delete_enrollment".equals(action)) {
              String[] p = request.getParameter("section").split("\\|", -1);
              if (p.length != 5) throw new IllegalArgumentException("Invalid enrollment row.");
              StudentProfile.deleteEnrollment(sid, p[0], p[1], Integer.parseInt(p[2]), p[3], p[4]);
              msg = "Enrollment record removed.";
          }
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
  List<StudentProfile.SectionOption> sections = new ArrayList<>();
  List<String[]> terms = new ArrayList<>();
  List<DegreeAudit.Program> programs = new ArrayList<>();
  try {
      current = StudentProfile.findById(sid);
      history = StudentProfile.history(sid);
      sections = StudentProfile.availableSections();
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

  <h3 class="sub">Completed, transfer, and in-progress courses</h3>
  <table class="data">
    <tr><th>Course</th><th>Term</th><th>Section</th><th>Status</th><th>Grade</th><th></th></tr>
    <% for (StudentProfile.Enrollment e : history) { %>
      <tr>
        <td><%= esc(e.courseKey() + " - " + e.title) %></td>
        <td><%= esc(e.termLabel()) %></td>
        <td><%= esc(e.section) %></td>
        <td><%= esc(e.status) %></td>
        <td><%= esc(e.grade == null ? "" : e.grade) %></td>
        <td>
          <form method="post" action="profile.jsp" class="inline-form">
            <input type="hidden" name="action" value="delete_enrollment">
            <input type="hidden" name="section" value="<%= esc(e.subject + "|" + e.number + "|" + e.year + "|" + e.semester + "|" + e.section) %>">
            <button class="btn btn-danger btn-sm" type="submit">Remove</button>
          </form>
        </td>
      </tr>
    <% } %>
    <% if (history.isEmpty()) { %><tr><td colspan="6" class="muted">No courses recorded yet.</td></tr><% } %>
  </table>

  <h3 class="sub">Add or update an enrollment</h3>
  <p class="muted">Adding the same section again updates its status/grade. Transfer credit counts as completed in the degree audit.</p>
  <form method="post" action="profile.jsp" class="form-row">
    <input type="hidden" name="action" value="add_enrollment">
    <label>Section
      <select name="section" required>
        <% for (StudentProfile.SectionOption o : sections) { %>
          <option value="<%= esc(o.value()) %>"><%= esc(o.label()) %></option>
        <% } %>
      </select>
    </label>
    <label>Status
      <select name="status">
        <option>Completed</option>
        <option>In Progress</option>
        <option>Transfer</option>
      </select>
    </label>
    <label>Grade <input name="grade" maxlength="3" placeholder="A-, B+, TR"></label>
    <button class="btn btn-primary" type="submit">Save enrollment</button>
  </form>
  <% } %>
</div>

</body>
</html>
