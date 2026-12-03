<%@ page import="java.util.*, java.net.URLEncoder, java.nio.charset.StandardCharsets, courselane.ProfessorProfile, courselane.ReviewService" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%!
  String enc(String s) { return URLEncoder.encode(s == null ? "" : s, StandardCharsets.UTF_8); }
%>
<%
  request.setCharacterEncoding("UTF-8");
  int profId = -1;
  try { profId = Integer.parseInt(request.getParameter("id")); } catch (Exception ignored) {}

  if ("POST".equalsIgnoreCase(request.getMethod()) && "submit_review".equals(request.getParameter("action"))) {
      String err = null;
      try {
          if (session.getAttribute("studentId") == null) throw new IllegalArgumentException("Log in before submitting a review.");
          String[] p = request.getParameter("section").split("\\|", -1);
          if (p.length != 5) throw new IllegalArgumentException("Pick a valid section.");
          Double workload = null;
          String wh = request.getParameter("workload_hours");
          if (wh != null && !wh.isBlank()) workload = Double.parseDouble(wh.trim());
          ReviewService.submit(profId, p[0], p[1], Integer.parseInt(p[2]), p[3], p[4],
              Double.parseDouble(request.getParameter("quality")),
              Double.parseDouble(request.getParameter("difficulty")), workload,
              request.getParameter("review_text"));
          response.sendRedirect("professor.jsp?id=" + profId + "&msg=" + enc("Review submitted."));
      } catch (Exception e) {
          err = e.getMessage();
          response.sendRedirect("professor.jsp?id=" + profId + "&err=" + enc(err));
      }
      return;
  }

  ProfessorProfile.Profile p = null;
  List<ReviewService.SectionOption> taughtSections = new ArrayList<>();
  String error = request.getParameter("err");
  String message = request.getParameter("msg");
  try {
      p = ProfessorProfile.load(profId);
      if (p != null) taughtSections = ReviewService.sectionsTaught(profId);
  } catch (Exception e) {
      error = e.getMessage();
  }
%>
<html>
<head>
  <title><%= p == null ? "Professor" : ProfessorProfile.esc(p.summary.name) %> - CourseLane</title>
  <link rel="stylesheet" href="styles.css">
</head>
<body>
<%@ include file="nav.jspf" %>

<div class="section">
  <a class="back" href="professors.jsp">&larr; All professors</a>

