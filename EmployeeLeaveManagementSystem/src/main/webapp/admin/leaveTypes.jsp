<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8" import="java.sql.*,util.DBConnection"%>

<%
Connection con = DBConnection.getConnection();

/* ADD LEAVE TYPE */

if(request.getParameter("add") != null){

	String leaveType =
	request.getParameter("leaveType");

	try{

		PreparedStatement addPs =
		con.prepareStatement(
		"INSERT INTO leave_types(type) VALUES(?)");

		addPs.setString(1, leaveType);

		addPs.executeUpdate();

		response.sendRedirect("leaveTypes.jsp?success=add");
		return;

	}catch(Exception e){

		response.sendRedirect("leaveTypes.jsp?error=1");
		return;
	}
}

/* DELETE */

if(request.getParameter("delete") != null){

	try{

		int id =
		Integer.parseInt(
		request.getParameter("delete"));

		PreparedStatement deletePs =
		con.prepareStatement(
		"DELETE FROM leave_types WHERE id=?");

		deletePs.setInt(1,id);

		deletePs.executeUpdate();

		response.sendRedirect("leaveTypes.jsp?success=delete");
		return;

	}catch(Exception e){

		response.sendRedirect("leaveTypes.jsp?error=1");
		return;
	}
}

String search =
request.getParameter("search");

if(search == null){
	search = "";
}

/* PAGINATION */

int currentPage = 1;
int recordsPerPage = 5;

if(request.getParameter("page") != null){
	currentPage =
	Integer.parseInt(
	request.getParameter("page"));
}

int start =
(currentPage - 1) * recordsPerPage;

/* TOTAL LEAVE TYPES */

String countQuery =
"SELECT COUNT(*) FROM leave_types ";

if(!search.trim().equals("")){
	countQuery += "WHERE type LIKE ? ";
}

PreparedStatement totalPs =
con.prepareStatement(countQuery);

if(!search.trim().equals("")){
	totalPs.setString(1, "%" + search + "%");
}

ResultSet totalRs =
totalPs.executeQuery();

int totalLeaveTypes = 0;

if(totalRs.next()){
	totalLeaveTypes =
	totalRs.getInt(1);
}

int totalPages =
(int)Math.ceil(
(double)totalLeaveTypes / recordsPerPage
);

/* LEAVE TYPES LIST */

String listQuery =
"SELECT * FROM leave_types ";

if(!search.trim().equals("")){
	listQuery += "WHERE type LIKE ? ";
}

listQuery +=
"ORDER BY id DESC LIMIT ?,?";

PreparedStatement ps =
con.prepareStatement(listQuery);

int paramIndex = 1;

if(!search.trim().equals("")){
	ps.setString(
	paramIndex++,
	"%" + search + "%"
	);
}

ps.setInt(paramIndex++, start);
ps.setInt(paramIndex++, recordsPerPage);

ResultSet rs =
ps.executeQuery();

String success =
request.getParameter("success");

String error =
request.getParameter("error");
%>

<!DOCTYPE html>
<html>
<head>

<meta charset="UTF-8">

<title>Leave Types</title>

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

/* STATUS */

.status-card{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
	color:white;
	padding:28px;
	border-radius:22px;
	margin-bottom:28px;
	box-shadow:0 10px 30px rgba(91,61,245,0.18);
}

.status-card h3{
	font-size:34px;
	font-weight:700;
	margin-bottom:10px;
}

/* CARD */

.card-box{
	background:white;
	padding:28px;
	border-radius:20px;
	box-shadow:0 4px 18px rgba(0,0,0,0.06);
}

/* FORM */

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
	font-weight:600;
	transition:0.3s;
}

.btn-purple:hover{
	color:white;
	transform:translateY(-3px);
	box-shadow:0 10px 20px rgba(91,61,245,0.25);
}

/* SEARCH */

.search-box{
	display:flex;
	gap:12px;
	margin:24px 0;
}

.search-box input{
	max-width:320px;
}

/* TABLE */

