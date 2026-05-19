<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8" import="java.sql.*,util.DBConnection"%>

<%
String success = request.getParameter("success");
String error = request.getParameter("error");

Connection con = DBConnection.getConnection();
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Add Employee</title>

<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css" rel="stylesheet">

<style>

body{
	margin:0;
	background:#f4f7fc;
	font-family:'Segoe UI',sans-serif;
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

.form-card{
	background:white;
	padding:35px;
	border-radius:20px;
	box-shadow:0 4px 18px rgba(0,0,0,0.06);
	max-width:700px;
	margin:auto;
	transition:0.3s;
}

.form-card:hover{
	transform:translateY(-5px);
	box-shadow:0 14px 30px rgba(91,61,245,0.14);
}

.form-title{
	font-size:28px;
	font-weight:700;
	margin-bottom:25px;
	color:#111827;
}

.form-label{
	font-weight:600;
	margin-bottom:8px;
	color:#374151;
}

.form-control{
	height:52px;
	border-radius:14px;
	border:1px solid #d1d5db;
}

.form-control:focus{
	box-shadow:none;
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

.alert{
	border-radius:14px;
	box-shadow:0 4px 14px rgba(0,0,0,0.05);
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

<% if(success != null){ %>

<div class="alert alert-success alert-dismissible fade show">
	<i class="bi bi-check-circle-fill"></i>
	Employee added successfully!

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

	<div class="topbar">

		<div>
			<h2>Add Employee</h2>
			<p>Home / Employee Section / Add Employee</p>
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
			<i class="bi bi-person-plus-fill"></i>
			Add New Employee
		</div>

		<form action="<%=request.getContextPath()%>/AddEmployeeServlet"
			method="post">

			<div class="mb-4">

				<label class="form-label">
					Full Name
				</label>

				<input type="text"
					name="name"
					class="form-control"
					placeholder="Enter Employee Name"
					required>

			</div>

			<div class="mb-4">

				<label class="form-label">
					Email Address
				</label>

				<input type="email"
					name="email"
					class="form-control"
					placeholder="Enter Email Address"
					required>

			</div>

			<div class="mb-4">

				<label class="form-label">
					Password
				</label>

				<input type="password"
					name="password"
					class="form-control"
					placeholder="Enter Password"
					required>

			</div>

			<div class="mb-4">

				<label class="form-label">
					Department
				</label>

				<select name="department_id"
					class="form-control"
					required>

					<option value="">
						Select Department
					</option>

					<%
					PreparedStatement deptPs =
					con.prepareStatement(
					"SELECT * FROM departments ORDER BY name ASC");

					ResultSet deptRs =
					deptPs.executeQuery();

					while(deptRs.next()){
					%>

					<option value="<%=deptRs.getInt("id")%>">
						<%=deptRs.getString("name")%>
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

					<button class="btn btn-purple w-100">

						<i class="bi bi-person-plus-fill"></i>
						Add Employee

					</button>

				</div>

			</div>

		</form>

	</div>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>