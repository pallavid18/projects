package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

public class AddEmployeeServlet extends HttpServlet {

	protected void doPost(HttpServletRequest request,
			HttpServletResponse response)
			throws ServletException, IOException {

		try {

			String name =
			request.getParameter("name");

			String email =
			request.getParameter("email");

			String password =
			request.getParameter("password");

			String deptId =
			request.getParameter("department_id");

			Class.forName("com.mysql.cj.jdbc.Driver");

			Connection con =
			DriverManager.getConnection(
			"jdbc:mysql://localhost:3306/leave_db",
			"root",
			"pallavi2015");

			PreparedStatement ps =
			con.prepareStatement(

			"INSERT INTO users" +
			"(name,email,password,role,department_id) " +
			"VALUES(?,?,?,?,?)"

			);

			ps.setString(1, name);
			ps.setString(2, email);
			ps.setString(3, password);
			ps.setString(4, "employee");
			ps.setInt(5, Integer.parseInt(deptId));

			int row =
			ps.executeUpdate();

			if(row > 0){

				response.sendRedirect(
				request.getContextPath() +
				"/admin/employees.jsp?success=added"
				);

			}else{

				response.sendRedirect(
				request.getContextPath() +
				"/admin/addEmployee.jsp?error=1"
				);
			}

		}

		catch (Exception e) {

			e.printStackTrace();

			response.sendRedirect(
			request.getContextPath() +
			"/admin/addEmployee.jsp?error=1"
			);
		}
	}
}