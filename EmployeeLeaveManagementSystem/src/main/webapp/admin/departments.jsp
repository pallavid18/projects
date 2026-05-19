<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8" import="java.sql.*,util.DBConnection"%>

<%
String success = request.getParameter("success");
String error = request.getParameter("error");

Connection con = DBConnection.getConnection();

/* PAGINATION */

int currentPage = 1;
int recordsPerPage = 5;

if(request.getParameter("page") != null){
	currentPage = Integer.parseInt(request.getParameter("page"));
}

int start = (currentPage - 1) * recordsPerPage;

/* TOTAL DEPARTMENTS */

PreparedStatement countPs =
con.prepareStatement("SELECT COUNT(*) FROM departments");

ResultSet countRs =
countPs.executeQuery();

int totalDepartments = 0;

if(countRs.next()){
	totalDepartments = countRs.getInt(1);
}

int totalPages =
(int)Math.ceil((double)totalDepartments / recordsPerPage);

/* DEPARTMENT LIST */

PreparedStatement ps =
con.prepareStatement(
"SELECT * FROM departments " +
"ORDER BY id DESC " +
"LIMIT ?,?"
);

ps.setInt(1,start);
ps.setInt(2,recordsPerPage);

ResultSet rs =
ps.executeQuery();

int count = start + 1;
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Departments</title>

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

.card-box{
	background:white;
	padding:28px;
	border-radius:20px;
	box-shadow:0 4px 18px rgba(0,0,0,0.06);
	transition:0.3s;
}

.card-box:hover{
	box-shadow:0 14px 30px rgba(91,61,245,0.12);
}

.btn-purple{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
	color:white;
	border:none;
	padding:11px 18px;
	border-radius:14px;
	font-weight:600;
	transition:0.3s;
	text-decoration:none;
}

.btn-purple:hover{
	color:white;
	transform:translateY(-3px);
	box-shadow:0 10px 20px rgba(91,61,245,0.25);
}

.btn-edit{
	background:#f59e0b;
	color:white;
	padding:9px 15px;
	border-radius:10px;
	text-decoration:none;
	font-size:14px;
	font-weight:600;
	border:none;
	transition:0.3s;
}

.btn-delete{
	background:#ef4444;
	color:white;
	padding:9px 15px;
	border-radius:10px;
	text-decoration:none;
	font-size:14px;
	font-weight:600;
	border:none;
	transition:0.3s;
}

.btn-edit:hover,
.btn-delete:hover{
	color:white;
	transform:translateY(-2px);
}

.custom-table-wrapper{
	border-radius:18px;
	overflow-x:auto;
	box-shadow:0 4px 14px rgba(0,0,0,0.04);
}

.custom-table{
	width:100%;
	min-width:750px;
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
	vertical-align:middle;
}

.custom-table tbody tr:hover{
	background:#faf5ff;
}

.action-buttons{
	display:flex;
	gap:10px;
	justify-content:center;
	flex-wrap:nowrap;
}

.modal-content{
	border:none;
	border-radius:20px;
	padding:10px;
}

.modal-header{
	border:none;
}

