<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>

<%@ page import="java.sql.*"%>
<%@ page import="util.DBConnection"%>

<%
response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
response.setHeader("Pragma", "no-cache");
response.setDateHeader("Expires", 0);

Connection con = null;

int pendingLeaves = 0;
int approvedLeaves = 0;
int rejectedLeaves = 0;
int totalEmployees = 0;
int totalDepartments = 0;
int totalLeaveTypes = 0;

int presentToday = 0;
int absentToday = 0;
int attendancePercent = 0;

try {

	con = DBConnection.getConnection();

	PreparedStatement ps1 =
	con.prepareStatement("SELECT COUNT(*) FROM leaves WHERE status='Pending'");
	ResultSet rs1 = ps1.executeQuery();
	if(rs1.next()) pendingLeaves = rs1.getInt(1);

	PreparedStatement ps2 =
	con.prepareStatement("SELECT COUNT(*) FROM leaves WHERE status='Approved'");
	ResultSet rs2 = ps2.executeQuery();
	if(rs2.next()) approvedLeaves = rs2.getInt(1);

	PreparedStatement ps3 =
	con.prepareStatement("SELECT COUNT(*) FROM leaves WHERE status='Rejected'");
	ResultSet rs3 = ps3.executeQuery();
	if(rs3.next()) rejectedLeaves = rs3.getInt(1);

	PreparedStatement ps4 =
	con.prepareStatement("SELECT COUNT(*) FROM users WHERE role='employee'");
	ResultSet rs4 = ps4.executeQuery();
	if(rs4.next()) totalEmployees = rs4.getInt(1);

	PreparedStatement ps5 =
	con.prepareStatement("SELECT COUNT(*) FROM departments");
	ResultSet rs5 = ps5.executeQuery();
	if(rs5.next()) totalDepartments = rs5.getInt(1);

	PreparedStatement ps6 =
	con.prepareStatement("SELECT COUNT(*) FROM leave_types");
	ResultSet rs6 = ps6.executeQuery();
	if(rs6.next()) totalLeaveTypes = rs6.getInt(1);

	PreparedStatement ps7 =
	con.prepareStatement(
	"SELECT COUNT(DISTINCT user_id) FROM attendance " +
	"WHERE attendance_date=CURDATE() AND status='Present'");
	ResultSet rs7 = ps7.executeQuery();
	if(rs7.next()) presentToday = rs7.getInt(1);

	absentToday = totalEmployees - presentToday;

	if(totalEmployees > 0){
		attendancePercent = (presentToday * 100) / totalEmployees;
	}

}catch(Exception e){
	out.println(e);
}

String success = request.getParameter("success");
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Admin Dashboard</title>

<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">

<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">

<style>

:root{
	--primary:#5b3df5;
	--primary-dark:#4b2fe0;
	--bg:#f4f7fc;
	--white:#ffffff;
	--text:#111827;
	--light:#6b7280;
}

*{
	margin:0;
	padding:0;
	box-sizing:border-box;
}

body{
	font-family:'Segoe UI',sans-serif;
	background:var(--bg);
}

/* SIDEBAR */

