package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/LeaveServlet")
public class LeaveServlet extends HttpServlet {

	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {

		try {

			HttpSession session = request.getSession();

			// ===== CHECK LOGIN =====

			if (session.getAttribute("user_id") == null) {
				response.sendRedirect("../login.jsp");
				return;
			}

			int userId = (int) session.getAttribute("user_id");

			// ===== GET FORM DATA =====

			String leaveType = request.getParameter("leave_type");
			String fromDate = request.getParameter("from_date");
			String toDate = request.getParameter("to_date");
			String reason = request.getParameter("reason");

			// ===== DATE VALIDATION =====

			LocalDate from = LocalDate.parse(fromDate);
			LocalDate to = LocalDate.parse(toDate);
			LocalDate today = LocalDate.now();

			// FROM DATE CANNOT BE PAST

			if (from.isBefore(today)) {
				response.sendRedirect("employee/applyLeave.jsp?error=PastDate");
				return;
			}

			// TO DATE CANNOT BE BEFORE FROM DATE

			if (to.isBefore(from)) {
				response.sendRedirect("employee/applyLeave.jsp?error=InvalidDate");
				return;
			}

			// ===== DATABASE =====

			Class.forName("com.mysql.cj.jdbc.Driver");
			Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/leave_db", "root", "pallavi2015");

			// ===== DUPLICATE LEAVE CHECK =====

			PreparedStatement checkPs = con.prepareStatement("SELECT * FROM leaves " + "WHERE user_id=? " + "AND from_date=? " + "AND to_date=?");
			checkPs.setInt(1, userId);
			checkPs.setString(2, fromDate);
			checkPs.setString(3, toDate);

			ResultSet checkRs = checkPs.executeQuery();

			if (checkRs.next()) {
				response.sendRedirect("employee/applyLeave.jsp?error=Duplicate");
				return;
			}

			// ===== INSERT LEAVE =====

			PreparedStatement ps = con.prepareStatement("INSERT INTO leaves " + "(user_id, leave_type, from_date, to_date, reason, status) "+ "VALUES(?,?,?,?,?,?)");
			ps.setInt(1, userId);
			ps.setString(2, leaveType);
			ps.setString(3, fromDate);
			ps.setString(4, toDate);
			ps.setString(5, reason);
			ps.setString(6, "Pending");

			int row = ps.executeUpdate();

			// ===== SUCCESS =====

			if (row > 0) {
				response.sendRedirect("employee/viewLeaves.jsp?success=applied");
			} 
			else {
				response.sendRedirect("employee/applyLeave.jsp?error=failed");
			}
			con.close();

		} 
		catch (Exception e) {
			e.printStackTrace();
			response.sendRedirect("employee/applyLeave.jsp?error=server");

		}
	}
}