<% if (message != null) { %><div class="alert ok"><%= ProfessorProfile.esc(message) %></div><% } %>
<% if (error != null) { %>
  <div class="error">Error: <%= ProfessorProfile.esc(error) %></div>
<% } else if (p == null) { %>
  <div class="error">Professor not found.</div>
<% } else {
     ProfessorProfile.Summary s = p.summary;
     String trendClass = "Improving".equals(p.trendLabel) ? "up"
                       : "Declining".equals(p.trendLabel) ? "down" : "flat";
     String trendNote = p.trend == null
         ? "needs 2+ semesters"
         : p.latestTermLabel + " vs earlier (" + (p.trend >= 0 ? "+" : "") + String.format("%.2f", p.trend) + ")";
%>

  <h2><%= ProfessorProfile.esc(s.name) %></h2>

  <div class="stats">
    <div class="stat"><div class="stat-num"><%= s.reviewCount == 0 ? "-" : ProfessorProfile.fmt(s.avgQuality) %></div><div class="stat-label">Avg quality</div></div>
    <div class="stat"><div class="stat-num"><%= s.reviewCount == 0 ? "-" : ProfessorProfile.fmt(s.avgDifficulty) %></div><div class="stat-label">Avg difficulty</div></div>
    <div class="stat"><div class="stat-num"><%= s.reviewCount == 0 ? "-" : ProfessorProfile.fmt(s.avgWorkload) %></div><div class="stat-label">Avg workload hrs/week</div></div>
    <div class="stat"><div class="stat-num"><%= s.reviewCount %></div><div class="stat-label">Reviews</div></div>
    <div class="stat">
      <div class="stat-num"><span class="trend <%= trendClass %>"><%= ProfessorProfile.esc(p.trendLabel) %></span></div>
      <div class="stat-label">Recent trend: <%= ProfessorProfile.esc(trendNote) %><% if (p.slope != null) { %> &middot; <%= (p.slope >= 0 ? "+" : "") + String.format("%.2f", p.slope) %> / semester<% } %></div>
    </div>
  </div>

  <% if (s.reviewCount == 0) { %>
    <p class="muted" style="margin-top:24px">No visible reviews yet for this professor.</p>
  <% } else { %>

  <h3 class="sub">Review themes</h3>
  <div class="form-row" style="align-items:center">
    <% for (Map.Entry<String, Integer> theme : p.themes.entrySet()) { %>
      <span class="tag"><%= ProfessorProfile.esc(theme.getKey()) %>: <%= theme.getValue() %></span>
    <% } %>
  </div>
  
    <div class="form-row" style="align-items:center">
	    <span class="tag">Positive: <%= p.sentiment[0] %></span>
	    <span class="tag">Neutral: <%= p.sentiment[1] %></span>
	    <span class="tag">Negative: <%= p.sentiment[2] %></span>
	</div>
	<div class="form-row" style="align-items:center">
	    <% for (Map.Entry<String, Integer> b : p.timing.entrySet()) { %>
	      <span class="tag"><%= ProfessorProfile.esc(b.getKey()) %>: <%= b.getValue() %></span>
	    <% } %>
    </div>

  <h3 class="sub">Courses</h3>
  <div class="card-grid">
    <% for (ProfessorProfile.CourseStat c : p.courses) { %>
      <div class="card">
        <span class="tag"><%= ProfessorProfile.esc(c.course) %></span>
        <h3><%= ProfessorProfile.esc(c.title) %></h3>
        <span class="rating">&#9733; <%= ProfessorProfile.fmt(c.avgQuality) %></span>
        <p><%= c.reviewCount %> review<%= c.reviewCount == 1 ? "" : "s" %> &middot; workload <%= ProfessorProfile.fmt(c.avgWorkload) %> hrs/week</p>
      </div>
    <% } %>
  </div>

  <h3 class="sub">Rating trend by semester</h3>
  <div class="bars">
    <% for (ProfessorProfile.TermStat t : p.byTerm) {
         double w = t.avgQuality == null ? 0 : t.avgQuality / 5.0 * 100; %>
      <div class="bar-row">
        <span class="bar-label"><%= ProfessorProfile.esc(t.label) %></span>
        <div class="bar-track"><div class="bar-fill" style="width:<%= String.format("%.0f", w) %>%"></div></div>
        <span class="bar-val"><%= ProfessorProfile.fmt(t.avgQuality) %> <small>(<%= t.reviewCount %>)</small></span>
      </div>
    <% } %>
  </div>

  <h3 class="sub">Rating trend by year</h3>
  <table class="data">
    <tr><th>Year</th><th>Reviews</th><th>Avg quality</th><th>Avg difficulty</th><th>Avg workload</th></tr>
    <% for (ProfessorProfile.TermStat y : p.byYear) { %>
      <tr><td><%= ProfessorProfile.esc(y.label) %></td><td><%= y.reviewCount %></td>
          <td><%= ProfessorProfile.fmt(y.avgQuality) %></td><td><%= ProfessorProfile.fmt(y.avgDifficulty) %></td>
          <td><%= ProfessorProfile.fmt(y.avgWorkload) %></td></tr>
    <% } %>
  </table>

  <h3 class="sub">Rating history by course and semester</h3>
  <table class="data">
    <tr><th>Course</th><th>Semester</th><th>Reviews</th><th>Avg quality</th><th>Avg difficulty</th><th>Avg workload</th></tr>
    <% for (ProfessorProfile.TermStat h : p.history) { %>
      <tr><td><%= ProfessorProfile.esc(h.course) %></td><td><%= ProfessorProfile.esc(h.label) %></td><td><%= h.reviewCount %></td>
          <td><%= ProfessorProfile.fmt(h.avgQuality) %></td><td><%= ProfessorProfile.fmt(h.avgDifficulty) %></td>
          <td><%= ProfessorProfile.fmt(h.avgWorkload) %></td></tr>
    <% } %>
  </table>

  <h3 class="sub">Reviews</h3>
  <% for (ProfessorProfile.ReviewItem r : p.reviews) { %>
    <div class="review">
      <div class="review-meta">
        <span class="tag"><%= ProfessorProfile.esc(r.course) %></span>
        <strong><%= ProfessorProfile.esc(r.term) %></strong>
        <span class="rating">&#9733; <%= ProfessorProfile.fmt(r.quality) %></span>
        <span class="muted">Difficulty <%= ProfessorProfile.fmt(r.difficulty) %>/5 &middot; Workload <%= ProfessorProfile.fmt(r.workload) %> hrs<%= r.date == null ? "" : " &middot; " + r.date %></span>
      </div>
      <p><%= ProfessorProfile.esc(r.text) %></p>
    </div>
  <% } %>
  <% } %>

  <h3 class="sub">Submit a review</h3>
  <% if (session.getAttribute("studentId") == null) { %>
    <p class="muted"><a href="login.jsp">Log in</a> to submit a review.</p>
  <% } else if (taughtSections.isEmpty()) { %>
    <p class="muted">No taught sections are available to review.</p>
  <% } else { %>
    <form method="post" action="professor.jsp?id=<%= profId %>" class="form-row">
      <input type="hidden" name="action" value="submit_review">
      <label>Course section
        <select name="section" required>
          <% for (ReviewService.SectionOption o : taughtSections) { %>
            <option value="<%= ProfessorProfile.esc(o.value()) %>"><%= ProfessorProfile.esc(o.label()) %></option>
          <% } %>
        </select>
      </label>
      <label>Quality (0-5)<input type="number" step="0.1" min="0" max="5" name="quality" required></label>
      <label>Difficulty (0-5)<input type="number" step="0.1" min="0" max="5" name="difficulty" required></label>
      <label>Workload hrs/week<input type="number" step="0.5" min="0" max="40" name="workload_hours"></label>
      <label>Review text<input name="review_text" maxlength="2000" required></label>
      <button class="btn btn-primary" type="submit">Submit review</button>
    </form>
  <% } %>
<% } %>
</div>

</body>
</html>
