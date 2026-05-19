package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.LocalDate;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import util.DBConnection;

public class MarkAttendanceServlet extends HttpServlet {

	protected void doPost(HttpServletRequest request,
			HttpServletResponse response)
			throws ServletException, IOException {

		HttpSession session = request.getSession();

		Integer userIdObj =
				(Integer) session.getAttribute("user_id");

		if(userIdObj == null) {

			response.sendRedirect("login.jsp");
			return;
		}

		int userId = userIdObj;

		try {

			Connection con = DBConnection.getConnection();

			LocalDate today = LocalDate.now();

			/* CHECK ALREADY MARKED */

			PreparedStatement checkPs = con.prepareStatement(

				"SELECT * FROM attendance " +
				"WHERE user_id=? AND attendance_date=?"
			);

			checkPs.setInt(1, userId);

			checkPs.setDate(2,
				java.sql.Date.valueOf(today));

			ResultSet rs = checkPs.executeQuery();

			if(!rs.next()) {

				PreparedStatement ps =
						con.prepareStatement(

					"INSERT INTO attendance" +
					"(user_id,attendance_date,status) " +
					"VALUES(?,?,?)"

				);

				ps.setInt(1, userId);

				ps.setDate(2,
					java.sql.Date.valueOf(today));

				ps.setString(3, "Present");

				ps.executeUpdate();
			}

			response.sendRedirect(
				"employee/dashboard.jsp?attendance=1"
			);

		}

		catch(Exception e) {

			e.printStackTrace();

			response.sendRedirect(
				"employee/dashboard.jsp?error=1"
			);
		}
	}
}