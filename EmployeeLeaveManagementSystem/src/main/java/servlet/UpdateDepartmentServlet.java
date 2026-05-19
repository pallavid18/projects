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

@WebServlet("/UpdateDepartmentServlet")
public class UpdateDepartmentServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        try {

            int id =
            Integer.parseInt(
            request.getParameter("id"));

            String departmentName =
            request.getParameter("department_name");

            Connection con =
            DBConnection.getConnection();

            PreparedStatement ps =
            con.prepareStatement(
            "UPDATE departments SET name=? WHERE id=?");

            ps.setString(1, departmentName);

            ps.setInt(2, id);

            int row =
            ps.executeUpdate();

            if(row > 0){

                response.sendRedirect(
                "admin/departments.jsp?success=update"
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