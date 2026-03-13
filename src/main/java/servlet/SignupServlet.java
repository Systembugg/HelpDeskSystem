package servlet;

import java.io.IOException;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import dao.UserDAO;
import model.User;

@WebServlet("/SignupServlet")
public class SignupServlet extends HttpServlet {

    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String name = req.getParameter("name");
        String email = req.getParameter("email");
        String password = req.getParameter("password");

        User u = new User(name, email, password);

        if (UserDAO.signup(u)) {
            resp.sendRedirect(req.getContextPath() + "/jsp/login.jsp?success=registered");
        } else {
            resp.sendRedirect(req.getContextPath() + "/jsp/signup.jsp?error=exists");
        }
    }
}