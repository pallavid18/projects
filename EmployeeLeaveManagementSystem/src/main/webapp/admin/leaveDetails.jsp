<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8" import="java.sql.*,util.DBConnection"%>

<%

String leaveId = request.getParameter("id");

if(leaveId == null){

	out.println("<h2 style='color:red;text-align:center;margin-top:40px;'>Invalid Leave ID</h2>");
	return;
}

int id = Integer.parseInt(leaveId);

Connection con = DBConnection.getConnection();

PreparedStatement ps =
con.prepareStatement(
"SELECT l.*, u.name AS emp_name, u.email, d.name AS dept_name " +
"FROM leaves l " +
"LEFT JOIN users u ON l.user_id = u.id " +
"LEFT JOIN departments d ON u.department_id = d.id " +
"WHERE l.id=?"
);

ps.setInt(1, id);

ResultSet rs = ps.executeQuery();

if(!rs.next()){

	out.println("<h2 style='color:red;text-align:center;margin-top:40px;'>Leave record not found</h2>");
	return;
}

java.sql.Date fromDate = rs.getDate("from_date");
java.sql.Date toDate = rs.getDate("to_date");

long diff = toDate.getTime() - fromDate.getTime();

long days = (diff / (1000 * 60 * 60 * 24)) + 1;

String status = rs.getString("status");

%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Leave Details</title>

<link
href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css"
rel="stylesheet">

<link
href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css"
rel="stylesheet">

<style>

body{
	margin:0;
	background:#f4f7fc;
	font-family:'Segoe UI',sans-serif;
}

/* MAIN */

.main-content{
	margin-left:250px;
	padding:25px;
	width:calc(100% - 250px);
	min-height:100vh;
}

/* TOPBAR */

.topbar{
	background:white;
	padding:22px 28px;
	border-radius:18px;
	display:flex;
	justify-content:space-between;
	align-items:center;
	box-shadow:0 4px 18px rgba(0,0,0,0.06);
	margin-bottom:28px;
}

.topbar h2{
	margin:0;
	font-size:32px;
	font-weight:700;
	color:#111827;
}

.topbar p{
	margin:0;
	color:#6b7280;
}

.admin-box{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
	color:white;
	padding:12px 22px;
	border-radius:14px;
	font-weight:600;
}

.back-top-btn{
	background:#eef2ff;
	color:#5b3df5;
	padding:12px 18px;
	border-radius:14px;
	text-decoration:none;
	font-weight:600;
	transition:0.3s;
}

.back-top-btn:hover{
	background:#ddd6fe;
	color:#5b3df5;
	transform:translateY(-3px);
}

/* DETAILS */

.details-card{
	background:white;
	border-radius:22px;
	padding:30px;
	box-shadow:0 4px 18px rgba(0,0,0,0.06);
	transition:0.3s;
}

.details-card:hover{
	box-shadow:0 14px 30px rgba(91,61,245,0.14);
}

.header-box{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
	color:white;
	border-radius:20px;
	padding:28px;
	margin-bottom:28px;
}

.header-box h3{
	font-size:30px;
	font-weight:700;
	margin:0;
}

.info-grid{
	display:grid;
	grid-template-columns:repeat(auto-fit,minmax(250px,1fr));
	gap:18px;
	margin-bottom:25px;
}

.info-box{
	background:#f8fafc;
	border-radius:18px;
	padding:20px;
	border-left:5px solid #7c3aed;
	transition:0.3s;
}

.info-box:hover{
	background:white;
	box-shadow:0 10px 22px rgba(91,61,245,0.10);
	transform:translateY(-4px);
}

.info-box label{
	color:#6b7280;
	font-size:14px;
	font-weight:600;
	margin-bottom:8px;
	display:block;
}

.info-box div{
	color:#111827;
	font-size:17px;
	font-weight:700;
	word-break:break-word;
}

.reason-box{
	background:#f8fafc;
	border-radius:18px;
	padding:22px;
	margin-bottom:25px;
	border-left:5px solid #5b3df5;
}

.reason-box label{
	color:#6b7280;
	font-size:14px;
	font-weight:600;
	margin-bottom:8px;
	display:block;
}

.reason-box p{
	margin:0;
	color:#374151;
	font-size:16px;
	line-height:1.6;
}

/* STATUS */

.status-pending,
.status-approved,
.status-rejected{
	padding:9px 18px;
	border-radius:30px;
	font-size:14px;
	font-weight:700;
	display:inline-block;
}

