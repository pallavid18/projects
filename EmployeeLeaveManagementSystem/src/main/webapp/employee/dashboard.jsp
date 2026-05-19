<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8" import="java.sql.*,java.time.*,util.DBConnection"%>

<%
Integer userIdObj = (Integer) session.getAttribute("user_id");

if(userIdObj == null){
	response.sendRedirect("../login.jsp");
	return;
}

int userId = userIdObj;

Connection con = DBConnection.getConnection();

/* EMPLOYEE INFO */

PreparedStatement userPs = con.prepareStatement(
"SELECT u.name,d.name AS dept_name " +
"FROM users u " +
"LEFT JOIN departments d ON u.department_id=d.id " +
"WHERE u.id=?"
);

userPs.setInt(1,userId);

ResultSet userRs = userPs.executeQuery();

String employeeName = "";
String departmentName = "";

if(userRs.next()){
	employeeName = userRs.getString("name");
	departmentName = userRs.getString("dept_name");
}

/* ATTENDANCE */

LocalDate today = LocalDate.now();

PreparedStatement attendancePs = con.prepareStatement(
"SELECT * FROM attendance WHERE user_id=? AND attendance_date=?"
);

attendancePs.setInt(1,userId);
attendancePs.setDate(2,java.sql.Date.valueOf(today));

ResultSet attendanceRs = attendancePs.executeQuery();

boolean alreadyMarked = attendanceRs.next();

/* TOTAL PRESENT */

PreparedStatement presentPs = con.prepareStatement(
"SELECT COUNT(*) FROM attendance WHERE user_id=? AND status='Present'"
);

presentPs.setInt(1,userId);

ResultSet presentRs = presentPs.executeQuery();

int totalPresent = 0;

if(presentRs.next()){
	totalPresent = presentRs.getInt(1);
}

/* TOTAL APPLIED LEAVES */

PreparedStatement leavePs = con.prepareStatement(
"SELECT COUNT(*) FROM leaves WHERE user_id=?"
);

leavePs.setInt(1,userId);

ResultSet leaveRs = leavePs.executeQuery();

int totalLeaves = 0;

if(leaveRs.next()){
	totalLeaves = leaveRs.getInt(1);
}

/* REMAINING LEAVES */

PreparedStatement remainPs = con.prepareStatement(
"SELECT SUM(total_leaves) FROM leave_types"
);

ResultSet remainRs = remainPs.executeQuery();

int totalCompanyLeaves = 0;

if(remainRs.next()){
	totalCompanyLeaves = remainRs.getInt(1);
}

PreparedStatement usedLeavePs = con.prepareStatement(
"SELECT COUNT(*) FROM leaves WHERE user_id=? AND status='Approved'"
);

usedLeavePs.setInt(1,userId);

ResultSet usedLeaveRs = usedLeavePs.executeQuery();

int usedLeaves = 0;

if(usedLeaveRs.next()){
	usedLeaves = usedLeaveRs.getInt(1);
}

int remainingLeaves = totalCompanyLeaves - usedLeaves;

String success = request.getParameter("success");
String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Employee Dashboard</title>

<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">

<style>

*{
	margin:0;
	padding:0;
	box-sizing:border-box;
}

body{
	background:#f4f7fc;
	font-family:'Segoe UI',sans-serif;
}

/* SIDEBAR */

