package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

public class UpdateEmployeeServlet extends HttpServlet {

    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        try {

            int id =
            Integer.parseInt(
            request.getParameter("id"));

            String name =
            request.getParameter("name");

            String email =
            request.getParameter("email");

            int deptId =
            Integer.parseInt(
            request.getParameter("department_id"));

            Class.forName(
            "com.mysql.cj.jdbc.Driver");

            Connection con =
            DriverManager.getConnection(
            "jdbc:mysql://localhost:3306/leave_db",
            "root",
            "pallavi2015");

            PreparedStatement ps =
            con.prepareStatement(

            "UPDATE users SET " +
            "name=?, " +
            "email=?, " +
            "department_id=? " +
            "WHERE id=?"

            );

            ps.setString(1, name);
            ps.setString(2, email);
            ps.setInt(3, deptId);
            ps.setInt(4, id);

            int rows =
            ps.executeUpdate();

            if(rows > 0){

                response.sendRedirect(

                request.getContextPath() +
                "/admin/employees.jsp?success=updated"

                );

            }else{

                response.sendRedirect(

                request.getContextPath() +
                "/admin/employees.jsp?error=1"

                );

            }

        }

        catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(

            request.getContextPath() +
            "/admin/employees.jsp?error=1"

            );
        }
    }
}