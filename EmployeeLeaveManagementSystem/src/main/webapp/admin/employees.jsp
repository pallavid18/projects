<%@ page language="java" contentType="text/html; charset=UTF-8"
pageEncoding="UTF-8"
import="java.sql.*,util.DBConnection"%>

<%

Connection con = DBConnection.getConnection();

/* PAGINATION */

int currentPage = 1;
int recordsPerPage = 5;

if(request.getParameter("page") != null){

	currentPage =
	Integer.parseInt(
	request.getParameter("page")
	);
}

int start =
(currentPage - 1) * recordsPerPage;

/* SUCCESS / ERROR */

String success =
request.getParameter("success");

String error =
request.getParameter("error");

/* TOTAL EMPLOYEE */

PreparedStatement countPs =
con.prepareStatement(

"SELECT COUNT(*) FROM users " +
"WHERE role='employee'"

);

ResultSet countRs =
countPs.executeQuery();

int totalEmployees = 0;

if(countRs.next()){

	totalEmployees =
	countRs.getInt(1);
}

int totalPages =
(int)Math.ceil(
(double)totalEmployees / recordsPerPage
);

/* EMPLOYEE LIST */

PreparedStatement ps =
con.prepareStatement(

"SELECT u.*, d.name AS dept_name " +
"FROM users u " +
"LEFT JOIN departments d " +
"ON u.department_id=d.id " +
"WHERE u.role='employee' " +
"ORDER BY u.id DESC " +
"LIMIT ?,?"

);

ps.setInt(1, start);
ps.setInt(2, recordsPerPage);

ResultSet rs = ps.executeQuery();

%>

<!DOCTYPE html>
<html>
<head>

<meta charset="UTF-8">

<title>Employees</title>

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

/* ALERT */

.alert{
	border-radius:14px;
	box-shadow:0 4px 14px rgba(0,0,0,0.05);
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
	margin:0;
	color:#111827;
}

.topbar p{
	color:#6b7280;
	margin:0;
}

.admin-box{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
	color:white;
	padding:12px 22px;
	border-radius:14px;
	font-weight:600;
}

.back-btn{
	background:#eef2ff;
	color:#5b3df5;
	padding:12px 18px;
	border-radius:14px;
	text-decoration:none;
	font-weight:600;
	transition:0.3s;
}

.back-btn:hover{
	background:#ddd6fe;
	color:#5b3df5;
	transform:translateY(-3px);
}

/* STATS */

.stats-card{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
	color:white;
	padding:28px;
	border-radius:22px;
	margin-bottom:28px;
	box-shadow:0 10px 30px rgba(91,61,245,0.18);
}

.stats-card h3{
	font-size:34px;
	font-weight:700;
	margin-bottom:10px;
}

/* TABLE CARD */

.table-card{
	background:white;
	border-radius:20px;
	padding:28px;
	box-shadow:0 4px 18px rgba(0,0,0,0.06);
}

.table-header{
	display:flex;
	justify-content:space-between;
	align-items:center;
	margin-bottom:22px;
	flex-wrap:wrap;
	gap:15px;
}

.table-title{
	font-size:26px;
	font-weight:700;
	color:#111827;
}

/* BUTTONS */

.btn-purple{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
	color:white;
	border:none;
	padding:12px 20px;
	border-radius:14px;
	font-weight:600;
	text-decoration:none;
	transition:0.3s;
}

.btn-purple:hover{
	color:white;
	transform:translateY(-3px);
	box-shadow:0 10px 20px rgba(91,61,245,0.25);
}

.action-buttons{
	display:flex;
	justify-content:center;
	gap:8px;
	flex-wrap:nowrap;
}

.btn-edit{
	background:#0ea5e9;
	color:white;
	border:none;
	padding:10px 14px;
	border-radius:10px;
	text-decoration:none;
	font-size:14px;
	font-weight:600;
	transition:0.3s;
}

.btn-delete{
	background:#ef4444;
	color:white;
	border:none;
	padding:10px 14px;
	border-radius:10px;
	text-decoration:none;
	font-size:14px;
	font-weight:600;
	transition:0.3s;
}

.btn-edit:hover,
.btn-delete:hover{
	color:white;
	transform:translateY(-2px);
}

/* TABLE */

.custom-table-wrapper{
	border-radius:18px;
	overflow-x:auto;
	box-shadow:0 4px 14px rgba(0,0,0,0.04);
}

.custom-table{
	width:100%;
	min-width:900px;
	border-collapse:collapse;
	background:white;
}

.custom-table thead{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
}

.custom-table thead th{
	color:white;
	padding:16px;
	font-size:14px;
	font-weight:600;
	text-align:center;
}

.custom-table tbody td{
	padding:16px;
	text-align:center;
	border-bottom:1px solid #f1f5f9;
	color:#374151;
	font-size:14px;
}

