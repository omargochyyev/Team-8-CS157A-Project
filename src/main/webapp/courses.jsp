<%@ page import="java.util.*, courselane.CourseSearch" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%! String esc(String s) { return s == null ? "" : s.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;").replace("\"","&quot;"); } %>
<html>
<head>
  <title>Course Search - CourseLane</title>
  <link rel="stylesheet" href="styles.css">
</head>
<body>
<%@ include file="nav.jspf" %>

<div class="section">
  <h2>Course Search</h2>
  <p class="muted">Search by course number, name, department, or subject. Logged-in students see prerequisite completion automatically.</p>

<%
  String q = request.getParameter("q");
  Integer sid = null;
  Object sessionStudent = session.getAttribute("studentId");
  if (sessionStudent instanceof Number) sid = ((Number) sessionStudent).intValue();

  List<CourseSearch.Course> results = new ArrayList<>();
  Map<String, int[]> summary = new HashMap<>();
  String error = null;
  try {
      results = CourseSearch.search(q);
      if (sid != null && !results.isEmpty()) summary = CourseSearch.completionSummary(sid, results);
  } catch (Exception e) { error = "Error: " + e.getMessage(); }
%>

  <form method="get" action="courses.jsp" class="form-row">
    <label>Search <input name="q" placeholder="e.g. 157A, Database, CS" value="<%= esc(q) %>"></label>
    <button class="btn btn-primary" type="submit">Search</button>
  </form>

  <% if (error != null) { %><div class="error"><%= esc(error) %></div><% } %>

  <p class="muted"><%= results.size() %> course(s)<%= (q != null && !q.isBlank()) ? " for \"" + esc(q.trim()) + "\"" : "" %>.</p>

  <div class="card-grid">
  <% for (CourseSearch.Course c : results) {
       int[] sm = summary.get(c.subject + "|" + c.number);
       String link = "course.jsp?subject=" + c.subject + "&number=" + c.number;
  %>
    <div class="card">
      <span class="tag"><%= esc(c.subject + " " + c.number) %></span>
      <h3><a href="<%= link %>"><%= esc(c.title) %></a></h3>
      <p><%= c.units %> units &middot; <%= esc(c.category == null ? "" : c.category) %></p>
      <p><%= esc(c.description) %></p>
      <% if (sm != null) { %>
        <% if (sm[1] == 0) { %><span class="rating">No prerequisites</span>
        <% } else if (sm[0] == sm[1]) { %><span class="rating">Prereqs <%= sm[0] %>/<%= sm[1] %> met</span>
        <% } else { %><span class="pill-warn">Prereqs <%= sm[0] %>/<%= sm[1] %> met</span><% } %>
      <% } %>
    </div>
  <% } %>
  </div>
</div>

</body>
</html>