.sidebar{
	width:260px;
	height:100vh;
	position:fixed;
	left:0;
	top:0;
	background:linear-gradient(180deg,#0f172a,#111827);
	padding-top:20px;
}

.logo{
	color:white;
	font-size:22px;
	font-weight:700;
	padding:28px;
}

.sidebar a{
	display:block;
	color:#d1d5db;
	text-decoration:none;
	padding:16px 22px;
	margin:10px 14px;
	border-radius:14px;
	transition:0.3s;
	font-size:16px;
}

.sidebar a:hover,
.active-menu{
	background:linear-gradient(135deg,#7c3aed,#9333ea);
	color:white !important;
}

.sidebar i{
	margin-right:10px;
}

/* MAIN */

.main{
	margin-left:260px;
	padding:28px;
}

/* TOPBAR */

.topbar{
	background:white;
	border-radius:24px;
	padding:28px;
	display:flex;
	justify-content:space-between;
	align-items:center;
	box-shadow:0 4px 18px rgba(0,0,0,0.05);
	margin-bottom:28px;
}

.topbar h1{
	font-weight:700;
	color:#111827;
}

.topbar p{
	color:#6b7280;
	margin:0;
}

.user-btn{
	background:linear-gradient(135deg,#7c3aed,#9333ea);
	color:white;
	padding:14px 24px;
	border-radius:14px;
	font-weight:600;
}

/* ALERT */

.alert{
	border-radius:14px;
	box-shadow:0 4px 14px rgba(0,0,0,0.05);
}

/* WELCOME */

.welcome-box{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
	border-radius:28px;
	padding:38px;
	color:white;
	margin-bottom:28px;
	box-shadow:0 10px 30px rgba(91,61,245,0.20);
}

.welcome-box h1{
	font-weight:700;
	margin-bottom:10px;
}

/* CARDS */

.dashboard-cards{
	display:grid;
	grid-template-columns:repeat(auto-fit,minmax(220px,1fr));
	gap:18px;
	margin-bottom:28px;
}

.card-box{
	background:white;
	border-radius:22px;
	padding:22px;
	height:165px;
	box-shadow:0 4px 18px rgba(0,0,0,0.05);
	transition:0.3s;
	position:relative;
	overflow:hidden;
}

.card-box:hover{
	transform:translateY(-7px);
	box-shadow:0 14px 30px rgba(124,58,237,0.15);
}

.card-box::before{
	content:'';
	position:absolute;
	top:0;
	left:0;
	width:100%;
	height:5px;
	background:linear-gradient(135deg,#7c3aed,#9333ea);
}

.icon-box{
	width:56px;
	height:56px;
	border-radius:16px;
	display:flex;
	align-items:center;
	justify-content:center;
	font-size:23px;
	color:white;
	margin-bottom:14px;
}

.green{
	background:linear-gradient(135deg,#22c55e,#16a34a);
}

.purple{
	background:linear-gradient(135deg,#7c3aed,#9333ea);
}

.orange{
	background:linear-gradient(135deg,#f59e0b,#ea580c);
}

.card-box h2{
	font-size:30px;
	font-weight:700;
	color:#111827;
	margin:0;
}

.card-box p{
	color:#6b7280;
	font-size:15px;
	margin-top:8px;
}

/* QUICK ACTIONS */

.quick-box{
	background:white;
	border-radius:24px;
	padding:30px;
	box-shadow:0 4px 18px rgba(0,0,0,0.05);
}

.quick-box h3{
	font-weight:700;
	color:#111827;
}

.action-buttons{
	margin-top:20px;
	display:flex;
	gap:16px;
	flex-wrap:wrap;
}

.action-btn{
	background:linear-gradient(135deg,#7c3aed,#9333ea);
	border:none;
	color:white;
	padding:14px 24px;
	border-radius:14px;
	text-decoration:none;
	font-weight:600;
	transition:0.3s;
}

.action-btn:hover{
	color:white;
	transform:translateY(-3px);
	box-shadow:0 10px 20px rgba(124,58,237,0.22);
}

.action-btn-green{
	background:linear-gradient(135deg,#22c55e,#16a34a);
}

.action-btn-light{
	background:#eef2ff;
	color:#5b3df5;
}

.action-btn-light:hover{
	color:#5b3df5;
}

/* MODAL */

.modal-content{
	border:none;
	border-radius:24px;
}

.modal-header{
	border:none;
	padding:24px 24px 10px;
}

.modal-title{
	font-weight:700;
}

.modal-body{
	padding:20px 24px 28px;
}

.form-label{
	font-weight:600;
	color:#374151;
}

.form-control{
	height:52px;
	border-radius:14px;
	border:1px solid #d1d5db;
}

.form-control:focus{
	box-shadow:none;
	border-color:#7c3aed;
}

textarea.form-control{
	height:100px;
}

/* RESPONSIVE */

@media(max-width:768px){

	.sidebar{
		width:100%;
		height:auto;
		position:relative;
	}

	.main{
		margin-left:0;
		padding:15px;
	}

	.topbar{
		flex-direction:column;
		gap:15px;
		text-align:center;
	}

	.welcome-box{
		padding:28px;
	}
}

</style>
</head>

<body>

<!-- SIDEBAR -->

<div class="sidebar">

	<div class="logo">
		<i class="bi bi-person-badge-fill"></i>
		ELMS
	</div>

	<a href="dashboard.jsp" class="active-menu">
		<i class="bi bi-speedometer2"></i>
		Dashboard
	</a>

	<a href="markAttendance.jsp">
		<i class="bi bi-calendar-check"></i>
		Attendance
	</a>

	<a href="viewLeaves.jsp">
		<i class="bi bi-journal-check"></i>
		View Leaves
	</a>

	<a href="<%=request.getContextPath()%>/LogoutServlet">
		<i class="bi bi-box-arrow-right"></i>
		Logout
	</a>

</div>

<!-- MAIN -->

<div class="main">

<% if(success != null){ %>

<div class="alert alert-success alert-dismissible fade show">
	<i class="bi bi-check-circle-fill"></i>

	<%
	if(success.equals("leave")){
		out.print("Leave applied successfully!");
	}else{
		out.print("Login Successfully!");
	}
	%>

	<button type="button"
	class="btn-close"
	data-bs-dismiss="alert"></button>
</div>

<% } %>

<% if(error != null){ %>

<div class="alert alert-danger alert-dismissible fade show">
	<i class="bi bi-exclamation-triangle-fill"></i>
	Something went wrong. Please try again.

	<button type="button"
	class="btn-close"
	data-bs-dismiss="alert"></button>
</div>

<% } %>

	<!-- TOPBAR -->

	<div class="topbar">

		<div>
			<h1>Employee Dashboard</h1>
			<p>Welcome back to ELMS</p>
		</div>

		<div class="user-btn">
			<i class="bi bi-person-circle"></i>
			<%=employeeName%>
		</div>

	</div>

	<!-- WELCOME -->

	<div class="welcome-box">

		<h1>
			Welcome <%=employeeName%> 👋
		</h1>

		<p style="font-size:19px;margin:0;">
			Department :
			<b><%=departmentName == null ? "Not Assigned" : departmentName%></b>
		</p>

	</div>

	<!-- DASHBOARD CARDS -->

	<div class="dashboard-cards">

		<div class="card-box">

			<div class="icon-box green">
				<i class="bi bi-check2-square"></i>
			</div>

			<h2><%=totalPresent%></h2>
			<p>Total Present</p>

		</div>

		<div class="card-box">

			<div class="icon-box purple">
				<i class="bi bi-calendar-check"></i>
			</div>

			<h2><%=totalLeaves%></h2>
			<p>Total Applied Leaves</p>

		</div>

		<div class="card-box">

			<div class="icon-box orange">
				<i class="bi bi-clipboard-check"></i>
			</div>

			<h2><%=alreadyMarked ? "Present" : "Absent"%></h2>
			<p>Today's Status</p>

		</div>

		<div class="card-box">

			<div class="icon-box purple">
				<i class="bi bi-calendar-heart"></i>
			</div>

			<h2><%=remainingLeaves%></h2>
			<p>Remaining Leaves</p>

		</div>

	</div>

	<!-- QUICK ACTIONS -->

	<div class="quick-box">

		<h3>
			<i class="bi bi-lightning-charge-fill"></i>
			Quick Actions
		</h3>

		<div class="action-buttons">

			<a href="markAttendance.jsp"
			class="action-btn action-btn-green">

				<i class="bi bi-check-circle"></i>
				Mark Attendance

			</a>

			<button class="action-btn"
			data-bs-toggle="modal"
			data-bs-target="#applyLeaveModal">

				<i class="bi bi-pencil-square"></i>
				Apply Leave

			</button>

			<a href="viewLeaves.jsp"
			class="action-btn action-btn-light">

				<i class="bi bi-calendar2-check"></i>
				View Leaves

			</a>

		</div>

	</div>

</div>

<!-- APPLY LEAVE MODAL -->

<div class="modal fade" id="applyLeaveModal" tabindex="-1">

	<div class="modal-dialog">

		<div class="modal-content">

			<div class="modal-header">

				<h5 class="modal-title">
					Apply Leave
				</h5>

				<button type="button"
				class="btn-close"
				data-bs-dismiss="modal"></button>

			</div>

			<div class="modal-body">

				<form action="<%=request.getContextPath()%>/ApplyLeaveServlet"
					method="post">

					<div class="mb-3">

						<label class="form-label">
							Leave Type
						</label>

						<select name="type"
						class="form-control"
						required>

							<option value="">
								Select Leave Type
							</option>

							<%
							PreparedStatement typePs =
							con.prepareStatement(
							"SELECT * FROM leave_types"
							);

							ResultSet typeRs =
							typePs.executeQuery();

							while(typeRs.next()){
							%>

							<option value="<%=typeRs.getString("type")%>">
								<%=typeRs.getString("type")%>
							</option>

							<%
							}
							%>

						</select>

					</div>

					<div class="mb-3">

						<label class="form-label">
							From Date
						</label>

						<input type="date"
						name="from"
						class="form-control"
						required>

					</div>

					<div class="mb-3">

						<label class="form-label">
							To Date
						</label>

						<input type="date"
						name="to"
						class="form-control"
						required>

					</div>

					<div class="mb-3">

						<label class="form-label">
							Reason
						</label>

						<textarea name="reason"
						class="form-control"></textarea>

					</div>

					<button class="action-btn w-100">

						<i class="bi bi-send-fill"></i>
						Apply Leave

					</button>

				</form>

			</div>

		</div>

	</div>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>