package servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import util.DBConnection;

public class UpdateLeaveServlet extends HttpServlet {

protected void doGet(HttpServletRequest req, HttpServletResponse res)
throws ServletException, IOException {

int id = Integer.parseInt(req.getParameter("id"));
String status = req.getParameter("status");

try {
Connection con = DBConnection.getConnection();

PreparedStatement ps = con.prepareStatement(
"UPDATE leaves SET status=? WHERE id=?"
);

ps.setString(1,status);
ps.setInt(2,id);

ps.executeUpdate();

res.sendRedirect("admin/manageLeaves.jsp");

}catch(Exception e){
e.printStackTrace();
}
}
}