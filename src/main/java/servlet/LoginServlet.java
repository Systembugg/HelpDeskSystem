package servlet;

import java.io.IOException;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import dao.UserDAO;
import model.User;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String email = req.getParameter("email").trim();
        String password = req.getParameter("password").trim();

        User user = UserDAO.login(email, password);

        if (user != null) {
            // ← Purani session destroy karo pehle
            HttpSession oldSession = req.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }

            // ← Naya session banao
            HttpSession session = req.getSession(true);
            session.setAttribute("user", user);

            String role = user.getRole().trim();

            if ("admin".equals(role)) {
                resp.sendRedirect(req.getContextPath() + "/jsp/adminDashboard.jsp");
            } else if ("agent".equals(role)) {
                resp.sendRedirect(req.getContextPath() + "/jsp/agentDashboard.jsp");
            } else {
                resp.sendRedirect(req.getContextPath() + "/jsp/userDashboard.jsp");
            }
        } else {
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp?error=invalid");
        }
    }
}