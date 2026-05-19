package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import util.DBConnection;

@WebServlet("/AddDepartmentServlet")
public class AddDepartmentServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        String departmentName =
                request.getParameter("department_name");

        try {

            Connection con =
                    DBConnection.getConnection();

            PreparedStatement ps =
                    con.prepareStatement(
                    "INSERT INTO departments(name) VALUES(?)");

            ps.setString(1, departmentName);

            int row =
                    ps.executeUpdate();

            if(row > 0){

                response.sendRedirect(
                "admin/departments.jsp?success=add"
                );

            }else{

                response.sendRedirect(
                "admin/departments.jsp?error=1"
                );

            }

        }

        catch (Exception e) {

            e.printStackTrace();

            response.sendRedirect(
            "admin/departments.jsp?error=1"
            );

        }

    }

}