.custom-table tbody tr{
	transition:0.3s;
}

.custom-table tbody tr:hover{
	background:#faf5ff;
}

.badge-role{
	background:#dcfce7;
	color:#166534;
	padding:8px 14px;
	border-radius:30px;
	font-size:13px;
	font-weight:700;
}

/* PAGINATION */

.pagination-box{
	margin-top:25px;
	display:flex;
	justify-content:center;
	gap:10px;
	flex-wrap:wrap;
}

.page-btn{
	min-width:44px;
	height:44px;
	border:none;
	border-radius:12px;
	background:white;
	box-shadow:0 4px 12px rgba(0,0,0,0.06);
	color:#374151;
	font-weight:600;
	text-decoration:none;
	display:flex;
	align-items:center;
	justify-content:center;
	transition:0.3s;
}

.page-btn:hover{
	background:#f3f0ff;
	transform:translateY(-3px);
	color:#5b3df5;
}

.active-page{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
	color:white !important;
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

	.table-header{
		flex-direction:column;
		align-items:stretch;
	}
}

</style>

</head>

<body>

<%@ include file="sidebar.jsp" %>

<div class="main-content">

<!-- ALERTS -->

<% if(success != null){ %>

<div class="alert alert-success alert-dismissible fade show">

	<i class="bi bi-check-circle-fill"></i>

	<%

	if(success.equals("added")){
		out.print("Employee added successfully!");
	}
	else if(success.equals("updated")){
		out.print("Employee updated successfully!");
	}
	else if(success.equals("deleted")){
		out.print("Employee deleted successfully!");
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

	Something went wrong.

	<button type="button"
	class="btn-close"
	data-bs-dismiss="alert"></button>

</div>

<% } %>

<!-- TOPBAR -->

<div class="topbar">

	<div>

		<h2>Employees</h2>

		<p>Home / Employees</p>

	</div>

	<div class="d-flex align-items-center gap-2 flex-wrap">

		<a href="dashboard.jsp"
		class="back-btn">

			<i class="bi bi-arrow-left"></i>
			Back

		</a>

		<div class="admin-box">

			<i class="bi bi-person-circle"></i>
			ADMIN PANEL

		</div>

	</div>

</div>

<!-- STATS -->

<div class="stats-card">

	<h3>

		Total Employees :
		<%=totalEmployees%>

	</h3>

	<p class="mb-0">

		Manage all registered employees professionally.

	</p>

</div>

<!-- TABLE -->

<div class="table-card">

	<div class="table-header">

		<div class="table-title">

			<i class="bi bi-people-fill"></i>

			Employee Management

		</div>

		<a href="addEmployee.jsp"
		class="btn-purple">

			<i class="bi bi-person-plus-fill"></i>

			Add Employee

		</a>

	</div>

	<div class="custom-table-wrapper">

		<table class="custom-table">

			<thead>

				<tr>

					<th>ID</th>
					<th>Name</th>
					<th>Email</th>
					<th>Department</th>
					<th>Role</th>
					<th>Actions</th>

				</tr>

			</thead>

			<tbody>

			<%
			while(rs.next()){
			%>

			<tr>

				<td>#<%=rs.getInt("id")%></td>

				<td><%=rs.getString("name")%></td>

				<td><%=rs.getString("email")%></td>

				<td>

				<%=rs.getString("dept_name") == null
				? "Not Assigned"
				: rs.getString("dept_name")%>

				</td>

				<td>

					<span class="badge-role">

						<%=rs.getString("role")%>

					</span>

				</td>

				<td>

					<div class="action-buttons">

						<a href="editEmployee.jsp?id=<%=rs.getInt("id")%>"
						class="btn-edit">

							<i class="bi bi-pencil-square"></i>

						</a>

						<a href="<%=request.getContextPath()%>/DeleteEmployeeServlet?id=<%=rs.getInt("id")%>"
						class="btn-delete"
						onclick="return confirm('Delete Employee?')">

							<i class="bi bi-trash-fill"></i>

						</a>

					</div>

				</td>

			</tr>

			<%
			}
			%>

			</tbody>

		</table>

	</div>

<!-- PAGINATION -->

<div class="pagination-box">

<%

if(currentPage > 1){
%>

<a class="page-btn"
href="employees.jsp?page=<%=currentPage-1%>">

	<i class="bi bi-chevron-left"></i>

</a>

<%
}

for(int i=1; i<=totalPages; i++){
%>

<a class="page-btn <%=currentPage == i ? "active-page" : ""%>"
href="employees.jsp?page=<%=i%>">

	<%=i%>

</a>

<%
}

if(currentPage < totalPages){
%>

<a class="page-btn"
href="employees.jsp?page=<%=currentPage+1%>">

	<i class="bi bi-chevron-right"></i>

</a>

<%
}
%>

</div>

</div>

</div>

<script
src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js">
</script>

</body>
</html>