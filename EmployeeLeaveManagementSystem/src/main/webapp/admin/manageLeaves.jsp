<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8" import="java.sql.*,util.DBConnection"%>

<%
String status = request.getParameter("status");

if(status == null){
	status = "All";
}

String search = request.getParameter("search");

if(search == null){
	search = "";
}

int currentPage = 1;
int recordsPerPage = 5;

if(request.getParameter("page") != null){
	currentPage = Integer.parseInt(request.getParameter("page"));
}

int start = (currentPage - 1) * recordsPerPage;

Connection con = DBConnection.getConnection();

/* COUNTS */

int pendingCount = 0;
int approvedCount = 0;
int rejectedCount = 0;
int totalCount = 0;

PreparedStatement countPs = con.prepareStatement(

"SELECT " +
"SUM(CASE WHEN status='Pending' THEN 1 ELSE 0 END) AS pending_count, " +
"SUM(CASE WHEN status='Approved' THEN 1 ELSE 0 END) AS approved_count, " +
"SUM(CASE WHEN status='Rejected' THEN 1 ELSE 0 END) AS rejected_count, " +
"COUNT(*) AS total_count " +
"FROM leaves"

);

ResultSet countRs = countPs.executeQuery();

if(countRs.next()){

	pendingCount = countRs.getInt("pending_count");

	approvedCount = countRs.getInt("approved_count");

	rejectedCount = countRs.getInt("rejected_count");

	totalCount = countRs.getInt("total_count");
}

/* FILTERED COUNT */

String countQuery =

"SELECT COUNT(*) FROM leaves l " +
"LEFT JOIN users u ON l.user_id=u.id ";

boolean countHasWhere = false;

if(!status.equals("All")){

	countQuery += "WHERE l.status=? ";

	countHasWhere = true;
}

if(!search.trim().equals("")){

	if(countHasWhere){

		countQuery += "AND ";

	}else{

		countQuery += "WHERE ";
	}

	countQuery += "u.name LIKE ? ";
}

PreparedStatement totalPagePs =
con.prepareStatement(countQuery);

int countParam = 1;

if(!status.equals("All")){

	totalPagePs.setString(countParam++, status);
}

if(!search.trim().equals("")){

	totalPagePs.setString(
	countParam++,
	"%" + search + "%"
	);
}

ResultSet totalPageRs =
totalPagePs.executeQuery();

int filteredRecords = 0;

if(totalPageRs.next()){

	filteredRecords =
	totalPageRs.getInt(1);
}

int totalPages =
(int)Math.ceil(
(double)filteredRecords / recordsPerPage
);

/* MAIN QUERY */

String query =

"SELECT l.*,u.name AS emp_name " +
"FROM leaves l " +
"LEFT JOIN users u ON l.user_id=u.id ";

boolean hasWhere = false;

if(!status.equals("All")){

	query += "WHERE l.status=? ";

	hasWhere = true;
}

if(!search.trim().equals("")){

	if(hasWhere){

		query += "AND ";

	}else{

		query += "WHERE ";
	}

	query += "u.name LIKE ? ";
}

query +=
"ORDER BY l.id DESC LIMIT ?,?";

PreparedStatement ps =
con.prepareStatement(query);

int paramIndex = 1;

if(!status.equals("All")){

	ps.setString(paramIndex++, status);
}

if(!search.trim().equals("")){

	ps.setString(
	paramIndex++,
	"%" + search + "%"
	);
}

ps.setInt(paramIndex++, start);

ps.setInt(paramIndex++, recordsPerPage);

ResultSet rs = ps.executeQuery();

String success = request.getParameter("success");

String error = request.getParameter("error");
%>

<!DOCTYPE html>
<html>
<head>

<meta charset="UTF-8">

<title>Manage Leaves</title>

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

/* STATUS CARDS */

.status-grid{
	display:grid;
	grid-template-columns:repeat(auto-fit,minmax(220px,1fr));
	gap:20px;
	margin-bottom:25px;
}

.status-card{
	background:white;
	padding:22px;
	border-radius:20px;
	box-shadow:0 4px 18px rgba(0,0,0,0.06);
	display:flex;
	align-items:center;
	gap:20px;
	transition:0.3s;
}

.status-card:hover{
	transform:translateY(-6px);
	box-shadow:0 14px 30px rgba(91,61,245,0.14);
}

.status-icon{
	width:65px;
	height:65px;
	border-radius:18px;
	display:flex;
	align-items:center;
	justify-content:center;
	font-size:28px;
	color:white;
}

.bg-purple{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
}

