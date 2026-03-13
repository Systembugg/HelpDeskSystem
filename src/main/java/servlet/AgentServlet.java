package servlet;

import java.io.IOException;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import dao.UserDAO;
import model.User;

@WebServlet("/AgentServlet")
public class AgentServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();
        User u = (User) session.getAttribute("user");

        if (u == null || !"admin".equals(u.getRole().trim())) {
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
            return;
        }

        // Delete Agent
        String deleteId = req.getParameter("deleteId");
        if (deleteId != null && !deleteId.isEmpty()) {
            UserDAO.deleteUser(Integer.parseInt(deleteId));
            resp.sendRedirect(req.getContextPath() + "/jsp/adminDashboard.jsp?tab=agents&success=deleted");
            return;
        }

        // Delete Any User
        String deleteUserId = req.getParameter("deleteUserId");
        if (deleteUserId != null && !deleteUserId.isEmpty()) {
            UserDAO.deleteUser(Integer.parseInt(deleteUserId));
            resp.sendRedirect(req.getContextPath() + "/jsp/adminDashboard.jsp?tab=users&success=deleted");
            return;
        }

        // Add New Agent
        String name = req.getParameter("name");
        String email = req.getParameter("email");
        String password = req.getParameter("password");

        if (name == null || email == null || password == null ||
            name.trim().isEmpty() || email.trim().isEmpty() || password.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/jsp/adminDashboard.jsp?tab=agents&error=empty");
            return;
        }

        User agent = new User(name.trim(), email.trim(), password.trim());
        if (UserDAO.createAgent(agent)) {
            resp.sendRedirect(req.getContextPath() + "/jsp/adminDashboard.jsp?tab=agents&success=added");
        } else {
            resp.sendRedirect(req.getContextPath() + "/jsp/adminDashboard.jsp?tab=agents&error=exists");
        }
    }
}