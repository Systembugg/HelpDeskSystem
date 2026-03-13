package servlet;

import java.io.IOException;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import dao.CategoryDAO;
import model.User;

@WebServlet("/CategoryServlet")
public class CategoryServlet extends HttpServlet {

    // Add Category
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();
        User u = (User) session.getAttribute("user");

        if (u == null || !"admin".equals(u.getRole().trim())) {
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
            return;
        }

        String name = req.getParameter("name");
        if (name != null && !name.trim().isEmpty()) {
            CategoryDAO.addCategory(name.trim());
        }
        resp.sendRedirect(req.getContextPath() + "/jsp/adminDashboard.jsp?tab=categories&success=added");
    }

    // Delete Category
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession();
        User u = (User) session.getAttribute("user");

        if (u == null || !"admin".equals(u.getRole().trim())) {
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp");
            return;
        }

        String idParam = req.getParameter("id");
        if (idParam != null && !idParam.isEmpty()) {
            CategoryDAO.deleteCategory(Integer.parseInt(idParam));
        }
        resp.sendRedirect(req.getContextPath() + "/jsp/adminDashboard.jsp?tab=categories&success=deleted");
    }
}