<%@ page language="java"
contentType="text/html; charset=UTF-8"
pageEncoding="UTF-8"
import="java.sql.*,java.time.*,util.DBConnection"%>

<%
Connection con = DBConnection.getConnection();

LocalDate today = LocalDate.now();

String search = request.getParameter("search");

if(search == null){
	search = "";
}

String filter = request.getParameter("filter");

if(filter == null){
	filter = "All";
}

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

/* TOTAL PRESENT */

PreparedStatement presentPs =
con.prepareStatement(
"SELECT COUNT(*) FROM attendance " +
"WHERE attendance_date=? " +
"AND status='Present'"
);

presentPs.setDate(
1,
java.sql.Date.valueOf(today)
);

ResultSet presentRs =
presentPs.executeQuery();

int totalPresent = 0;

if(presentRs.next()){
	totalPresent = presentRs.getInt(1);
}

/* TOTAL EMPLOYEE */

PreparedStatement empPs =
con.prepareStatement(
"SELECT COUNT(*) FROM users WHERE role='employee'"
);

ResultSet empRs =
empPs.executeQuery();

int totalEmployee = 0;

if(empRs.next()){
	totalEmployee = empRs.getInt(1);
}

/* ABSENT */

int totalAbsent =
totalEmployee - totalPresent;

/* PERCENT */

int attendancePercent = 0;

if(totalEmployee > 0){

	attendancePercent =
	(totalPresent * 100) / totalEmployee;
}

/* COUNT QUERY */

String countQuery =
"SELECT COUNT(*) " +
"FROM users u " +
"LEFT JOIN departments d ON u.department_id=d.id " +
"LEFT JOIN attendance a ON u.id=a.user_id AND a.attendance_date=? " +
"WHERE u.role='employee' ";

if(filter.equals("Present")){

	countQuery +=
	"AND a.status='Present' ";

}else if(filter.equals("Absent")){

	countQuery +=
	"AND a.status IS NULL ";
}

if(!search.trim().equals("")){

	countQuery +=
	"AND u.name LIKE ? ";
}

PreparedStatement countPs =
con.prepareStatement(countQuery);

countPs.setDate(
1,
java.sql.Date.valueOf(today)
);

if(!search.trim().equals("")){

	countPs.setString(
	2,
	"%" + search + "%"
	);
}

ResultSet countRs =
countPs.executeQuery();

int totalRecords = 0;

if(countRs.next()){
	totalRecords =
	countRs.getInt(1);
}

int totalPages =
(int)Math.ceil(
(double)totalRecords / recordsPerPage
);

/* TABLE QUERY */

String tableQuery =
"SELECT u.name,d.name AS dept_name,a.attendance_date,a.status " +
"FROM users u " +
"LEFT JOIN departments d ON u.department_id=d.id " +
"LEFT JOIN attendance a ON u.id=a.user_id AND a.attendance_date=? " +
"WHERE u.role='employee' ";

if(filter.equals("Present")){

	tableQuery +=
	"AND a.status='Present' ";

}else if(filter.equals("Absent")){

	tableQuery +=
	"AND a.status IS NULL ";
}

if(!search.trim().equals("")){

	tableQuery +=
	"AND u.name LIKE ? ";
}

tableQuery +=
"ORDER BY u.id DESC LIMIT ?,?";

PreparedStatement tablePs =
con.prepareStatement(tableQuery);

int paramIndex = 1;

tablePs.setDate(
paramIndex++,
java.sql.Date.valueOf(today)
);

if(!search.trim().equals("")){

	tablePs.setString(
	paramIndex++,
	"%" + search + "%"
	);
}

tablePs.setInt(paramIndex++, start);
tablePs.setInt(paramIndex++, recordsPerPage);

ResultSet rs =
tablePs.executeQuery();
%>

<!DOCTYPE html>
<html>
<head>

<meta charset="UTF-8">
<title>Attendance Panel</title>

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
	font-size:32px;
	font-weight:700;
	color:#111827;
	margin:0;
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

/* WELCOME */

.welcome-box{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
	padding:35px;
	border-radius:22px;
	color:white;
	margin-bottom:28px;
	box-shadow:0 10px 30px rgba(91,61,245,0.18);
}

.welcome-box h3{
	font-size:32px;
	font-weight:700;
	margin:0;
}

/* CARDS */

.dashboard-cards{
	display:grid;
	grid-template-columns:repeat(3,minmax(0,1fr));
	gap:18px;
	margin-bottom:28px;
}

.card-link{
	text-decoration:none;
	color:inherit;
}

.card-box{
	background:white;
	border-radius:20px;
	padding:24px;
	box-shadow:0 4px 18px rgba(0,0,0,0.06);
	transition:0.3s;
	min-height:220px;
}

.card-box:hover{
	transform:translateY(-6px);
	box-shadow:0 14px 28px rgba(91,61,245,0.15);
}

.card-icon{
	width:70px;
	height:70px;
	border-radius:18px;
	display:flex;
	align-items:center;
	justify-content:center;
	font-size:28px;
	color:white;
	margin-bottom:18px;
}