.bg-orange{
	background:linear-gradient(135deg,#f59e0b,#d97706);
}

.bg-green{
	background:linear-gradient(135deg,#22c55e,#16a34a);
}

.bg-red{
	background:linear-gradient(135deg,#ef4444,#dc2626);
}

.status-info h3{
	margin:0;
	font-size:30px;
	font-weight:700;
	color:#111827;
}

.status-info p{
	margin:0;
	color:#6b7280;
	font-weight:600;
}

/* CARD */

.card-box{
	background:white;
	padding:28px;
	border-radius:20px;
	box-shadow:0 4px 18px rgba(0,0,0,0.06);
}

/* SEARCH */

.search-box{
	display:flex;
	gap:10px;
	flex-wrap:wrap;
}

.search-box input{
	height:50px;
	border-radius:14px;
	border:1px solid #d1d5db;
	padding:10px 15px;
	width:320px;
}

.search-box input:focus{
	outline:none;
	border-color:#5b3df5;
}

.search-box button{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
	color:white;
	border:none;
	padding:0 22px;
	border-radius:14px;
	font-weight:600;
	transition:0.3s;
}

.search-box button:hover{
	transform:translateY(-3px);
	box-shadow:0 10px 20px rgba(91,61,245,0.25);
}

/* FILTER */

.filter-buttons{
	margin-bottom:20px;
	display:flex;
	gap:10px;
	flex-wrap:wrap;
}

.filter-btn{
	text-decoration:none;
	padding:11px 18px;
	border-radius:14px;
	font-weight:600;
	color:#5b3df5;
	background:#eef2ff;
	transition:0.3s;
}

.filter-btn:hover,
.filter-btn.active-filter{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
	color:white;
	transform:translateY(-3px);
}

/* TABLE */

.table-wrapper{
	border-radius:18px;
	overflow-x:auto;
	box-shadow:0 4px 14px rgba(0,0,0,0.04);
}

.custom-table{
	width:100%;
	min-width:1150px;
	border-collapse:collapse;
	background:white;
	table-layout:fixed;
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
	padding:14px;
	text-align:center;
	border-bottom:1px solid #f1f5f9;
	color:#374151;
	font-size:14px;
	vertical-align:middle;
}

.custom-table tbody tr:hover{
	background:#faf5ff;
}

/* STATUS */

.status-pending,
.status-approved,
.status-rejected{
	padding:8px 16px;
	border-radius:30px;
	font-size:13px;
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

/* ACTION */

.action-btn-group{
	display:flex;
	justify-content:center;
	align-items:center;
	gap:8px;
	flex-wrap:nowrap;
}

.btn-approve,
.btn-reject,
.btn-view,
.btn-disabled{
	min-width:92px;
	text-align:center;
	padding:9px 14px;
	border-radius:10px;
	font-size:14px;
	font-weight:600;
	border:none;
	text-decoration:none;
	display:inline-flex;
	align-items:center;
	justify-content:center;
	gap:6px;
	transition:0.3s;
}

.btn-approve{
	background:#22c55e;
	color:white;
}

.btn-reject{
	background:#ef4444;
	color:white;
}

.btn-view{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
	color:white;
}

.btn-disabled{
	background:#e5e7eb;
	color:#9ca3af;
	cursor:not-allowed;
}

.btn-approve:hover,
.btn-reject:hover,
.btn-view:hover{
	transform:translateY(-2px);
	box-shadow:0 8px 18px rgba(0,0,0,0.15);
	color:white;
}

/* BADGE */

.duration-badge{
	background:#eef2ff;
	color:#4338ca;
	padding:7px 13px;
	border-radius:20px;
	font-size:13px;
	font-weight:600;
	display:inline-block;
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

	.search-box input{
		width:100%;
	}

	.search-box button{
		height:48px;
		width:100%;
	}
}

</style>

</head>

<body>

<%@ include file="sidebar.jsp" %>

<div class="main-content">

<!-- ALERT -->

<% if(success != null){ %>

<div class="alert alert-success alert-dismissible fade show">

	<i class="bi bi-check-circle-fill"></i>

	<%
	if(success.equals("Approved")){
		out.print("Leave approved successfully!");
	}else if(success.equals("Rejected")){
		out.print("Leave rejected successfully!");
	}else{
		out.print("Action completed successfully!");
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

		<h2>Manage Leaves</h2>

		<p>Home / Leave Management</p>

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

<div class="status-grid">

	<div class="status-card">

		<div class="status-icon bg-purple">
			<i class="bi bi-calendar-check"></i>
		</div>

		<div class="status-info">
			<h3><%=totalCount%></h3>
			<p>Total Leaves</p>
		</div>

	</div>

	<div class="status-card">

		<div class="status-icon bg-orange">
			<i class="bi bi-hourglass-split"></i>
		</div>

		<div class="status-info">
			<h3><%=pendingCount%></h3>
			<p>Pending Leaves</p>
		</div>

	</div>

	<div class="status-card">

		<div class="status-icon bg-green">
			<i class="bi bi-check-circle-fill"></i>
		</div>

		<div class="status-info">
			<h3><%=approvedCount%></h3>
			<p>Approved Leaves</p>
		</div>

	</div>

	<div class="status-card">

		<div class="status-icon bg-red">
			<i class="bi bi-x-circle-fill"></i>
		</div>

		<div class="status-info">
			<h3><%=rejectedCount%></h3>
			<p>Rejected Leaves</p>
		</div>

	</div>

</div>

<!-- TABLE -->

<div class="card-box">

	<div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-3">

		<h4 class="m-0 fw-bold">

			<i class="bi bi-calendar-check"></i>
			Leave Requests

		</h4>

		<form method="get"
		class="search-box">

			<input type="text"
			name="search"
			value="<%=search%>"
			placeholder="Search Employee Name">

			<input type="hidden"
			name="status"
			value="<%=status%>">

			<button type="submit">

				<i class="bi bi-search"></i>
				Search

			</button>

		</form>

	</div>

	<!-- FILTER -->

	<div class="filter-buttons">

		<a href="manageLeaves.jsp?status=All"
		class="filter-btn <%=status.equals("All") ? "active-filter" : ""%>">
			All
		</a>

		<a href="manageLeaves.jsp?status=Pending"
		class="filter-btn <%=status.equals("Pending") ? "active-filter" : ""%>">
			Pending
		</a>

		<a href="manageLeaves.jsp?status=Approved"
		class="filter-btn <%=status.equals("Approved") ? "active-filter" : ""%>">
			Approved
		</a>

		<a href="manageLeaves.jsp?status=Rejected"
		class="filter-btn <%=status.equals("Rejected") ? "active-filter" : ""%>">
			Rejected
		</a>

	</div>

	<div class="table-wrapper">

		<table class="custom-table">

			<thead>

				<tr>

					<th>Employee</th>
					<th>Leave Type</th>
					<th>Duration</th>
					<th>Status</th>
					<th>Action</th>

				</tr>

			</thead>

			<tbody>

<%
while(rs.next()){

	java.sql.Date fromDate =
	rs.getDate("from_date");

	java.sql.Date toDate =
	rs.getDate("to_date");

	long diff =
	toDate.getTime() - fromDate.getTime();

	long days =
	(diff / (1000 * 60 * 60 * 24)) + 1;

	String leaveStatus =
	rs.getString("status");
%>

<tr>

	<td>
		<%=rs.getString("emp_name")%>
	</td>

	<td>

		<span class="duration-badge">

			<%=rs.getString("leave_type")%>

		</span>

	</td>

	<td>

		<div>
			<%=fromDate%> to <%=toDate%>
		</div>

		<div class="duration-badge mt-1">
			<%=days%> Day(s)
		</div>

	</td>

	<td>

<%
if(leaveStatus.equalsIgnoreCase("Pending")){
%>

<span class="status-pending">
	Pending
</span>

<%
}else if(leaveStatus.equalsIgnoreCase("Approved")){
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

	<td>

		<div class="action-btn-group">

<%
if(leaveStatus.equalsIgnoreCase("Pending")){
%>

<a href="../UpdateLeaveServlet?id=<%=rs.getInt("id")%>&status=Approved"
class="btn-approve">

	<i class="bi bi-check-lg"></i>
	Approve

</a>

<a href="../UpdateLeaveServlet?id=<%=rs.getInt("id")%>&status=Rejected"
class="btn-reject">

	<i class="bi bi-x-lg"></i>
	Reject

</a>

<%
}else{
%>

<button class="btn-disabled" disabled>

	<i class="bi bi-check-lg"></i>
	Approve

</button>

<button class="btn-disabled" disabled>

	<i class="bi bi-x-lg"></i>
	Reject

</button>

<%
}
%>

<a href="leaveDetails.jsp?id=<%=rs.getInt("id")%>"
class="btn-view">

	<i class="bi bi-eye-fill"></i>
	View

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
String queryParams =
"&status=" + status +
"&search=" + search;

if(currentPage > 1){
%>

<a class="page-btn"
href="manageLeaves.jsp?page=<%=currentPage-1%><%=queryParams%>">

	<i class="bi bi-chevron-left"></i>

</a>

<%
}

for(int i=1; i<=totalPages; i++){
%>

<a class="page-btn <%=currentPage == i ? "active-page" : ""%>"
href="manageLeaves.jsp?page=<%=i%><%=queryParams%>">

	<%=i%>

</a>

<%
}

if(currentPage < totalPages){
%>

<a class="page-btn"
href="manageLeaves.jsp?page=<%=currentPage+1%><%=queryParams%>">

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