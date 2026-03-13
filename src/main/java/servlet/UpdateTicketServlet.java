package servlet;

import java.io.IOException;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import dao.TicketDAO;
import model.User;

@WebServlet("/UpdateTicketServlet")
public class UpdateTicketServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();
        User u = (User) session.getAttribute("user");

        if (u == null) {
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
            return;
        }

        String idParam = req.getParameter("id");
        String status = req.getParameter("status");

        if (idParam == null || status == null ||
            idParam.isEmpty() || status.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
            return;
        }

        int id = Integer.parseInt(idParam);
        TicketDAO.updateStatus(id, status);

        String role = u.getRole().trim();
        if ("admin".equals(role)) {
            resp.sendRedirect(req.getContextPath() + "/jsp/adminDashboard.jsp?tab=tickets&success=updated");
        } else if ("agent".equals(role)) {
            resp.sendRedirect(req.getContextPath() + "/jsp/agentDashboard.jsp?success=updated");
        } else {
            resp.sendRedirect(req.getContextPath() + "/jsp/userDashboard.jsp");
        }
    }
}