.modal-title{
	font-weight:700;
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

	.action-buttons{
		flex-direction:column;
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
	Department added successfully!
	<%
	}else if(success.equals("update")){
	%>
	Department updated successfully!
	<%
	}else if(success.equals("delete")){
	%>
	Department deleted successfully!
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
	Something went wrong. Please try again.

	<button type="button"
	class="btn-close"
	data-bs-dismiss="alert"></button>

</div>

<% } %>

	<!-- TOPBAR -->

	<div class="topbar">

		<div>
			<h2>Departments</h2>
			<p>Home / Department Section</p>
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
			Total Departments :
			<%=totalDepartments%>
		</h3>

		<p class="mb-0">
			Manage all organization departments professionally.
		</p>

	</div>

	<!-- TABLE CARD -->

	<div class="card-box">

		<div class="d-flex justify-content-between align-items-center mb-4 flex-wrap gap-3">

			<h4 class="m-0 fw-bold">
				<i class="bi bi-grid-fill"></i>
				Department List
			</h4>

			<button class="btn btn-purple"
			data-bs-toggle="modal"
			data-bs-target="#addDepartmentModal">

				<i class="bi bi-plus-circle"></i>
				Add Department

			</button>

		</div>

		<div class="custom-table-wrapper">

			<table class="custom-table">

				<thead>

					<tr>
						<th>S.N</th>
						<th>Department Name</th>
						<th width="220">Action</th>
					</tr>

				</thead>

				<tbody>

				<%
				while(rs.next()){
				%>

				<tr>

					<td>
						<%= count++ %>
					</td>

					<td>
						<%= rs.getString("name") %>
					</td>

					<td>

						<div class="action-buttons">

							<button
							class="btn-edit"
							data-bs-toggle="modal"
							data-bs-target="#editModal<%=rs.getInt("id")%>">

								<i class="bi bi-pencil-square"></i>
								Edit

							</button>

							<a
							href="<%=request.getContextPath()%>/DeleteDepartmentServlet?id=<%=rs.getInt("id")%>"
							class="btn-delete"
							onclick="return confirm('Are you sure you want to delete this department?')">

								<i class="bi bi-trash-fill"></i>
								Delete

							</a>

						</div>

					</td>

				</tr>

				<!-- EDIT MODAL -->

				<div class="modal fade"
				id="editModal<%=rs.getInt("id")%>"
				tabindex="-1">

					<div class="modal-dialog">

						<div class="modal-content">

							<div class="modal-header">

								<h5 class="modal-title">
									Edit Department
								</h5>

								<button type="button"
								class="btn-close"
								data-bs-dismiss="modal"></button>

							</div>

							<div class="modal-body">

								<form
								action="<%=request.getContextPath()%>/UpdateDepartmentServlet"
								method="post">

									<input type="hidden"
									name="id"
									value="<%=rs.getInt("id")%>">

									<div class="mb-3">

										<label class="form-label">
											Department Name
										</label>

										<input
										type="text"
										name="department_name"
										class="form-control"
										value="<%=rs.getString("name")%>"
										required>

									</div>

									<button
									type="submit"
									class="btn btn-purple w-100">

										Update Department

									</button>

								</form>

							</div>

						</div>

					</div>

				</div>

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
		href="departments.jsp?page=<%=currentPage-1%>">

			<i class="bi bi-chevron-left"></i>

		</a>

		<%
		}

		for(int i=1; i<=totalPages; i++){
		%>

		<a class="page-btn <%=currentPage == i ? "active-page" : ""%>"
		href="departments.jsp?page=<%=i%>">

			<%=i%>

		</a>

		<%
		}

		if(currentPage < totalPages){
		%>

		<a class="page-btn"
		href="departments.jsp?page=<%=currentPage+1%>">

			<i class="bi bi-chevron-right"></i>

		</a>

		<%
		}
		%>

		</div>

	</div>

</div>

<!-- ADD MODAL -->

<div class="modal fade"
id="addDepartmentModal"
tabindex="-1">

	<div class="modal-dialog">

		<div class="modal-content">

			<div class="modal-header">

				<h5 class="modal-title">
					Add Department
				</h5>

				<button type="button"
				class="btn-close"
				data-bs-dismiss="modal"></button>

			</div>

			<div class="modal-body">

				<form action="<%=request.getContextPath()%>/AddDepartmentServlet"
				method="post">

					<div class="mb-3">

						<label class="form-label">
							Department Name
						</label>

						<input
						type="text"
						name="department_name"
						class="form-control"
						placeholder="Enter Department Name"
						required>

					</div>

					<button
					type="submit"
					class="btn btn-purple w-100">

						Add Department

					</button>

				</form>

			</div>

		</div>

	</div>

</div>

<script
src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js">
</script>

</body>
</html>