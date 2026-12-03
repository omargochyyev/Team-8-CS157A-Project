<%@ page import="java.util.*, courselane.Rankings, courselane.ProfessorProfile" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
  String view = request.getParameter("view");
  if (view == null) { view = "professors"; }
%>
<html>
<head>
  <title>Rankings - CourseLane</title>
  <link rel="stylesheet" href="styles.css">
</head>
<body>
<%@ include file="nav.jspf" %>

<div class="section">
  <h2>Rankings</h2>
  <p>
    <a class="btn btn-sm <%= view.equals("professors") ? "btn-primary" : "btn-secondary" %>" href="rankings.jsp?view=professors">Top Professors</a>
    <a class="btn btn-sm <%= view.equals("hardest") ? "btn-primary" : "btn-secondary" %>" href="rankings.jsp?view=hardest">Hardest Courses</a>
    <a class="btn btn-sm <%= view.equals("lightest") ? "btn-primary" : "btn-secondary" %>" href="rankings.jsp?view=lightest">Lightest Courses</a>
  </p>

  <%
    try {
        if (view.equals("professors")) {
            List<Rankings.ProfessorRow> rows = Rankings.topProfessors(2, 10);
  %>
  <p class="muted">Professors with at least 2 visible reviews, ranked by average quality.</p>
  <table class="data">
    <tr><th>#</th><th>Professor</th><th>Avg quality</th><th>Avg difficulty</th><th>Reviews</th></tr>
    <%
        int rank = 1;
        for (Rankings.ProfessorRow r : rows) {
            out.println("<tr><td>" + rank++ + "</td>"
                + "<td><a href='professor.jsp?id=" + r.id + "'>" + ProfessorProfile.esc(r.name) + "</a></td>"
                + "<td>" + r.avgQuality + "</td><td>" + r.avgDifficulty + "</td><td>" + r.reviewCount + "</td></tr>");
        }
    %>
  </table>
  <%
        } else {
            boolean hardest = view.equals("hardest");
            List<Rankings.CourseRow> rows = Rankings.coursesByDifficulty(hardest, 10);
  %>
  <p class="muted"><%= hardest ? "Hardest" : "Lightest" %> courses by average difficulty rating.</p>
  <table class="data">
    <tr><th>#</th><th>Course</th><th>Avg difficulty</th><th>Avg workload (hrs/week)</th><th>Reviews</th></tr>
    <%
        int rank = 1;
        for (Rankings.CourseRow r : rows) {
            out.println("<tr><td>" + rank++ + "</td>"
                + "<td><a href='course.jsp?subject=" + r.subject + "&number=" + r.number + "'>"
                + ProfessorProfile.esc(r.subject + " " + r.number + " - " + r.title) + "</a></td>"
                + "<td>" + r.avgDifficulty + "</td><td>" + r.avgWorkload + "</td><td>" + r.reviewCount + "</td></tr>");
        }
    %>
  </table>
  <%
        }
    } catch (Exception e) {
        out.println("<div class='error'>Error: " + ProfessorProfile.esc(e.getMessage()) + "</div>");
    }
  %>
</div>

</body>
</html>