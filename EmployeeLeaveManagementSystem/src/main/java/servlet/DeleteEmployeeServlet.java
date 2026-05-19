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

@WebServlet("/DeleteEmployeeServlet")
public class DeleteEmployeeServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        try {

            int id =
            Integer.parseInt(
            request.getParameter("id"));

            Connection con =
            DBConnection.getConnection();

            PreparedStatement ps =
            con.prepareStatement(

            "DELETE FROM users WHERE id=?"

            );

            ps.setInt(1, id);

            int rows =
            ps.executeUpdate();

            if(rows > 0){

                response.sendRedirect(

                request.getContextPath() +
                "/admin/employees.jsp?success=deleted"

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