.bg1{
	background:linear-gradient(135deg,#22c55e,#16a34a);
}

.bg2{
	background:linear-gradient(135deg,#ef4444,#dc2626);
}

.bg3{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
}

.card-box h4{
	font-size:18px;
	font-weight:600;
	color:#374151;
	margin-bottom:12px;
}

.card-box .count{
	font-size:42px;
	font-weight:700;
	color:#111827;
}

/* TABLE */

.table-section{
	background:white;
	padding:28px;
	border-radius:20px;
	box-shadow:0 4px 18px rgba(0,0,0,0.06);
}

.table-title{
	display:flex;
	justify-content:space-between;
	align-items:center;
	margin-bottom:22px;
	flex-wrap:wrap;
	gap:15px;
}

.table-title h3{
	font-size:24px;
	font-weight:700;
	color:#111827;
	margin:0;
}

.search-box{
	width:300px;
	display:flex;
	gap:10px;
}

.search-box input{
	height:48px;
	border-radius:14px;
	border:1px solid #d1d5db;
	padding-left:16px;
	width:100%;
}

.search-box button{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
	color:white;
	border:none;
	border-radius:14px;
	padding:0 18px;
}

.table-wrapper{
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

.custom-table th{
	padding:16px;
	color:white;
	text-align:center;
	font-weight:600;
}

.custom-table td{
	padding:16px;
	text-align:center;
	border-bottom:1px solid #f1f5f9;
	color:#374151;
}

.custom-table tbody tr:hover{
	background:#faf5ff;
}

/* STATUS */

.status-present{
	background:#dcfce7;
	color:#166534;
	padding:8px 16px;
	border-radius:30px;
	font-size:13px;
	font-weight:700;
}

.status-absent{
	background:#fee2e2;
	color:#991b1b;
	padding:8px 16px;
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
	background:#eef2ff;
	color:#5b3df5;
}

.active-page{
	background:linear-gradient(135deg,#5b3df5,#7c3aed);
	color:white !important;
}

/* RESPONSIVE */

@media(max-width:992px){

	.dashboard-cards{
		grid-template-columns:1fr;
	}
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

	.search-box{
		width:100%;
	}
}

</style>

</head>

<body>

<%@ include file="sidebar.jsp" %>

<div class="main-content">

	<!-- TOPBAR -->

	<div class="topbar">

		<div>

			<h2>Attendance Panel</h2>

			<p>
				Track employee attendance
			</p>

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

	<!-- WELCOME -->

	<div class="welcome-box">

		<h3>
			Employee Attendance Overview 📅
		</h3>

	</div>

	<!-- CARDS -->

	<div class="dashboard-cards">

		<a href="attendance.jsp?filter=Present"
		class="card-link">

			<div class="card-box">

				<div class="card-icon bg1">

					<i class="bi bi-check2-circle"></i>

				</div>

				<h4>Total Present</h4>

				<div class="count">
					<%=totalPresent%>
				</div>

			</div>

		</a>

		<a href="attendance.jsp?filter=Absent"
		class="card-link">

			<div class="card-box">

				<div class="card-icon bg2">

					<i class="bi bi-x-circle"></i>

				</div>

				<h4>Total Absent</h4>

				<div class="count">
					<%=totalAbsent%>
				</div>

			</div>

		</a>

		<a href="attendance.jsp?filter=All"
		class="card-link">

			<div class="card-box">

				<div class="card-icon bg3">

					<i class="bi bi-bar-chart-fill"></i>

				</div>

				<h4>Attendance %</h4>

				<div class="count">
					<%=attendancePercent%>%
				</div>

			</div>

		</a>

	</div>

	<!-- TABLE -->

	<div class="table-section">

		<div class="table-title">

			<h3>
				<%=filter%> Employees
			</h3>

			<form method="get"
			class="search-box">

				<input type="hidden"
				name="filter"
				value="<%=filter%>">

				<input type="text"
				name="search"
				placeholder="Search Employee..."
				value="<%=search%>">

				<button type="submit">

					<i class="bi bi-search"></i>

				</button>

			</form>

		</div>

		<div class="table-wrapper">

			<table class="custom-table">

				<thead>

					<tr>

						<th>Employee</th>
						<th>Department</th>
						<th>Date</th>
						<th>Status</th>

					</tr>

				</thead>

				<tbody>

<%
while(rs.next()){

	String status =
	rs.getString("status");
%>

<tr>

	<td>
		<%=rs.getString("name")%>
	</td>

	<td>
		<%=rs.getString("dept_name") == null ? "Not Assigned" : rs.getString("dept_name")%>
	</td>

	<td>
		<%=today%>
	</td>

	<td>

<%
if(status != null &&
status.equalsIgnoreCase("Present")){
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
href="attendance.jsp?page=<%=currentPage-1%>&filter=<%=filter%>&search=<%=search%>">

	<i class="bi bi-chevron-left"></i>

</a>

<%
}

for(int i=1;i<=totalPages;i++){
%>

<a class="page-btn <%=currentPage == i ? "active-page" : ""%>"
href="attendance.jsp?page=<%=i%>&filter=<%=filter%>&search=<%=search%>">

	<%=i%>

</a>

<%
}

if(currentPage < totalPages){
%>

<a class="page-btn"
href="attendance.jsp?page=<%=currentPage+1%>&filter=<%=filter%>&search=<%=search%>">

	<i class="bi bi-chevron-right"></i>

</a>

<%
}
%>

		</div>

	</div>

</div>

</body>
</html>