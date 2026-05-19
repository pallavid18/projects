package servlet;

import java.io.IOException;
import java.sql.*;
import jakarta.servlet.*;
import jakarta.servlet.http.*;
import jakarta.servlet.annotation.WebServlet;

@WebServlet("/AdminDashboardServlet")
public class AdminDashboardServlet extends HttpServlet {

	protected void doGet(HttpServletRequest request, HttpServletResponse response)throws ServletException, IOException {

		int total = 0, pending = 0, approved = 0, rejected = 0;

		try {
			Class.forName("com.mysql.cj.jdbc.Driver");
			Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/leave_db", "root", "pallavi2015");

			Statement st = con.createStatement();

			ResultSet rs1 = st.executeQuery("SELECT COUNT(*) FROM leaves");
			rs1.next();
			request.setAttribute("total", rs1.getInt(1));

			ResultSet rs2 = st.executeQuery("SELECT COUNT(*) FROM leaves WHERE status='Pending'");
			rs2.next();
			request.setAttribute("pending", rs2.getInt(1));

			ResultSet rs3 = st.executeQuery("SELECT COUNT(*) FROM leaves WHERE status='Approved'");
			rs3.next();
			request.setAttribute("approved", rs3.getInt(1));

			ResultSet rs4 = st.executeQuery("SELECT COUNT(*) FROM leaves WHERE status='Rejected'");
			rs4.next();
			request.setAttribute("rejected", rs4.getInt(1));

			RequestDispatcher rd = request.getRequestDispatcher("admin/dashboard.jsp");
			rd.forward(request, response);

		} 
		catch (Exception e) {
			e.printStackTrace();
		}
	}
}
