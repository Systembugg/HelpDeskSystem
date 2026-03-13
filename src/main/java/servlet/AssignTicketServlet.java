package servlet;

import java.io.IOException;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import dao.TicketDAO;
import model.User;

@WebServlet("/AssignTicketServlet")
public class AssignTicketServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();
        User u = (User) session.getAttribute("user");

        if (u == null || !"admin".equals(u.getRole().trim())) {
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
            return;
        }

        String ticketIdParam = req.getParameter("ticketId");
        String agentIdParam = req.getParameter("agentId");

        if (ticketIdParam == null || agentIdParam == null ||
            ticketIdParam.isEmpty() || agentIdParam.isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/jsp/adminDashboard.jsp?tab=tickets&error=invalid");
            return;
        }

        int ticketId = Integer.parseInt(ticketIdParam);
        int agentId = Integer.parseInt(agentIdParam);

        TicketDAO.assignTicket(ticketId, agentId);
        resp.sendRedirect(req.getContextPath() + "/jsp/adminDashboard.jsp?tab=tickets&success=assigned");
    }
}