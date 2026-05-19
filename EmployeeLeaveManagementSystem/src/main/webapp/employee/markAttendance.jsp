<%@ page language="java"
contentType="text/html; charset=UTF-8"
pageEncoding="UTF-8"
import="java.sql.*,java.time.*,java.time.format.TextStyle,java.util.Locale,util.DBConnection"%>

<%
Integer userIdObj =
(Integer)session.getAttribute("user_id");

if(userIdObj == null){

	response.sendRedirect("../login.jsp");
	return;
}

int userId = userIdObj;

Connection con =
DBConnection.getConnection();

/* EMPLOYEE INFO */

PreparedStatement userPs =
con.prepareStatement(

"SELECT u.name,d.name AS dept_name " +
"FROM users u " +
"LEFT JOIN departments d " +
"ON u.department_id=d.id " +
"WHERE u.id=?"

);

userPs.setInt(1,userId);

ResultSet userRs =
userPs.executeQuery();

String employeeName = "";
String departmentName = "";

if(userRs.next()){

	employeeName =
	userRs.getString("name");

	departmentName =
	userRs.getString("dept_name");
}

/* TODAY ATTENDANCE */

LocalDate today =
LocalDate.now();

PreparedStatement todayPs =
con.prepareStatement(

"SELECT * FROM attendance " +
"WHERE user_id=? AND attendance_date=?"

);

todayPs.setInt(1,userId);

todayPs.setDate(
2,
java.sql.Date.valueOf(today)
);

ResultSet todayRs =
todayPs.executeQuery();

boolean alreadyMarked =
todayRs.next();

/* TOTAL PRESENT */

PreparedStatement presentPs =
con.prepareStatement(

"SELECT COUNT(*) FROM attendance " +
"WHERE user_id=? AND status='Present'"

);

presentPs.setInt(1,userId);

ResultSet presentRs =
presentPs.executeQuery();

int totalPresent = 0;

if(presentRs.next()){

	totalPresent =
	presentRs.getInt(1);
}

/* TOTAL ABSENT */

PreparedStatement absentPs =
con.prepareStatement(

"SELECT COUNT(*) FROM attendance " +
"WHERE user_id=? AND status='Absent'"

);

absentPs.setInt(1,userId);

ResultSet absentRs =
absentPs.executeQuery();

int totalAbsent = 0;

if(absentRs.next()){

	totalAbsent =
	absentRs.getInt(1);
}

/* ATTENDANCE PERCENTAGE */

int totalAttendance =
totalPresent + totalAbsent;

int attendancePercent = 0;

if(totalAttendance > 0){

	attendancePercent =
	(totalPresent * 100) /
	totalAttendance;
}

/* CURRENT MONTH */

YearMonth currentMonth =
YearMonth.now();

LocalDate firstDay =
currentMonth.atDay(1);

int daysInMonth =
currentMonth.lengthOfMonth();

int firstDayOfWeek =
firstDay.getDayOfWeek().getValue();

String monthName =
currentMonth.getMonth()
.getDisplayName(
TextStyle.FULL,
Locale.ENGLISH
);

String marked =
request.getParameter("marked");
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

/* ALERT */

