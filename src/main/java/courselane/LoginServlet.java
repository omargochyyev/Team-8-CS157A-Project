package courselane;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        HttpSession session = req.getSession(false);
        if (session != null && session.getAttribute("studentId") != null) {
            resp.sendRedirect(req.getContextPath() + "/profile.jsp");
        } else {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String email = req.getParameter("email");
        String password = req.getParameter("password");
        try {
            StudentProfile.Student student = StudentProfile.authenticate(email, password);
            if (student == null) {
                resp.sendRedirect(req.getContextPath() + "/login.jsp?error="
                    + URLEncoder.encode("Invalid email or password.", StandardCharsets.UTF_8));
                return;
            }
            HttpSession old = req.getSession(false);
            if (old != null) old.invalidate();
            HttpSession session = req.getSession(true);
            session.setAttribute("studentId", student.id);
            session.setAttribute("studentName", student.displayName());
            session.setAttribute("role", student.role);
            String target = student.isAdmin() ? "/admin_dashboard.jsp" : "/profile.jsp";
            resp.sendRedirect(req.getContextPath() + target);
        } catch (Exception e) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp?error="
                + URLEncoder.encode("Login failed: " + e.getMessage(), StandardCharsets.UTF_8));
        }
    }
}
