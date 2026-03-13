package servlet;

import java.io.IOException;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import dao.CommentDAO;
import model.User;

@WebServlet("/CommentServlet")
public class CommentServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
            return;
        }

        String ticketIdParam = req.getParameter("ticketId");
        String message = req.getParameter("message");

        if (ticketIdParam == null || message == null ||
            ticketIdParam.isEmpty() || message.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
            return;
        }

        int ticketId = Integer.parseInt(ticketIdParam);
        CommentDAO.addComment(ticketId, user.getId(), message.trim());
        resp.sendRedirect(req.getContextPath() + "/jsp/ticketDetail.jsp?id=" + ticketId);
    }
}