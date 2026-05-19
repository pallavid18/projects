<%@ page language="java" contentType="text/html; charset=UTF-8"
pageEncoding="UTF-8"%>

<%
String uri = request.getRequestURI();
%>

<style>

.sidebar{
	width:250px;
	height:100vh;
	position:fixed;
	left:0;
	top:0;
	background:linear-gradient(180deg,#1e293b,#0f172a);
	padding-top:20px;
	overflow-y:auto;
	z-index:1000;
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
	box-shadow:0 6px 18px rgba(91,61,245,0.35);
}

.sidebar i{
	font-size:18px;
}

@media(max-width:768px){
	.sidebar{
		width:100%;
		height:auto;
		position:relative;
	}
}

</style>

<div class="sidebar">

	<div class="logo">
		<i class="bi bi-person-workspace"></i>
		ELMS
	</div>

	<a href="dashboard.jsp"
	class="<%=uri.contains("dashboard.jsp") ? "active" : ""%>">
		<i class="bi bi-speedometer2"></i>
		Dashboard
	</a>

	<a href="employees.jsp"
	class="<%=uri.contains("employees.jsp") || uri.contains("addEmployee.jsp") || uri.contains("editEmployee.jsp") ? "active" : ""%>">
		<i class="bi bi-people"></i>
		Employee Section
	</a>

	<a href="departments.jsp"
	class="<%=uri.contains("departments.jsp") || uri.contains("editDepartment.jsp") ? "active" : ""%>">
		<i class="bi bi-grid"></i>
		Department Section
	</a>

	<a href="leaveTypes.jsp"
	class="<%=uri.contains("leaveTypes.jsp") ? "active" : ""%>">
		<i class="bi bi-journal-text"></i>
		Leave Types
	</a>

	<a href="manageLeaves.jsp"
	class="<%=uri.contains("manageLeaves.jsp") || uri.contains("leaveDetails.jsp") ? "active" : ""%>">
		<i class="bi bi-calendar-check"></i>
		Manage Leave
	</a>

	<a href="attendance.jsp"
	class="<%=uri.contains("attendance.jsp") ? "active" : ""%>">
		<i class="bi bi-calendar2-check"></i>
		Attendance
	</a>

	<a href="<%=request.getContextPath()%>/LogoutServlet">
		<i class="bi bi-box-arrow-right"></i>
		Logout
	</a>

</div>