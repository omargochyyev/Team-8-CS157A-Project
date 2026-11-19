package courselane;

import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        try {
            String first = req.getParameter("first_name");
            String last = req.getParameter("last_name");
            String email = req.getParameter("email");
            String password = req.getParameter("password");
            String major = req.getParameter("major");
            if (first == null || first.isBlank() || last == null || last.isBlank()
                    || email == null || email.isBlank()) {
                throw new IllegalArgumentException("Name and email are required.");
            }
            Integer program = parseInt(req.getParameter("degree_program_id"));
            Integer pref = parseInt(req.getParameter("preferred_credits"));
            Integer gradYear = null;
            String gradSemester = null;
            String grad = req.getParameter("grad");
            if (grad != null && grad.contains("|")) {
                String[] parts = grad.split("\\|");
                gradYear = Integer.parseInt(parts[0]);
                gradSemester = parts[1];
            }
            int id = StudentProfile.create(first.trim(), last.trim(), email.trim(), password,
                major, program, pref, gradYear, gradSemester);
            HttpSession session = req.getSession(true);
            session.setAttribute("studentId", id);
            session.setAttribute("studentName", first.trim() + " " + last.trim());
            session.setAttribute("role", "student");
            resp.sendRedirect(req.getContextPath() + "/profile.jsp");
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/register.jsp?error="
                + URLEncoder.encode(e.getMessage(), StandardCharsets.UTF_8));
        }
    }

    private static Integer parseInt(String raw) {
        if (raw == null || raw.isBlank()) return null;
        return Integer.parseInt(raw.trim());
    }
}
