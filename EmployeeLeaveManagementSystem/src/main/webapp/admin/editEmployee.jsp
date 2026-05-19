<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8" import="java.sql.*,util.DBConnection"%>

<%
String empId = request.getParameter("id");

if(empId == null){
	out.println("<h2 style='color:red;text-align:center;margin-top:40px;'>Invalid Employee ID</h2>");
	return;
}

Connection con = DBConnection.getConnection();

PreparedStatement ps = con.prepareStatement(
"SELECT u.*, d.name AS dept_name " +
"FROM users u " +
"LEFT JOIN departments d ON u.department_id = d.id " +
"WHERE u.id=?"
);

ps.setInt(1, Integer.parseInt(empId));

ResultSet rs = ps.executeQuery();

if(!rs.next()){
	out.println("<h2 style='color:red;text-align:center;margin-top:40px;'>Employee not found</h2>");
	return;
}
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Edit Employee</title>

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

.main-content{
	margin-left:250px;
	padding:25px;
	width:calc(100% - 250px);
	min-height:100vh;
}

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

.form-card{
	background:white;
	padding:35px;
	border-radius:20px;
	box-shadow:0 4px 18px rgba(0,0,0,0.06);
	max-width:760px;
	margin:auto;
	transition:0.3s;
}

.form-card:hover{
	transform:translateY(-6px);
	box-shadow:0 16px 30px rgba(91,61,245,0.16);
}

.form-title{
	font-size:24px;
	font-weight:700;
	color:#111827;
	margin-bottom:25px;
	display:flex;
	align-items:center;
	gap:10px;
}

.employee-info-box{
	background:#f8fafc;
	border-left:5px solid #7c3aed;
	border-radius:18px;
	padding:20px;
	margin-bottom:25px;
}

.employee-info-box h5{
	font-size:20px;
	font-weight:700;
	color:#111827;
	margin-bottom:5px;
}

.employee-info-box p{
	margin:0;
	color:#6b7280;
	font-size:15px;
}

.form-label{
	font-weight:600;
	margin-bottom:8px;
	color:#374151;
}

.form-control,
.form-select{
	height:52px;
	border-radius:14px;
	border:1px solid #d1d5db;
	font-size:15px;
	padding-left:15px;
}

.form-control:focus,
.form-select:focus{
	box-shadow:0 0 0 4px rgba(91,61,245,0.12);
	border-color:#5b3df5;
}

.btn-purple{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
	color:white;
	border:none;
	height:52px;
	border-radius:14px;
	font-size:16px;
	font-weight:600;
	transition:0.3s;
}

.btn-purple:hover{
	color:white;
	transform:translateY(-3px);
	box-shadow:0 10px 20px rgba(91,61,245,0.25);
}

.btn-back{
	background:#e5e7eb;
	color:#374151;
	border:none;
	height:52px;
	border-radius:14px;
	font-size:16px;
	font-weight:600;
	text-decoration:none;
	display:flex;
	align-items:center;
	justify-content:center;
	gap:8px;
	transition:0.3s;
}

.btn-back:hover{
	color:#374151;
	transform:translateY(-3px);
	box-shadow:0 8px 16px rgba(0,0,0,0.08);
}

@media(max-width:768px){
	.main-content{
		margin-left:0;
		width:100%;
		padding:15px;
	}

	.topbar{
		flex-direction:column;
		gap:15px;
		text-align:center;
	}
}
</style>

</head>

<body>

<%@ include file="sidebar.jsp" %>

<div class="main-content">

	<div class="topbar">
		<div>
			<h2>Edit Employee</h2>
			<p>Home / Employee Section / Edit Employee</p>
		</div>

		<div class="d-flex align-items-center gap-2 flex-wrap">

			<a href="employees.jsp"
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

	<div class="form-card">

		<div class="form-title">
			<i class="bi bi-pencil-square"></i>
			Update Employee Information
		</div>

		<div class="employee-info-box">
			<h5><%= rs.getString("name") %></h5>
			<p>
				Current Department:
				<%= rs.getString("dept_name") == null ? "Not Assigned" : rs.getString("dept_name") %>
			</p>
		</div>

		<form action="<%=request.getContextPath()%>/UpdateEmployeeServlet" method="post">

			<input type="hidden" name="id" value="<%= rs.getInt("id") %>">

			<div class="mb-4">
				<label class="form-label">Full Name</label>
				<input type="text"
					name="name"
					class="form-control"
					value="<%= rs.getString("name") %>"
					required>
			</div>

			<div class="mb-4">
				<label class="form-label">Email Address</label>
				<input type="email"
					name="email"
					class="form-control"
					value="<%= rs.getString("email") %>"
					required>
			</div>

			<div class="mb-4">
				<label class="form-label">Department</label>

				<select name="department_id" class="form-select" required>
					<option value="">Select Department</option>

					<%
					PreparedStatement deptPs = con.prepareStatement("SELECT * FROM departments ORDER BY name ASC");
					ResultSet deptRs = deptPs.executeQuery();

					while(deptRs.next()){
						int deptId = deptRs.getInt("id");
						int empDept = rs.getInt("department_id");
					%>

					<option value="<%= deptId %>"
						<%= (deptId == empDept) ? "selected" : "" %>>
						<%= deptRs.getString("name") %>
					</option>

					<%
					}
					%>
				</select>
			</div>

			<div class="row g-3">
				<div class="col-md-6">
					<a href="employees.jsp" class="btn-back">
						<i class="bi bi-arrow-left"></i>
						Back
					</a>
				</div>

				<div class="col-md-6">
					<button type="submit" class="btn btn-purple w-100">
						<i class="bi bi-check-circle-fill"></i>
						Update Employee
					</button>
				</div>
			</div>

		</form>

	</div>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>