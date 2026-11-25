<%@ page import="java.util.*, courselane.AdminService, courselane.ProfessorProfile" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%!
  String esc(String s) { return ProfessorProfile.esc(s); }
%>
<%
  request.setCharacterEncoding("UTF-8");
  Object sidObj = session.getAttribute("studentId");
  if (sidObj == null || !"admin".equalsIgnoreCase(String.valueOf(session.getAttribute("role")))) {
      response.sendError(403, "Administrator access required.");
      return;
  }

  String message = request.getParameter("msg");
  String error = request.getParameter("err");
  List<String[]> courses = new ArrayList<>(), professors = new ArrayList<>(), terms = new ArrayList<>();
  List<String[]> sections = new ArrayList<>(), prereqs = new ArrayList<>(), reviews = new ArrayList<>();
  try {
      courses = AdminService.courses();
      professors = AdminService.professors();
      terms = AdminService.terms();
      sections = AdminService.sections();
      prereqs = AdminService.prerequisites();
      reviews = AdminService.moderationReviews();
  } catch (Exception e) { error = e.getMessage(); }
%>
<html>
<head>
  <title>Admin Dashboard - CourseLane</title>
  <link rel="stylesheet" href="styles.css">
</head>
<body>
<%@ include file="nav.jspf" %>
<div class="section">
  <h2>Admin Dashboard</h2>
  <% if (message != null) { %><div class="alert ok"><%= esc(message) %></div><% } %>
  <% if (error != null) { %><div class="error"><%= esc(error) %></div><% } %>

  <p class="form-row" style="align-items:center">
    <a class="tag" href="#courses">Courses</a>
    <a class="tag" href="#professors">Professors</a>
    <a class="tag" href="#terms">Terms</a>
    <a class="tag" href="#sections">Sections</a>
    <a class="tag" href="#prerequisites">Prerequisites</a>
    <a class="tag" href="#reviews">Review moderation</a>
  </p>

  <h3 class="sub" id="courses">Courses</h3>
  <div class="card form-card">
    <form method="post" action="admin" class="form-row">
      <input type="hidden" name="action" value="add_course">
      <label>Subject<input name="subject" required maxlength="10" placeholder="CS"></label>
      <label>Number<input name="number" required maxlength="10" placeholder="180"></label>
      <label>Title<input name="title" required></label>
      <label>Units<input type="number" name="units" min="1" max="6" value="3"></label>
      <label>Category<select name="category"><option>Required</option><option>Elective</option><option>Supporting</option></select></label>
      <label>Description<input name="description"></label>
      <button class="btn btn-primary" type="submit">Add course</button>
    </form>
  </div>
  <table class="data">
    <tr><th>Course</th><th>Editable details</th><th></th></tr>
    <% for (String[] c : courses) { %>
      <tr>
        <td><strong><%= esc(c[0] + " " + c[1]) %></strong></td>
        <td>
          <form method="post" action="admin" class="inline-form">
            <input type="hidden" name="action" value="update_course">
            <input type="hidden" name="subject" value="<%= esc(c[0]) %>"><input type="hidden" name="number" value="<%= esc(c[1]) %>">
            <input name="title" value="<%= esc(c[2]) %>" title="Title">
            <input type="number" name="units" min="1" max="6" value="<%= esc(c[3]) %>" title="Units" style="min-width:70px;width:80px">
            <select name="category" title="Category">
              <option<%= "Required".equals(c[4]) ? " selected" : "" %>>Required</option>
              <option<%= "Elective".equals(c[4]) ? " selected" : "" %>>Elective</option>
              <option<%= "Supporting".equals(c[4]) ? " selected" : "" %>>Supporting</option>
            </select>
            <input name="description" value="<%= esc(c[5]) %>" title="Description">
            <button class="btn btn-secondary btn-sm" type="submit">Save</button>
          </form>
        </td>
        <td><form method="post" action="admin" class="inline-form"><input type="hidden" name="action" value="delete_course"><input type="hidden" name="course" value="<%= esc(c[0] + "|" + c[1]) %>"><button class="btn btn-danger btn-sm">Delete</button></form></td>
      </tr>
    <% } %>
  </table>

  <h3 class="sub" id="professors">Professors</h3>
  <form method="post" action="admin" class="form-row">
    <input type="hidden" name="action" value="add_professor">
    <label>First name<input name="first_name" required></label>
    <label>Last name<input name="last_name" required></label>
    <button class="btn btn-primary">Add professor</button>
  </form>
  <table class="data">
    <tr><th>ID</th><th>Name</th><th>Update</th><th></th></tr>
    <% for (String[] p : professors) { %>
      <tr><td><%= esc(p[0]) %></td><td><%= esc(p[1] + " " + p[2]) %></td>
        <td><form method="post" action="admin" class="inline-form"><input type="hidden" name="action" value="update_professor"><input type="hidden" name="professor_id" value="<%= esc(p[0]) %>"><input name="first_name" value="<%= esc(p[1]) %>"><input name="last_name" value="<%= esc(p[2]) %>"><button class="btn btn-secondary btn-sm">Save</button></form></td>
        <td><form method="post" action="admin" class="inline-form"><input type="hidden" name="action" value="delete_professor"><input type="hidden" name="professor_id" value="<%= esc(p[0]) %>"><button class="btn btn-danger btn-sm">Delete</button></form></td></tr>
    <% } %>
  </table>

  <h3 class="sub" id="terms">Terms</h3>
  <form method="post" action="admin" class="form-row">
    <input type="hidden" name="action" value="add_term">
    <label>Year<input type="number" name="year" required></label>
    <label>Semester<select name="semester"><option>Spring</option><option>Summer</option><option>Fall</option></select></label>
    <label>Start<input type="date" name="start_date" required></label>
    <label>End<input type="date" name="end_date" required></label>
    <button class="btn btn-primary">Add term</button>
  </form>
  <table class="data">
    <tr><th>Term</th><th>Dates</th><th>Update</th><th></th></tr>
    <% for (String[] t : terms) { %>
      <tr><td><%= esc(t[1] + " " + t[0]) %></td><td><%= esc(t[2]) %> – <%= esc(t[3]) %></td>
        <td><form method="post" action="admin" class="inline-form"><input type="hidden" name="action" value="update_term"><input type="hidden" name="year" value="<%= esc(t[0]) %>"><input type="hidden" name="semester" value="<%= esc(t[1]) %>"><input type="date" name="start_date" value="<%= esc(t[2]) %>"><input type="date" name="end_date" value="<%= esc(t[3]) %>"><button class="btn btn-secondary btn-sm">Save</button></form></td>
        <td><form method="post" action="admin" class="inline-form"><input type="hidden" name="action" value="delete_term"><input type="hidden" name="term" value="<%= esc(t[0] + "|" + t[1]) %>"><button class="btn btn-danger btn-sm">Delete</button></form></td></tr>
    <% } %>
  </table>

  <h3 class="sub" id="sections">Sections / offerings</h3>
  <form method="post" action="admin" class="form-row">
    <input type="hidden" name="action" value="add_section">
    <label>Course<select name="course"><% for (String[] c : courses) { %><option value="<%= esc(c[0] + "|" + c[1]) %>"><%= esc(c[0] + " " + c[1]) %></option><% } %></select></label>
    <label>Term<select name="term"><% for (String[] t : terms) { %><option value="<%= esc(t[0] + "|" + t[1]) %>"><%= esc(t[1] + " " + t[0]) %></option><% } %></select></label>
    <label>Section<input name="section_number" value="01" required></label>
    <label>Professor<select name="professor_id"><% for (String[] p : professors) { %><option value="<%= esc(p[0]) %>"><%= esc(p[1] + " " + p[2]) %></option><% } %></select></label>
    <label>Days<input name="days" placeholder="MW"></label>
    <label>Start<input type="time" name="start_time"></label>
    <label>End<input type="time" name="end_time"></label>
    <label>Capacity<input type="number" name="capacity" min="0"></label>
    <label>Seats<input type="number" name="seats" min="0"></label>
    <button class="btn btn-primary">Add section</button>
  </form>
  <table class="data">
    <tr><th>Offering</th><th>Editable details</th><th></th></tr>
    <% for (String[] s : sections) { %>
      <tr><td><strong><%= esc(s[0] + " " + s[1]) %></strong><br><span class="muted"><%= esc(s[3] + " " + s[2] + " · section " + s[4]) %></span></td>
        <td>
          <form method="post" action="admin" class="inline-form">
            <input type="hidden" name="action" value="update_section">
            <input type="hidden" name="course" value="<%= esc(s[0] + "|" + s[1]) %>">
            <input type="hidden" name="term" value="<%= esc(s[2] + "|" + s[3]) %>">
            <input type="hidden" name="section_number" value="<%= esc(s[4]) %>">
            <select name="professor_id" title="Professor">
              <% for (String[] p : professors) { %><option value="<%= esc(p[0]) %>"<%= p[0].equals(s[6]) ? " selected" : "" %>><%= esc(p[1] + " " + p[2]) %></option><% } %>
            </select>
            <input name="days" value="<%= esc(s[7]) %>" title="Days" style="min-width:60px;width:75px">
            <input type="time" name="start_time" value="<%= esc(s[8]) %>" title="Start" style="min-width:100px">
            <input type="time" name="end_time" value="<%= esc(s[9]) %>" title="End" style="min-width:100px">
            <input type="number" name="capacity" value="<%= esc(s[10]) %>" min="0" title="Capacity" style="min-width:70px;width:85px">
            <input type="number" name="seats" value="<%= esc(s[11]) %>" min="0" title="Seats" style="min-width:70px;width:85px">
            <button class="btn btn-secondary btn-sm">Save</button>
          </form>
        </td>
        <td><form method="post" action="admin" class="inline-form"><input type="hidden" name="action" value="delete_section"><input type="hidden" name="section" value="<%= esc(s[0] + "|" + s[1] + "|" + s[2] + "|" + s[3] + "|" + s[4]) %>"><button class="btn btn-danger btn-sm">Delete</button></form></td></tr>
    <% } %>
  </table>

  <h3 class="sub" id="prerequisites">Prerequisites</h3>
  <form method="post" action="admin" class="form-row">
    <input type="hidden" name="action" value="add_prereq">
    <label>Course<select name="course"><% for (String[] c : courses) { %><option value="<%= esc(c[0] + "|" + c[1]) %>"><%= esc(c[0] + " " + c[1]) %></option><% } %></select></label>
    <label>Requires<select name="prereq"><% for (String[] c : courses) { %><option value="<%= esc(c[0] + "|" + c[1]) %>"><%= esc(c[0] + " " + c[1]) %></option><% } %></select></label>
    <label>Min grade<input name="minimum_grade" value="C"></label>
    <label>Alt group<input type="number" name="alternative_group" min="1"></label>
    <button class="btn btn-primary">Add prerequisite</button>
  </form>
  <table class="data">
    <tr><th>Course</th><th>Requires</th><th>Min grade</th><th>Group</th><th></th></tr>
    <% for (String[] r : prereqs) { %>
      <tr><td><%= esc(r[0] + " " + r[1]) %></td><td><%= esc(r[2] + " " + r[3]) %></td><td><%= esc(r[4]) %></td><td><%= esc(r[5]) %></td>
      <td><form method="post" action="admin" class="inline-form"><input type="hidden" name="action" value="delete_prereq"><input type="hidden" name="req" value="<%= esc(r[0] + "|" + r[1] + "|" + r[2] + "|" + r[3]) %>"><button class="btn btn-danger btn-sm">Delete</button></form></td></tr>
    <% } %>
  </table>

  <h3 class="sub" id="reviews">Review moderation</h3>
  <table class="data">
    <tr><th>ID</th><th>Professor</th><th>Course</th><th>Term</th><th>Rating</th><th>Review</th><th>Status</th><th>Actions</th></tr>
    <% for (String[] r : reviews) { %>
      <tr>
        <td><%= esc(r[0]) %></td><td><%= esc(r[1]) %></td><td><%= esc(r[2]) %></td><td><%= esc(r[3]) %></td><td><%= esc(r[4]) %></td>
        <td><%= esc(r[5]) %></td>
        <td><%= "1".equals(r[6]) ? "visible" : "hidden" %><%= "1".equals(r[7]) ? " · flagged" : "" %></td>
        <td>
          <form method="post" action="admin" class="inline-form"><input type="hidden" name="review_id" value="<%= esc(r[0]) %>">
            <% if ("1".equals(r[6])) { %><input type="hidden" name="action" value="hide_review"><button class="btn btn-secondary btn-sm">Hide</button>
            <% } else { %><input type="hidden" name="action" value="show_review"><button class="btn btn-secondary btn-sm">Show</button><% } %>
          </form>
          <form method="post" action="admin" class="inline-form"><input type="hidden" name="action" value="delete_review"><input type="hidden" name="review_id" value="<%= esc(r[0]) %>"><button class="btn btn-danger btn-sm">Delete</button></form>
        </td>
      </tr>
    <% } %>
  </table>
</div>
</body>
</html>
