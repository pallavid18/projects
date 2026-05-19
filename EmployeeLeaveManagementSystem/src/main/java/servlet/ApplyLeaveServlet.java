package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import util.DBConnection;

public class ApplyLeaveServlet extends HttpServlet {

	protected void doPost(HttpServletRequest req,
			HttpServletResponse res)
			throws ServletException, IOException {

		HttpSession session = req.getSession();

		Integer userIdObj =
				(Integer) session.getAttribute("user_id");

		if(userIdObj == null){

			res.sendRedirect("login.jsp");
			return;
		}

		int userId = userIdObj;

		String type =
				req.getParameter("type");

		String from =
				req.getParameter("from");

		String to =
				req.getParameter("to");

		String reason =
				req.getParameter("reason");

		try {

			Connection con =
					DBConnection.getConnection();

			/* DAYS CALCULATION */

			LocalDate fromDate =
					LocalDate.parse(from);

			LocalDate toDate =
					LocalDate.parse(to);

			long totalDays =
					ChronoUnit.DAYS.between(
							fromDate,toDate) + 1;

			PreparedStatement ps =
					con.prepareStatement(

			"INSERT INTO leaves " +
			"(user_id,leave_type,from_date,to_date,reason,status,admin_comment) " +
			"VALUES(?,?,?,?,?,?,?)"

			);

			ps.setInt(1,userId);

			ps.setString(2,type);

			ps.setString(3,from);

			ps.setString(4,to);

			ps.setString(5,
					reason + " (" + totalDays + " Days)");

			ps.setString(6,"Pending");

			ps.setString(7,null);

			ps.executeUpdate();

			res.sendRedirect(
			"employee/dashboard.jsp?leave=success");

		}

		catch(Exception e){

			e.printStackTrace();

			res.sendRedirect(
			"employee/dashboard.jsp?leave=error");
		}
	}
}