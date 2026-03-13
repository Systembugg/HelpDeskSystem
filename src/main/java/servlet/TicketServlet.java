package servlet;

import java.io.IOException;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import dao.TicketDAO;
import model.*;

@WebServlet("/TicketServlet")
public class TicketServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();
        User u = (User) session.getAttribute("user");

        if (u == null) {
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
            return;
        }

        String title = req.getParameter("title");
        String desc = req.getParameter("description");
        String category = req.getParameter("category");
        String priority = req.getParameter("priority");

        if (title == null || desc == null || category == null || priority == null ||
            title.trim().isEmpty() || desc.trim().isEmpty() ||
            category.trim().isEmpty() || priority.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/jsp/raiseTicket.jsp?error=empty");
            return;
        }

        Ticket t = new Ticket();
        t.setUserId(u.getId());
        t.setTitle(title.trim());
        t.setDescription(desc.trim());
        t.setCategory(category.trim());
        t.setPriority(priority.trim());
        t.setStatus("Open");

        TicketDAO.createTicket(t);
        resp.sendRedirect(req.getContextPath() + "/jsp/userDashboard.jsp?success=created");
    }
}