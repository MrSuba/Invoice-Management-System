package servlet;

import dao.UserDAO;
import dao.UserDAOImpl;
import entity.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.Date;

@WebServlet("/AuthServlet")
public class AuthServlet extends HttpServlet {
    private UserDAO userDAO = new UserDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");

        if ("logout".equals(action)) {
            logout(request, response);
        } else {
            response.sendRedirect("signin.jsp");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");

        if ("signin".equals(action)) {
            signIn(request, response);
        } else if ("signup".equals(action)) {
            signUp(request, response);
        } else {
            response.sendRedirect("signin.jsp");
        }
    }

    private void signIn(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String email = request.getParameter("email");
        String password = request.getParameter("password");

        if (email == null || email.trim().isEmpty() || password == null || password.trim().isEmpty()) {
            response.sendRedirect("signin.jsp?error=Email and password are required");
            return;
        }

        User user = userDAO.authenticate(email.trim(), password.trim());

        if (user != null) {
            user.setLastLogin(new Date());
            userDAO.update(user);

            HttpSession session = request.getSession();
            session.setAttribute("user", user);
            session.setAttribute("userId", user.getId());
            session.setAttribute("userName", user.getFullName());
            session.setMaxInactiveInterval(30 * 60); // 30 minutes

            response.sendRedirect("index.jsp");
        } else {
            response.sendRedirect("signin.jsp?error=Invalid email or password");
        }
    }

    private void signUp(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        String phone = request.getParameter("phone");

        // Validate input
        if (fullName == null || fullName.trim().isEmpty()) {
            response.sendRedirect("signup.jsp?error=Full name is required");
            return;
        }

        if (email == null || email.trim().isEmpty()) {
            response.sendRedirect("signup.jsp?error=Email is required");
            return;
        }

        if (password == null || password.trim().isEmpty()) {
            response.sendRedirect("signup.jsp?error=Password is required");
            return;
        }

        if (!password.equals(confirmPassword)) {
            response.sendRedirect("signup.jsp?error=Passwords do not match");
            return;
        }

        if (password.length() < 6) {
            response.sendRedirect("signup.jsp?error=Password must be at least 6 characters");
            return;
        }

        if (userDAO.emailExists(email.trim())) {
            response.sendRedirect("signup.jsp?error=Email already registered");
            return;
        }

        User user = new User();
        user.setFullName(fullName.trim());
        user.setEmail(email.trim());
        user.setPassword(password.trim());
        user.setPhone(phone != null ? phone.trim() : null);
        user.setActive(true);
        user.setCreatedAt(new Date());

        User savedUser = userDAO.save(user);

        if (savedUser != null) {
            response.sendRedirect("signin.jsp?success=Registration successful! Please sign in.");
        } else {
            response.sendRedirect("signup.jsp?error=Registration failed. Please try again.");
        }
    }

    private void logout(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        response.sendRedirect("signin.jsp");
    }
}