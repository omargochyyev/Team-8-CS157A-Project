<%@ page import="java.util.*, courselane.CourseSearch" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%! String esc(String s) { return s == null ? "" : s.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;").replace("\"","&quot;"); } %>
<html>
<head>
  <title>Course Detail - CourseLane</title>
  <link rel="stylesheet" href="styles.css">
</head>
<body>
<%@ include file="nav.jspf" %>

<div class="section">
  <p><a href="courses.jsp">&larr; Back to search</a></p>

<%
  String subject = request.getParameter("subject");
  String number = request.getParameter("number");
  Integer sid = null;
  Object sessionStudent = session.getAttribute("studentId");
  if (sessionStudent instanceof Number) sid = ((Number) sessionStudent).intValue();

  CourseSearch.Course course = null;
  List<CourseSearch.Prereq> prereqs = new ArrayList<>();
  List<CourseSearch.Offering> offerings = new ArrayList<>();
  String error = null;
  if (subject == null || number == null) {
      error = "Missing course. Pick one from Course Search.";
  } else {
      try {
          course = CourseSearch.get(subject.trim(), number.trim());
          if (course == null) error = "Course " + subject + " " + number + " not found.";
          else {
              prereqs = CourseSearch.prereqs(course.subject, course.number, sid);
              offerings = CourseSearch.offerings(course.subject, course.number);
          }
      } catch (Exception e) { error = "Error: " + e.getMessage(); }
  }
  int met = 0;
  for (CourseSearch.Prereq p : prereqs) if (Boolean.TRUE.equals(p.met)) met++;
%>

  <% if (error != null) { %><div class="error"><%= esc(error) %></div><% } %>

  <% if (course != null) { %>
    <span class="tag"><%= esc(course.subject + " " + course.number) %></span>
    <h2 style="margin-top:8px"><%= esc(course.title) %></h2>
    <p class="muted"><%= course.units %> units &middot; Degree requirement: <%= esc(course.category == null ? "n/a" : course.category) %></p>
    <div class="card"><p><%= esc(course.description) %></p></div>

    <h3 class="sub">Available sections and professors</h3>
    <% if (offerings.isEmpty()) { %>
      <p class="muted">No published sections for this course yet.</p>
    <% } else { %>
      <table class="data">
        <tr><th>Term</th><th>Section</th><th>Professor</th><th>Meeting</th><th>Seats</th></tr>
        <% for (CourseSearch.Offering o : offerings) { %>
          <tr>
            <td><%= esc(o.termLabel()) %></td>
            <td><%= esc(o.section) %></td>
            <td><%= esc(o.professor) %></td>
            <td><%= esc(o.timeLabel()) %></td>
            <td><%= o.seatsAvailable == null ? "n/a" : o.seatsAvailable + "/" + (o.capacity == null ? "?" : o.capacity) %></td>
          </tr>
        <% } %>
      </table>
    <% } %>
    
    <h3 class="sub">Suggested professors</h3>
	<div class="card-grid">
    <%
      List<String[]> suggested = new ArrayList<>();
      try { suggested = CourseSearch.suggestedProfessors(course.subject, course.number, 3); } catch (Exception ignored) {}
    %>
    <% if (!suggested.isEmpty()) { %>
    <h3 class="sub">Suggested professors</h3>
    <div class="card-grid">
	    <% for (String[] sp : suggested) { %>
	      <a class="card-link" href="professor.jsp?id=<%= sp[0] %>"><div class="card">
	        <h3><%= esc(sp[1]) %></h3><span class="rating">&#9733; <%= sp[3] %></span>
	        <p><%= sp[2] %> review(s)</p></div></a>
	    <% } %>
	    </div>
	    <% } %>
	</div>

    <h3 class="sub">Prerequisites</h3>
    <% if (prereqs.isEmpty()) { %>
      <p class="muted">No prerequisites recorded for this course.</p>
    <% } else { %>
      <% if (sid == null) { %>
        <p class="muted"><a href="login.jsp">Log in</a> to check completion against your academic record.</p>
      <% } else if (met == prereqs.size()) { %>
        <div class="alert ok">Eligible: all <%= prereqs.size() %> prerequisite(s) completed.</div>
      <% } else { %>
        <div class="alert warn">Not yet eligible: <%= met %>/<%= prereqs.size() %> prerequisites completed.</div>
      <% } %>
      <div class="card-grid">
      <% for (CourseSearch.Prereq p : prereqs) { %>
        <div class="card">
          <span class="tag"><%= esc(p.subject + " " + p.number) %></span>
          <h3><%= esc(p.title) %></h3>
          <p>Minimum grade: <%= esc(p.minimumGrade == null ? "n/a" : p.minimumGrade) %></p>
          <% if (p.met == null) { %><span class="muted">login required</span>
          <% } else if (p.met) { %><span class="rating">Completed</span>
          <% } else { %><span class="pill-warn">Not completed</span><% } %>
        </div>
      <% } %>
      </div>
    <% } %>
  <% } %>
</div>

</body>
</html>