.alert{
	border-radius:14px;
	box-shadow:0 4px 14px rgba(0,0,0,0.05);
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

.topbar-actions{
	display:flex;
	align-items:center;
	gap:12px;
	flex-wrap:wrap;
}

.user-btn{
	background:linear-gradient(135deg,#7c3aed,#9333ea);
	color:white;
	padding:14px 24px;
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
	border-radius:28px;
	padding:36px;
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
	margin-bottom:24px;
}

.card-box{
	background:white;
	border-radius:22px;
	padding:22px;
	height:160px;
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
	width:54px;
	height:54px;
	border-radius:16px;
	display:flex;
	align-items:center;
	justify-content:center;
	font-size:23px;
	color:white;
	margin-bottom:12px;
}

.green{
	background:linear-gradient(135deg,#22c55e,#16a34a);
}

.red{
	background:linear-gradient(135deg,#ef4444,#dc2626);
}

.purple{
	background:linear-gradient(135deg,#7c3aed,#9333ea);
}

.card-box h3{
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

/* ATTENDANCE BOX */

.attendance-box{
	background:white;
	border-radius:22px;
	padding:24px;
	height:100%;
	box-shadow:0 4px 16px rgba(0,0,0,0.05);
	transition:0.35s;
}

.attendance-box:hover{
	transform:translateY(-6px);
	box-shadow:0 16px 30px rgba(124,58,237,0.14);
}

.attendance-box h3{
	font-weight:700;
	color:#111827;
}

.mark-btn{
	background:linear-gradient(135deg,#22c55e,#16a34a);
	border:none;
	color:white;
	padding:13px 22px;
	border-radius:14px;
	font-weight:600;
	font-size:15px;
	transition:0.3s;
	width:100%;
}

.mark-btn:hover{
	transform:translateY(-3px);
	box-shadow:0 10px 20px rgba(34,197,94,0.25);
}

/* CALENDAR */

.calendar-box{
	background:white;
	border-radius:22px;
	padding:22px;
	box-shadow:0 4px 16px rgba(0,0,0,0.05);
	transition:0.35s;
}

.calendar-box:hover{
	transform:translateY(-6px);
	box-shadow:0 16px 30px rgba(124,58,237,0.14);
}

.calendar-box h3{
	font-weight:700;
	color:#111827;
}

.calendar-grid{
	display:grid;
	grid-template-columns:repeat(7,1fr);
	gap:8px;
	margin-top:18px;
}

.day-name{
	text-align:center;
	font-weight:700;
	color:#6b7280;
	padding:8px;
	font-size:13px;
}

.day{
	height:46px;
	border-radius:14px;
	display:flex;
	align-items:center;
	justify-content:center;
	font-weight:600;
	font-size:15px;
	background:#f8fafc;
	transition:0.3s;
}

.day:hover{
	transform:scale(1.08);
}

.present-day{
	background:linear-gradient(135deg,#22c55e,#16a34a);
	color:white;
}

.today-day{
	background:linear-gradient(135deg,#7c3aed,#9333ea);
	color:white;
}

.empty{
	background:transparent;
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

	.topbar-actions{
		justify-content:center;
	}

	.welcome-box{
		padding:28px;
	}

	.day{
		height:40px;
		font-size:13px;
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

	<a href="dashboard.jsp">

		<i class="bi bi-speedometer2"></i>
		Dashboard

	</a>

	<a href="markAttendance.jsp"
	class="active-menu">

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

<%
if(marked != null){
%>

<div class="alert alert-success alert-dismissible fade show">

	<i class="bi bi-check-circle-fill"></i>
	Attendance Marked Successfully

	<button type="button"
	class="btn-close"
	data-bs-dismiss="alert"></button>

</div>

<%
}
%>

<!-- TOPBAR -->

<div class="topbar">

	<div>

		<h1>
			Attendance Panel
		</h1>

		<p>
			Track your monthly attendance
		</p>

	</div>

	<div class="topbar-actions">

		<div class="user-btn">

			<i class="bi bi-person-circle"></i>
			<%=employeeName%>

		</div>

		<a href="dashboard.jsp"
		class="back-btn">

			<i class="bi bi-arrow-left"></i>
			Back

		</a>

	</div>

</div>

<!-- WELCOME -->

<div class="welcome-box">

	<h1>
		Attendance Overview 📅
	</h1>

	<p style="font-size:19px;margin:0;">

		Department :
		<b><%=departmentName == null ? "Not Assigned" : departmentName%></b>

	</p>

</div>

<!-- CARDS -->

<div class="dashboard-cards">

	<div class="card-box">

		<div class="icon-box green">
			<i class="bi bi-check2-circle"></i>
		</div>

		<h3><%=totalPresent%></h3>

		<p>Total Present</p>

	</div>

	<div class="card-box">

		<div class="icon-box red">
			<i class="bi bi-x-circle"></i>
		</div>

		<h3><%=totalAbsent%></h3>

		<p>Total Absent</p>

	</div>

	<div class="card-box">

		<div class="icon-box purple">
			<i class="bi bi-percent"></i>
		</div>

		<h3><%=attendancePercent%>%</h3>

		<p>Attendance Percentage</p>

		<div class="progress mt-3"
		style="height:10px;border-radius:20px;">

			<div class="progress-bar"
			role="progressbar"
			style="
			width:<%=attendancePercent%>%;
			background:linear-gradient(135deg,#7c3aed,#9333ea);
			border-radius:20px;
			">
			</div>

		</div>

	</div>

</div>

<!-- ATTENDANCE + CALENDAR -->

<div class="row mt-4 g-4">

	<!-- LEFT -->

	<div class="col-lg-4">

		<div class="attendance-box">

			<h3>

				<i class="bi bi-check-circle-fill"></i>
				Today's Attendance

			</h3>

			<p style="color:#6b7280;margin-top:12px;">

				Mark your attendance for today.

			</p>

			<div style="margin-top:35px;">

<%
if(!alreadyMarked){
%>

<form
action="<%=request.getContextPath()%>/MarkAttendanceServlet"
method="post">

<button class="mark-btn">

	<i class="bi bi-check-lg"></i>
	Mark Present

</button>

</form>

<%
}else{
%>

<button class="mark-btn"
disabled>

	<i class="bi bi-check2-all"></i>
	Attendance Already Marked

</button>

<div class="alert alert-success mt-4">

	<i class="bi bi-check-circle-fill"></i>
	Today's attendance already marked

</div>

<%
}
%>

			</div>

		</div>

	</div>

	<!-- RIGHT -->

	<div class="col-lg-8">

		<div class="calendar-box">

			<div class="d-flex justify-content-between align-items-center flex-wrap gap-2">

				<h3>

					<i class="bi bi-calendar3"></i>
					<%=monthName%> Calendar

				</h3>

				<span class="badge bg-primary">

					Present :
					<%=totalPresent%>

				</span>

			</div>

			<div class="calendar-grid">

				<div class="day-name">Mon</div>
				<div class="day-name">Tue</div>
				<div class="day-name">Wed</div>
				<div class="day-name">Thu</div>
				<div class="day-name">Fri</div>
				<div class="day-name">Sat</div>
				<div class="day-name">Sun</div>

<%
for(int i=1;i<firstDayOfWeek;i++){
%>

<div class="day empty"></div>

<%
}

for(int d=1; d<=daysInMonth; d++){

	LocalDate currentDate =
	LocalDate.of(
	today.getYear(),
	today.getMonth(),
	d
	);

	PreparedStatement calPs =
	con.prepareStatement(

	"SELECT * FROM attendance " +
	"WHERE user_id=? " +
	"AND attendance_date=?"

	);

	calPs.setInt(1,userId);

	calPs.setDate(
	2,
	java.sql.Date.valueOf(currentDate)
	);

	ResultSet calRs =
	calPs.executeQuery();

	boolean present =
	calRs.next();

	String cssClass = "day";

	if(currentDate.equals(today)){

		cssClass += " today-day";
	}

	else if(present){

		cssClass += " present-day";
	}
%>

<div class="<%=cssClass%>">

	<%=d%>

</div>

<%
}
%>

			</div>

		</div>

	</div>

</div>

</div>

<script
src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js">
</script>

</body>
</html>