<%@ page import="java.util.*, courselane.ProfessorComparison, courselane.ProfessorProfile" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<html>
<head>
  <title>Compare Professors - CourseLane</title>
  <link rel="stylesheet" href="styles.css">
</head>
<body>
<%@ include file="nav.jspf" %>

<div class="section">
  <h2>Compare Professors</h2>
  <form method="get" action="compare.jsp" class="form-row">
    <label>Course
      <select name="course">
      <%
        String selected = request.getParameter("course");
        try {
            for (String[] c : ProfessorComparison.listCourses()) {
                String value = c[0] + "|" + c[1];
                String isSelected = value.equals(selected) ? " selected" : "";
                out.println("<option value='" + value + "'" + isSelected + ">"
                    + ProfessorProfile.esc(c[0] + " " + c[1] + " - " + c[2]) + "</option>");
            }
        } catch (Exception e) {
            out.println("<option>Error loading courses</option>");
        }
      %>
      </select>
    </label>
    <button class="btn btn-primary" type="submit">Compare</button>
  </form>

  <div class="card-grid" style="margin-top:24px">
  <%
    if (selected != null && selected.contains("|")) {
        String[] parts = selected.split("\\|");
        try {
            List<ProfessorComparison.Row> rows = ProfessorComparison.compare(parts[0], parts[1]);
            if (rows.isEmpty()) {
                out.println("<div class='error'>No visible reviews for professors who taught this course.</div>");
            }
            for (ProfessorComparison.Row r : rows) {
                out.println("<div class='card'>");
                out.println("<h3>" + ProfessorProfile.esc(r.name) + "</h3>");
                out.println("<p>Avg quality: " + (r.avgQuality == null ? "n/a" : r.avgQuality) + "/5</p>");
                out.println("<p>Avg difficulty: " + (r.avgDifficulty == null ? "n/a" : r.avgDifficulty) + "/5</p>");
                out.println("<p>Avg workload: " + (r.avgWorkload == null ? "n/a" : r.avgWorkload) + " hrs/week</p>");
                out.println("<p>Reviews: " + r.reviewCount + "</p>");
                out.println("<span class='rating'>" + ProfessorProfile.esc(r.trendLabel)
                    + (r.trend == null ? "" : " (" + r.trend + ")") + "</span>");
                out.println("</div>");
            }
        } catch (Exception e) {
            out.println("<div class='error'>Error: " + ProfessorProfile.esc(e.getMessage()) + "</div>");
        }
    }
  %>
  </div>
</div>

</body>
</html>
