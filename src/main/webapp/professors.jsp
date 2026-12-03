<%@ page import="java.util.*, courselane.ProfessorProfile" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
  String q = request.getParameter("q") == null ? "" : request.getParameter("q").trim();
  String courseF = request.getParameter("course");
  String sort = request.getParameter("sort");
  Double minQ = null;
  try { minQ = Double.parseDouble(request.getParameter("min")); } catch (Exception ignored) {}
  List<String[]> courseOpts = new ArrayList<>();
  try { courseOpts = courselane.ProfessorComparison.listCourses(); } catch (Exception ignored) {}
%>
<head>
  <title>Professors - CourseLane</title>
  <link rel="stylesheet" href="styles.css">
</head>
<body>

<%@ include file="nav.jspf" %>

<div class="section">
  <h2>Meet Your Professors</h2>
  <form class="search" method="get" action="professors.jsp">
    <input type="text" name="q" value="<%= ProfessorProfile.esc(q) %>" placeholder="Name...">
    <select name="course">
      <option value="">All courses</option>
      <% for (String[] c : courseOpts) { String v = c[0] + "|" + c[1]; %>
        <option value="<%= ProfessorProfile.esc(v) %>"<%= v.equals(courseF) ? " selected" : "" %>><%= ProfessorProfile.esc(c[0] + " " + c[1]) %></option>
      <% } %>
    </select>
    <input type="number" name="min" step="0.1" min="0" max="5" placeholder="Min quality" style="min-width:110px"
           value="<%= minQ == null ? "" : minQ %>">
    <select name="sort">
      <option value="">Name</option>
      <option value="quality"<%= "quality".equals(sort) ? " selected" : "" %>>Highest quality</option>
      <option value="easiest"<%= "easiest".equals(sort) ? " selected" : "" %>>Easiest</option>
      <option value="reviews"<%= "reviews".equals(sort) ? " selected" : "" %>>Most reviews</option>
    </select>
    <button class="btn btn-primary" type="submit">Search</button>
    <% if (!q.isEmpty() || minQ != null || (courseF != null && !courseF.isEmpty()) || (sort != null && !sort.isEmpty())) { %>
      <a class="clear" href="professors.jsp">Clear</a>
    <% } %>
  </form>
  <div class="card-grid">
  <%
  try {
      List<ProfessorProfile.Summary> list = ProfessorProfile.search(q, courseF, minQ, sort);
      if (list.isEmpty()) {
          out.println("<div class='error'>"
                  + (q.isEmpty() ? "No professors match these filters."
                                 : "No professors match \"" + ProfessorProfile.esc(q) + "\" with these filters.")
                  + "</div>");
      }
      for (ProfessorProfile.Summary s : list) {
          out.println("<a class='card-link' href='professor.jsp?id=" + s.id + "'>");
          out.println("<div class='card'>");
          out.println("<h3>" + ProfessorProfile.esc(s.name) + "</h3>");
          if (s.reviewCount == 0) {
              out.println("<span class='rating'>No reviews</span>");
          } else {
              out.println("<span class='rating'>&#9733; " + ProfessorProfile.fmt(s.avgQuality) + "</span>");
              out.println("<p>" + s.reviewCount + " review" + (s.reviewCount == 1 ? "" : "s") + "</p>");
          }
          out.println("</div></a>");
      }
  } catch (Exception e) {
      out.println("<div class='error'>Error: " + ProfessorProfile.esc(e.getMessage()) + "</div>");
  }
%>
  </div>
</div>

</body>
</html>