.sidebar{
	width:250px;
	height:100vh;
	position:fixed;
	left:0;
	top:0;
	background:linear-gradient(180deg,#1e293b,#0f172a);
	padding-top:20px;
}

.logo{
	color:white;
	font-size:24px;
	font-weight:700;
	text-align:center;
	padding:20px;
	margin-bottom:20px;
	border-bottom:1px solid rgba(255,255,255,0.08);
}

.sidebar a{
	display:flex;
	align-items:center;
	gap:12px;
	padding:14px 22px;
	color:#cbd5e1;
	text-decoration:none;
	font-size:15px;
	transition:0.3s;
	margin:6px 12px;
	border-radius:12px;
}

.sidebar a:hover{
	background:rgba(255,255,255,0.08);
	color:white;
	transform:translateX(4px);
}

.sidebar a.active{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
	color:white;
}

/* MAIN */

.main-content{
	margin-left:250px;
	padding:25px;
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
	font-size:32px;
	font-weight:700;
	color:var(--text);
	margin-bottom:5px;
}

.topbar p{
	color:var(--light);
	margin:0;
}

.admin-box{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
	color:white;
	padding:12px 22px;
	border-radius:14px;
	font-weight:600;
	font-size:16px;
}

/* WELCOME */

.welcome-box{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
	padding:35px;
	border-radius:22px;
	color:white;
	margin-bottom:30px;
	box-shadow:0 10px 30px rgba(91,61,245,0.2);
}

.welcome-box h3{
	font-size:34px;
	font-weight:700;
	margin-bottom:10px;
}

.welcome-box p{
	font-size:16px;
	opacity:0.9;
}

/* CARDS */

.dashboard-cards{
	display:grid;
	grid-template-columns:repeat(6,1fr);
	gap:15px;
	margin-bottom:25px;
}

.card-link{
	text-decoration:none;
}

.card-box{
	background:white;
	border-radius:20px;
	padding:25px;
	position:relative;
	overflow:hidden;
	box-shadow:0 4px 18px rgba(0,0,0,0.06);
	transition:0.3s;
	height:220px;
}

.card-box:hover{
	transform:translateY(-8px);
	box-shadow:0 16px 30px rgba(91,61,245,0.16);
}

.card-icon{
	width:80px;
	height:80px;
	border-radius:20px;
	display:flex;
	align-items:center;
	justify-content:center;
	font-size:32px;
	color:white;
	margin-bottom:20px;
}

.bg1{background:linear-gradient(135deg,#5b3df5,#7c3aed);}
.bg2{background:linear-gradient(135deg,#06b6d4,#0891b2);}
.bg3{background:linear-gradient(135deg,#22c55e,#16a34a);}
.bg4{background:linear-gradient(135deg,#f59e0b,#d97706);}
.bg5{background:linear-gradient(135deg,#ef4444,#dc2626);}
.bg6{background:linear-gradient(135deg,#14b8a6,#0f766e);}

.card-content h4{
	font-size:20px;
	font-weight:600;
	color:#374151;
	margin-bottom:15px;
}

.card-content .count{
	font-size:48px;
	font-weight:700;
	color:#111827;
}

.card-content .label{
	color:#6b7280;
	font-size:15px;
}

/* ATTENDANCE */

.attendance-section{
	background:white;
	padding:28px;
	border-radius:20px;
	box-shadow:0 4px 18px rgba(0,0,0,0.06);
	margin-bottom:28px;
}

.section-title{
	font-size:24px;
	font-weight:700;
	color:#111827;
	margin-bottom:20px;
	display:flex;
	align-items:center;
	gap:10px;
}

.attendance-cards{
	display:grid;
	grid-template-columns:repeat(3,1fr);
	gap:18px;
	margin-bottom:25px;
}

.attendance-card{
	background:#f8fafc;
	border-radius:18px;
	padding:22px;
	transition:0.3s;
	border-left:5px solid #7c3aed;
}

.attendance-card:hover{
	transform:translateY(-6px);
	box-shadow:0 12px 24px rgba(124,58,237,0.14);
	background:white;
}

.attendance-card h4{
	font-size:16px;
	color:#6b7280;
	margin-bottom:10px;
}

.attendance-card h2{
	font-size:42px;
	font-weight:700;
	color:#111827;
}

.quick-actions{
	display:flex;
	gap:14px;
	flex-wrap:wrap;
	margin-bottom:25px;
}

.quick-btn{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
	color:white;
	padding:12px 20px;
	border-radius:14px;
	text-decoration:none;
	font-weight:600;
	transition:0.3s;
	border:none;
}

.quick-btn:hover{
	color:white;
	transform:translateY(-3px);
}

/* TABLES SIDE BY SIDE */

.dashboard-table-card{
	background:white;
	padding:22px;
	border-radius:20px;
	box-shadow:0 4px 18px rgba(0,0,0,0.06);
	height:100%;
}

.table-title{
	font-size:22px;
	font-weight:700;
	margin-bottom:18px;
	color:#111827;
	display:flex;
	align-items:center;
	gap:10px;
}

.custom-table-wrapper{
	border-radius:18px;
	overflow:hidden;
	box-shadow:0 4px 14px rgba(0,0,0,0.04);
}

.custom-table{
	width:100%;
	border-collapse:collapse;
	background:white;
}

.custom-table thead{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
}

.custom-table thead th{
	color:white;
	padding:15px;
	font-size:14px;
	font-weight:600;
	text-align:center;
}

.custom-table tbody td{
	padding:15px;
	text-align:center;
	border-bottom:1px solid #f1f5f9;
	color:#374151;
	font-size:14px;
}

.custom-table tbody tr:hover{
	background:#faf5ff;
}

.status-pending,
.status-approved,
.status-rejected,
.status-present,
.status-absent{
	padding:8px 14px;
	border-radius:30px;
	font-size:13px;
	font-weight:700;
	display:inline-block;
}

.status-pending{
	background:#fef3c7;
	color:#92400e;
}

.status-approved,
.status-present{
	background:#dcfce7;
	color:#166534;
}

.status-rejected,
.status-absent{
	background:#fee2e2;
	color:#991b1b;
}

/* TOAST */

.toast-box{
	position:fixed;
	top:25px;
	right:25px;
	z-index:9999;
	background:white;
	border-left:5px solid #22c55e;
	border-radius:14px;
	padding:18px 22px;
	box-shadow:0 10px 30px rgba(0,0,0,0.15);
	display:flex;
	align-items:center;
	gap:12px;
	animation:slideIn 0.4s ease;
}

.toast-box i{
	color:#22c55e;
	font-size:24px;
}

@keyframes slideIn{
	from{
		opacity:0;
		transform:translateX(40px);
	}
	to{
		opacity:1;
		transform:translateX(0);
	}
}

/* RESPONSIVE */

@media(max-width:1400px){
	.dashboard-cards{
		grid-template-columns:repeat(3,1fr);
	}
}

@media(max-width:900px){
	.dashboard-cards,
	.attendance-cards{
		grid-template-columns:repeat(2,1fr);
	}
}

@media(max-width:768px){

	.sidebar{
		width:100%;
		height:auto;
		position:relative;
	}

	.main-content{
		margin-left:0;
		padding:15px;
	}

	.topbar{
		flex-direction:column;
		gap:15px;
		text-align:center;
	}

	.welcome-box h3{
		font-size:28px;
	}
}

@media(max-width:600px){
	.dashboard-cards,
	.attendance-cards{
		grid-template-columns:1fr;
	}
}

</style>

</head>

<body>

<% if(success != null){ %>

<div class="toast-box" id="successToast">
	<i class="bi bi-check-circle-fill"></i>
	<div>
		<b>Login Successful!</b><br>
		Welcome Back Admin.
	</div>
</div>

<% } %>

<!-- SIDEBAR -->

<div class="sidebar">

	<div class="logo">
		<i class="bi bi-person-workspace"></i>
		ELMS
	</div>

	<a href="dashboard.jsp" class="active">
		<i class="bi bi-speedometer2"></i>
		Dashboard
	</a>

	<a href="employees.jsp">
		<i class="bi bi-people"></i>
		Employee Section
	</a>

	<a href="departments.jsp">
		<i class="bi bi-grid"></i>
		Department Section
	</a>

	<a href="leaveTypes.jsp">
		<i class="bi bi-journal-text"></i>
		Leave Types
	</a>

	<a href="manageLeaves.jsp">
		<i class="bi bi-calendar-check"></i>
		Manage Leave
	</a>

	<a href="#dashboardTables">
		<i class="bi bi-calendar2-check"></i>
		Attendance
	</a>

	<a href="<%=request.getContextPath()%>/LogoutServlet">
		<i class="bi bi-box-arrow-right"></i>
		Logout
	</a>

</div>

<!-- MAIN -->

<div class="main-content">

	<div class="topbar">

		<div>
			<h2>Admin Dashboard</h2>
			<p>Welcome back to Employee Leave Management System</p>
		</div>

		<div class="admin-box">
			<i class="bi bi-person-circle"></i>
			ADMIN PANEL
		</div>

	</div>

	<div class="welcome-box">

		<h3>Welcome Admin 👋</h3>

		<p>
			Manage employees, leaves, departments, approvals and attendance easily.
		</p>

	</div>

	<!-- EXISTING CARDS -->

	<div class="dashboard-cards">

		<a href="leaveTypes.jsp" class="card-link">
			<div class="card-box">
				<div class="card-icon bg1">
					<i class="bi bi-journal-text"></i>
				</div>
				<div class="card-content">
					<h4>Leave Types</h4>
					<div class="count"><%=totalLeaveTypes%></div>
					<div class="label">Available Leave Types</div>
				</div>
			</div>
		</a>

		<a href="employees.jsp" class="card-link">
			<div class="card-box">
				<div class="card-icon bg2">
					<i class="bi bi-people-fill"></i>
				</div>
				<div class="card-content">
					<h4>Employees</h4>
					<div class="count"><%=totalEmployees%></div>
					<div class="label">Registered Employees</div>
				</div>
			</div>
		</a>

		<a href="departments.jsp" class="card-link">
			<div class="card-box">
				<div class="card-icon bg3">
					<i class="bi bi-grid-fill"></i>
				</div>
				<div class="card-content">
					<h4>Departments</h4>
					<div class="count"><%=totalDepartments%></div>
					<div class="label">Available Departments</div>
				</div>
			</div>
		</a>

		<a href="manageLeaves.jsp?status=Pending" class="card-link">
			<div class="card-box">
				<div class="card-icon bg4">
					<i class="bi bi-hourglass-split"></i>
				</div>
				<div class="card-content">
					<h4>Pending Leaves</h4>
					<div class="count"><%=pendingLeaves%></div>
					<div class="label">Pending Applications</div>
				</div>
			</div>
		</a>

		<a href="manageLeaves.jsp?status=Rejected" class="card-link">
			<div class="card-box">
				<div class="card-icon bg5">
					<i class="bi bi-x-circle-fill"></i>
				</div>
				<div class="card-content">
					<h4>Rejected L</h4>
					<div class="count"><%=rejectedLeaves%></div>
					<div class="label">Rejected Applications</div>
				</div>
			</div>
		</a>

		<a href="manageLeaves.jsp?status=Approved" class="card-link">
			<div class="card-box">
				<div class="card-icon bg6">
					<i class="bi bi-check2-square"></i>
				</div>
				<div class="card-content">
					<h4>Approved L</h4>
					<div class="count"><%=approvedLeaves%></div>
					<div class="label">Approved Applications</div>
				</div>
			</div>
		</a>

	</div>

	<!-- ATTENDANCE OVERVIEW -->

	<div class="attendance-section">

		<div class="section-title">
			<i class="bi bi-calendar2-check"></i>
			Today Attendance Overview
		</div>

		<div class="attendance-cards">

			<div class="attendance-card">
				<h4>Present Today</h4>
				<h2><%=presentToday%></h2>
				<p class="text-muted mb-0">Employees marked attendance</p>
			</div>

			<div class="attendance-card">
				<h4>Absent Today</h4>
				<h2><%=absentToday%></h2>
				<p class="text-muted mb-0">Employees not marked yet</p>
			</div>

			<div class="attendance-card">
				<h4>Attendance Rate</h4>
				<h2><%=attendancePercent%>%</h2>
				<p class="text-muted mb-0">Today's attendance percentage</p>
			</div>

		</div>

		<div class="quick-actions">

			<a href="#dashboardTables" class="quick-btn">
				<i class="bi bi-eye"></i>
				View Tables
			</a>

			<a href="employees.jsp" class="quick-btn">
				<i class="bi bi-people"></i>
				View Employees
			</a>

			<a href="manageLeaves.jsp" class="quick-btn">
				<i class="bi bi-calendar-check"></i>
				Manage Leaves
			</a>

		</div>

	</div>

	<!-- TABLES SIDE BY SIDE -->

	<div class="row g-4" id="dashboardTables">

		<!-- ATTENDANCE TABLE -->

		<div class="col-lg-6">

			<div class="dashboard-table-card">

				<div class="table-title">
					<i class="bi bi-calendar-check"></i>
					Today Attendance
				</div>

				<div class="custom-table-wrapper">

					<table class="custom-table">

						<thead>
							<tr>
								<th>S.N</th>
								<th>Employee</th>
								<th>Department</th>
								<th>Status</th>
							</tr>
						</thead>

						<tbody>

						<%
						try{

							PreparedStatement aps =
							con.prepareStatement(
							"SELECT u.name, d.name AS dept_name, a.status " +
							"FROM users u " +
							"LEFT JOIN departments d ON u.department_id=d.id " +
							"LEFT JOIN attendance a ON u.id=a.user_id AND a.attendance_date=CURDATE() " +
							"WHERE u.role='employee' " +
							"ORDER BY u.id DESC LIMIT 5");

							ResultSet ars = aps.executeQuery();

							int sn = 1;

							while(ars.next()){

								String attStatus = ars.getString("status");
						%>

						<tr>

							<td><%=sn++%></td>

							<td><%=ars.getString("name")%></td>

							<td>
								<%=ars.getString("dept_name") == null ? "Not Assigned" : ars.getString("dept_name")%>
							</td>

							<td>

							<%
							if(attStatus != null && attStatus.equalsIgnoreCase("Present")){
							%>

								<span class="status-present">
									Present
								</span>

							<%
							}else{
							%>

								<span class="status-absent">
									Absent
								</span>

							<%
							}
							%>

							</td>

						</tr>

						<%
							}

						}catch(Exception e){
							out.println(e);
						}
						%>

						</tbody>

					</table>

				</div>

			</div>

		</div>

		<!-- RECENT LEAVES TABLE -->

		<div class="col-lg-6">

			<div class="dashboard-table-card">

				<div class="table-title">
					<i class="bi bi-journal-check"></i>
					Recent Leave Applications
				</div>

				<div class="custom-table-wrapper">

					<table class="custom-table">

						<thead>

							<tr>
								<th>S.N</th>
								<th>Employee</th>
								<th>Leave Type</th>
								<th>Status</th>
							</tr>

						</thead>

						<tbody>

						<%
						try{

							PreparedStatement ps =
							con.prepareStatement(

							"SELECT l.id,u.name,l.leave_type,l.status "+
							"FROM leaves l "+
							"JOIN users u ON l.user_id=u.id "+
							"ORDER BY l.id DESC LIMIT 5"

							);

							ResultSet rs = ps.executeQuery();

							int count = 1;

							while(rs.next()){

						%>

						<tr>

							<td><%=count++%></td>

							<td><%=rs.getString("name")%></td>

							<td><%=rs.getString("leave_type")%></td>

							<td>

							<%

							String status =
							rs.getString("status");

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

							</td>

						</tr>

						<%
							}

						}catch(Exception e){

							out.println(e);

						}
						%>

						</tbody>

					</table>

				</div>

			</div>

		</div>

	</div>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

<script>
setTimeout(function(){
	const toast = document.getElementById("successToast");
	if(toast){
		toast.style.display = "none";
	}
}, 3000);

if(window.location.search.includes("success=1")){
	window.history.replaceState({}, document.title, "dashboard.jsp");
}
</script>

</body>
</html>