<%@ page import="java.util.*, courselane.DegreeAudit, courselane.ProfessorProfile" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
  Object sidObj = session.getAttribute("studentId");
  if (sidObj == null) { response.sendRedirect("login.jsp"); return; }
  int sid = ((Number) sidObj).intValue();
  DegreeAudit.Audit audit = null;
  String error = null;
  try {
      audit = DegreeAudit.audit(sid);
  } catch (Exception e) { error = e.getMessage(); }
%>
<html>
<head>
  <title>Degree Audit - CourseLane</title>
  <link rel="stylesheet" href="styles.css">
</head>
<body>
<%@ include file="nav.jspf" %>
<div class="section">
  <h2>Degree Audit</h2>
  <% if (error != null) { %><div class="error"><%= ProfessorProfile.esc(error) %></div><% } %>
  <% if (audit == null) { %>
    <div class="alert warn">No degree program is selected. Choose one in your <a href="profile.jsp">profile</a>.</div>
  <% } else { %>
    <h3><%= ProfessorProfile.esc(audit.program.name) %> <span class="muted"><%= ProfessorProfile.esc(audit.program.degreeType) %></span></h3>
    <div class="stats">
      <div class="stat"><div class="stat-num"><%= audit.completedUnits %></div><div class="stat-label">Units completed</div></div>
      <div class="stat"><div class="stat-num"><%= audit.remainingUnits %></div><div class="stat-label">Units remaining</div></div>
      <div class="stat"><div class="stat-num"><%= audit.percent() %>%</div><div class="stat-label">Program progress</div></div>
    </div>

    <h3 class="sub">Overall progress</h3>
    <div class="bar-track" style="height:16px"><div class="bar-fill" style="width:<%= audit.percent() %>%"></div></div>

    <h3 class="sub">Requirements</h3>
    <% String lastCategory = null;
       for (DegreeAudit.RequirementProgress r : audit.requirements) {
           if (lastCategory == null || !lastCategory.equals(r.category)) {
               if (lastCategory != null) { %></div><% }
               lastCategory = r.category;
    %>
      <h3 class="sub"><%= ProfessorProfile.esc(r.category) %></h3>
      <div class="card-grid">
    <% } %>
        <div class="card">
          <span class="tag"><%= r.courseKey == null ? "Elective" : ProfessorProfile.esc(r.courseKey) %></span>
          <h3><%= ProfessorProfile.esc(r.title == null ? "" : r.title) %></h3>
          <p><%= r.completedUnits %>/<%= r.requiredUnits %> units
            <% if (r.minGrade != null && !r.minGrade.isBlank()) { %> &middot; min grade <%= ProfessorProfile.esc(r.minGrade) %><% } %>
          </p>
          <div class="bar-track" style="margin:10px 0"><div class="bar-fill" style="width:<%= r.percent() %>%"></div></div>
          <% if (r.complete) { %>
            <span class="rating">Complete</span>
          <% } else { %>
            <span class="pill-warn"><%= ProfessorProfile.esc(r.missingText == null ? "Incomplete" : r.missingText) %></span>
          <% } %>
          <% if (r.inProgress) { %><span class="pill-warn">In progress now</span><% } %>
        </div>
    <% }
       if (lastCategory != null) { %></div><% } %>
  <% } %>
</div>
</body>
</html>