.status-pending{
	background:#fef3c7;
	color:#92400e;
}

.status-approved{
	background:#dcfce7;
	color:#166534;
}

.status-rejected{
	background:#fee2e2;
	color:#991b1b;
}

/* BUTTONS */

.action-row{
	display:flex;
	gap:12px;
	flex-wrap:wrap;
}

.btn-back,
.btn-approve,
.btn-reject{
	padding:12px 20px;
	border-radius:14px;
	text-decoration:none;
	font-weight:600;
	transition:0.3s;
	border:none;
	display:inline-flex;
	align-items:center;
	gap:8px;
}

.btn-back{
	background:#e5e7eb;
	color:#374151;
}

.btn-approve{
	background:#22c55e;
	color:white;
}

.btn-reject{
	background:#ef4444;
	color:white;
}

.btn-back:hover,
.btn-approve:hover,
.btn-reject:hover{
	transform:translateY(-3px);
	box-shadow:0 10px 20px rgba(0,0,0,0.12);
	color:white;
}

.btn-back:hover{
	color:#374151;
}

/* RESPONSIVE */

@media(max-width:768px){

	.main-content{
		margin-left:0;
		width:100%;
		padding:15px;
	}

	.topbar{
		flex-direction:column;
		text-align:center;
		gap:15px;
	}
}

</style>

</head>

<body>

<%@ include file="sidebar.jsp" %>

<div class="main-content">

	<div class="topbar">

		<div>
			<h2>Leave Details</h2>
			<p>Home / Manage Leaves / Leave Details</p>
		</div>

		<div class="d-flex align-items-center gap-2 flex-wrap">

			<a href="manageLeaves.jsp"
			class="back-top-btn">

				<i class="bi bi-arrow-left"></i>
				Back

			</a>

			<div class="admin-box">
				<i class="bi bi-person-circle"></i>
				ADMIN PANEL
			</div>

		</div>

	</div>

	<div class="details-card">

		<div class="header-box">

			<h3>
				<i class="bi bi-file-earmark-text"></i>
				Leave Application Details
			</h3>

			<p class="mb-0 mt-2">
				Review employee leave request information
			</p>

		</div>

		<div class="info-grid">

			<div class="info-box">
				<label>Employee Name</label>
				<div><%=rs.getString("emp_name")%></div>
			</div>

			<div class="info-box">
				<label>Email</label>
				<div><%=rs.getString("email")%></div>
			</div>

			<div class="info-box">
				<label>Department</label>
				<div>
					<%=rs.getString("dept_name") == null ? "Not Assigned" : rs.getString("dept_name")%>
				</div>
			</div>

			<div class="info-box">
				<label>Leave Type</label>
				<div><%=rs.getString("leave_type")%></div>
			</div>

			<div class="info-box">
				<label>From Date</label>
				<div><%=fromDate%></div>
			</div>

			<div class="info-box">
				<label>To Date</label>
				<div><%=toDate%></div>
			</div>

			<div class="info-box">
				<label>Duration</label>
				<div><%=days%> Day(s)</div>
			</div>

			<div class="info-box">
				<label>Status</label>
				<div>

					<%
					if(status.equalsIgnoreCase("Pending")){
					%>

					<span class="status-pending">
						Pending
					</span>

					<%
					}else if(status.equalsIgnoreCase("Approved")){
					%>

					<span class="status-approved">
						Approved
					</span>

					<%
					}else{
					%>

					<span class="status-rejected">
						Rejected
					</span>

					<%
					}
					%>

				</div>
			</div>

		</div>

		<div class="reason-box">

			<label>Leave Reason</label>

			<p>
				<%=rs.getString("reason") == null ? "No reason provided." : rs.getString("reason")%>
			</p>

		</div>

		<div class="action-row">

			<a href="manageLeaves.jsp" class="btn-back">

				<i class="bi bi-arrow-left"></i>
				Back to Leaves

			</a>

			<%
			if(status.equalsIgnoreCase("Pending")){
			%>

			<a
			href="../UpdateLeaveServlet?id=<%=rs.getInt("id")%>&status=Approved"
			class="btn-approve">

				<i class="bi bi-check-lg"></i>
				Approve

			</a>

			<a
			href="../UpdateLeaveServlet?id=<%=rs.getInt("id")%>&status=Rejected"
			class="btn-reject">

				<i class="bi bi-x-lg"></i>
				Reject

			</a>

			<%
			}
			%>

		</div>

	</div>

</div>

</body>
</html>