.table-wrapper{
	border-radius:18px;
	overflow-x:auto;
	box-shadow:0 4px 14px rgba(0,0,0,0.04);
}

.custom-table{
	width:100%;
	min-width:700px;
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

/* BADGE */

.leave-badge{
	background:#eef2ff;
	color:#4338ca;
	padding:9px 16px;
	border-radius:30px;
	font-size:14px;
	font-weight:600;
	display:inline-block;
}

/* DELETE */

.btn-delete{
	background:#ef4444;
	color:white;
	padding:9px 16px;
	border-radius:10px;
	text-decoration:none;
	font-size:14px;
	font-weight:600;
	transition:0.3s;
	display:inline-flex;
	align-items:center;
	gap:6px;
}

.btn-delete:hover{
	background:#dc2626;
	color:white;
	transform:translateY(-2px);
}

/* ALERT */

.alert{
	border-radius:14px;
	box-shadow:0 4px 14px rgba(0,0,0,0.05);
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

	.search-box{
		flex-direction:column;
	}

	.search-box input{
		max-width:100%;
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

	<%
	if(success.equals("add")){
	%>

	Leave Type Added Successfully!

	<%
	}else if(success.equals("delete")){
	%>

	Leave Type Deleted Successfully!

	<%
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

	Something went wrong!

	<button type="button"
	class="btn-close"
	data-bs-dismiss="alert"></button>

</div>

<% } %>

	<!-- TOPBAR -->

	<div class="topbar">

		<div>

			<h2>Leave Types</h2>

			<p>Home / Leave Types Management</p>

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

	<!-- STATUS -->

	<div class="status-card">

		<h3>
			<%=totalLeaveTypes%>
		</h3>

		<p class="mb-0">
			Total Leave Types Available
		</p>

	</div>

	<!-- MAIN CARD -->

	<div class="card-box">

		<!-- ADD -->

		<form method="post">

			<div class="row g-3">

				<div class="col-md-9">

					<input
					type="text"
					name="leaveType"
					class="form-control"
					placeholder="Enter Leave Type Name"
					required>

				</div>

				<div class="col-md-3">

					<button
					type="submit"
					name="add"
					class="btn btn-purple w-100">

						<i class="bi bi-plus-circle-fill"></i>

						Add Leave Type

					</button>

				</div>

			</div>

		</form>

		<!-- SEARCH -->

		<form method="get"
		class="search-box">

			<input
			type="text"
			name="search"
			value="<%=search%>"
			class="form-control"
			placeholder="Search Leave Type">

			<button class="btn btn-purple">

				<i class="bi bi-search"></i>

				Search

			</button>

		</form>

		<!-- TABLE -->

		<div class="table-wrapper">

			<table class="custom-table">

				<thead>

					<tr>

						<th>ID</th>
						<th>Leave Type</th>
						<th>Action</th>

					</tr>

				</thead>

				<tbody>

				<%
				while(rs.next()){
				%>

				<tr>

					<td>
						#<%=rs.getInt("id")%>
					</td>

					<td>

						<span class="leave-badge">

							<%=rs.getString("type")%>

						</span>

					</td>

					<td>

						<a
						href="leaveTypes.jsp?delete=<%=rs.getInt("id")%>"
						class="btn-delete"
						onclick="return confirm('Delete this leave type?')">

							<i class="bi bi-trash-fill"></i>

							Delete

						</a>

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

		String pageParams =
		"&search=" + search;

		if(currentPage > 1){
		%>

		<a class="page-btn"
		href="leaveTypes.jsp?page=<%=currentPage-1%><%=pageParams%>">

			<i class="bi bi-chevron-left"></i>

		</a>

		<%
		}

		for(int i=1; i<=totalPages; i++){
		%>

		<a class="page-btn <%=currentPage == i ? "active-page" : ""%>"
		href="leaveTypes.jsp?page=<%=i%><%=pageParams%>">

			<%=i%>

		</a>

		<%
		}

		if(currentPage < totalPages){
		%>

		<a class="page-btn"
		href="leaveTypes.jsp?page=<%=currentPage+1%><%=pageParams%>">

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