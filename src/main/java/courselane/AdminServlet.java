package courselane;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@WebServlet("/admin")
public class AdminServlet extends HttpServlet {
    private static Integer nullableInt(String raw) {
        return raw == null || raw.isBlank() ? null : Integer.parseInt(raw.trim());
    }

    private static String[] splitN(String raw, int n) {
        String[] p = raw == null ? new String[0] : raw.split("\\|", -1);
        if (p.length != n) throw new IllegalArgumentException("Invalid selection.");
        return p;
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        request.setCharacterEncoding("UTF-8");
        Object sid = request.getSession().getAttribute("studentId");
        if (sid == null || !"admin".equalsIgnoreCase(String.valueOf(request.getSession().getAttribute("role")))) {
            response.sendError(403, "Administrator access required.");
            return;
        }

        String action = request.getParameter("action");
        String msg = null, err = null;
        try {
            if ("add_course".equals(action) || "update_course".equals(action)) {
                String subject = request.getParameter("subject").trim();
                String number = request.getParameter("number").trim();
                String title = request.getParameter("title").trim();
                int units = Integer.parseInt(request.getParameter("units"));
                if ("add_course".equals(action)) {
                    AdminService.addCourse(subject, number, title, units, request.getParameter("description"), request.getParameter("category"));
                    msg = "Course added.";
                } else {
                    AdminService.updateCourse(subject, number, title, units, request.getParameter("description"), request.getParameter("category"));
                    msg = "Course updated.";
                }
            } else if ("delete_course".equals(action)) {
                String[] c = splitN(request.getParameter("course"), 2);
                AdminService.deleteCourse(c[0], c[1]);
                msg = "Course deleted.";
            } else if ("add_professor".equals(action)) {
                AdminService.addProfessor(request.getParameter("first_name"), request.getParameter("last_name"));
                msg = "Professor added.";
            } else if ("update_professor".equals(action)) {
                AdminService.updateProfessor(Integer.parseInt(request.getParameter("professor_id")), request.getParameter("first_name"), request.getParameter("last_name"));
                msg = "Professor updated.";
            } else if ("delete_professor".equals(action)) {
                AdminService.deleteProfessor(Integer.parseInt(request.getParameter("professor_id")));
                msg = "Professor deleted.";
            } else if ("add_term".equals(action) || "update_term".equals(action)) {
                int year = Integer.parseInt(request.getParameter("year"));
                String semester = request.getParameter("semester");
                if ("add_term".equals(action)) {
                    AdminService.addTerm(year, semester, request.getParameter("start_date"), request.getParameter("end_date"));
                    msg = "Term added.";
                } else {
                    AdminService.updateTerm(year, semester, request.getParameter("start_date"), request.getParameter("end_date"));
                    msg = "Term updated.";
                }
            } else if ("delete_term".equals(action)) {
                String[] t = splitN(request.getParameter("term"), 2);
                AdminService.deleteTerm(Integer.parseInt(t[0]), t[1]);
                msg = "Term deleted.";
            } else if ("add_section".equals(action) || "update_section".equals(action)) {
                String[] c = splitN(request.getParameter("course"), 2);
                String[] t = splitN(request.getParameter("term"), 2);
                Integer capacity = nullableInt(request.getParameter("capacity"));
                Integer seats = nullableInt(request.getParameter("seats"));
                if ("add_section".equals(action)) {
                    AdminService.addSection(c[0], c[1], Integer.parseInt(t[0]), t[1], request.getParameter("section_number"), Integer.parseInt(request.getParameter("professor_id")), request.getParameter("days"), request.getParameter("start_time"), request.getParameter("end_time"), capacity, seats);
                    msg = "Section added.";
                } else {
                    AdminService.updateSection(c[0], c[1], Integer.parseInt(t[0]), t[1], request.getParameter("section_number"), Integer.parseInt(request.getParameter("professor_id")), request.getParameter("days"), request.getParameter("start_time"), request.getParameter("end_time"), capacity, seats);
                    msg = "Section updated.";
                }
            } else if ("delete_section".equals(action)) {
                String[] s = splitN(request.getParameter("section"), 5);
                AdminService.deleteSection(s[0], s[1], Integer.parseInt(s[2]), s[3], s[4]);
                msg = "Section deleted.";
            } else if ("add_prereq".equals(action)) {
                String[] c = splitN(request.getParameter("course"), 2);
                String[] pre = splitN(request.getParameter("prereq"), 2);
                AdminService.addPrerequisite(c[0], c[1], pre[0], pre[1], request.getParameter("minimum_grade"), nullableInt(request.getParameter("alternative_group")));
                msg = "Prerequisite added.";
            } else if ("delete_prereq".equals(action)) {
                String[] r = splitN(request.getParameter("req"), 4);
                AdminService.deletePrerequisite(r[0], r[1], r[2], r[3]);
                msg = "Prerequisite deleted.";
            } else if ("hide_review".equals(action) || "show_review".equals(action)) {
                boolean visible = "show_review".equals(action);
                AdminService.setReviewVisibility(Integer.parseInt(request.getParameter("review_id")), visible);
                msg = visible ? "Review visible." : "Review hidden.";
            } else if ("delete_review".equals(action)) {
                AdminService.deleteReview(Integer.parseInt(request.getParameter("review_id")));
                msg = "Review deleted.";
            } else {
                throw new IllegalArgumentException("Unknown admin action.");
            }
        } catch (Exception e) {
            err = e.getMessage();
        }
        String result = msg != null ? "?msg=" + enc(msg) : "?err=" + enc(err == null ? "Admin action failed." : err);
        response.sendRedirect(request.getContextPath() + "/admin_dashboard.jsp" + result);
    }

    private static String enc(String s) {
        return URLEncoder.encode(s == null ? "" : s, StandardCharsets.UTF_8);
    }
}
