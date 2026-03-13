package servlet;

import java.io.IOException;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import dao.TicketDAO;
import model.User;

@WebServlet("/DeleteTicketServlet")
public class DeleteTicketServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();
        User u = (User) session.getAttribute("user");

        if (u == null) {
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
            return;
        }

        String idParam = req.getParameter("id");
        if (idParam == null || idParam.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
            return;
        }

        int id = Integer.parseInt(idParam);
        TicketDAO.deleteTicket(id);

        String role = u.getRole().trim();
        if ("admin".equals(role)) {
            resp.sendRedirect(req.getContextPath() + "/jsp/adminDashboard.jsp?tab=tickets&success=deleted");
        } else {
            resp.sendRedirect(req.getContextPath() + "/jsp/userDashboard.jsp?success=deleted");
        }
    }
}