package servlet;

import util.DBConnection;
import java.sql.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.*;

public class LoginServlet extends HttpServlet {
	 protected void doPost(HttpServletRequest request,
	            HttpServletResponse response)
	            throws ServletException, IOException {

	        String email = request.getParameter("email");
	        String password = request.getParameter("password");

	        try {

	            Connection con = DBConnection.getConnection();

	            PreparedStatement ps = con.prepareStatement(

	                "SELECT * FROM users WHERE email=? AND password=?"

	            );

	            ps.setString(1, email);
	            ps.setString(2, password);

	            ResultSet rs = ps.executeQuery();

	            if(rs.next()){

	                HttpSession session = request.getSession();

	                session.setAttribute("user_id",
	                        rs.getInt("id"));

	                session.setAttribute("user_name",
	                        rs.getString("name"));

	                session.setAttribute("role",
	                        rs.getString("role"));

	                String role = rs.getString("role");

	                /* ===== ADMIN LOGIN ===== */

	                if(role.equalsIgnoreCase("admin")){

	                    response.sendRedirect(
	                        "admin/dashboard.jsp?success=1"
	                    );

	                }

	                /* ===== EMPLOYEE LOGIN ===== */

	                else{

	                    response.sendRedirect(
	                        "employee/dashboard.jsp?success=1"
	                    );

	                }

	            }

	            else{

	                response.sendRedirect(
	                    "login.jsp?error=1"
	                );

	            }

	        }

	        catch(Exception e){

	            e.printStackTrace();

	            response.sendRedirect(
	                "login.jsp?error=1"
	            );

	        }

	    }

}