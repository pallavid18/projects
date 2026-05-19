<!-- ========================= -->
<!-- applyLeave.jsp -->
<!-- ========================= -->

<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8" import="java.sql.*,util.DBConnection"%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>Apply Leave</title>

<link
	href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css"
	rel="stylesheet">

<link
	href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css"
	rel="stylesheet">

<style>
:root {
	--primary: #4f46e5;
	--primary-dark: #4338ca;
	--bg: #f5f7fb;
	--text-dark: #1f2937;
	--text-light: #6b7280;
}

* {
	margin: 0;
	padding: 0;
	box-sizing: border-box;
}

body {
	font-family: 'Inter', 'Segoe UI', sans-serif;
	background: var(--bg);
	overflow-x: hidden;
}

.container-box {
	display: flex;
}

/* ===== SIDEBAR ===== */
.sidebar {
	width: 240px;
	height: 100vh;
	background: linear-gradient(180deg, #1e293b, #334155);
	position: fixed;
	left: 0;
	top: 0;
	padding: 20px;
	transition: 0.3s ease;
	z-index: 1000;
}

.sidebar.active {
	left: 0;
}

.sidebar h2 {
	color: #fff;
	text-align: center;
	margin-bottom: 30px;
}

.sidebar a {
	display: flex;
	align-items: center;
	gap: 10px;
	color: #cbd5f5;
	padding: 12px;
	border-radius: 10px;
	text-decoration: none;
	margin-bottom: 10px;
	transition: 0.3s;
	font-size: 15px;
}

.sidebar a:hover {
	background: rgba(255, 255, 255, 0.1);
	color: #fff;
}

/* ===== MAIN ===== */
.main {
	flex: 1;
	padding: 30px;
	margin-left: 240px;
	min-height: 100vh;
	transition: 0.3s;
}

.main.shift {
	margin-left: 70px;
}

.page-wrapper {
	max-width: 1200px;
	margin: auto;
}

/* ===== TOPBAR ===== */
.topbar {
	background: white;
	padding: 18px 24px;
	border-radius: 18px;
	display: flex;
	justify-content: space-between;
	align-items: center;
	margin-bottom: 30px;
	box-shadow: 0 4px 18px rgba(0, 0, 0, 0.08);
}

.page-title {
	font-size: 30px;
	font-weight: 700;
	color: var(--text-dark);
	margin: 0;
}

.page-subtitle {
	color: var(--text-light);
	margin-top: 5px;
}

.menu-btn {
	background: var(--primary);
	border: none;
	color: white;
	width: 45px;
	height: 45px;
	border-radius: 12px;
	font-size: 20px;
	cursor: pointer;
}

.logout-btn {
	background: var(--primary);
	color: white;
	text-decoration: none;
	padding: 10px 18px;
	border-radius: 10px;
	font-weight: 600;
}

.logout-btn:hover {
	background: var(--primary-dark);
	color: white;
}

/* ===== FORM CARD ===== */
.form-card {
	background: white;
	border-radius: 24px;
	padding: 35px;
	box-shadow: 0 10px 30px rgba(0, 0, 0, 0.08);
}

.form-header {
	text-align: center;
	margin-bottom: 35px;
}

.form-icon {
	width: 75px;
	height: 75px;
	background: linear-gradient(135deg, #4f46e5, #6366f1);
	border-radius: 20px;
	display: flex;
	align-items: center;
	justify-content: center;
	margin: auto auto 18px;
	color: white;
	font-size: 32px;
}

.form-header h2 {
	font-size: 32px;
	font-weight: 700;
	color: var(--text-dark);
}

.form-header p {
	color: var(--text-light);
}

/* ===== INPUTS ===== */
label {
	font-weight: 600;
	margin-bottom: 10px;
	color: var(--text-dark);
	display: block;
}

.form-control {
	border-radius: 14px;
	min-height: 52px;
	border: 1px solid #dbe4ee;
	background: #f8fafc;
	padding: 12px 16px;
	font-size: 15px;
}

.form-control:focus {
	border-color: #4f46e5;
	background: white;
	box-shadow: 0 0 0 4px rgba(79, 70, 229, 0.12) !important;
}

textarea.form-control {
	min-height: 130px;
	resize: none;
}

/* ===== BUTTON ===== */
.submit-btn {
	width: 100%;
	height: 55px;
	border: none;
	border-radius: 14px;
	background: linear-gradient(135deg, #4f46e5, #6366f1);
	color: white;
	font-size: 17px;
	font-weight: 600;
	margin-top: 10px;
}

.submit-btn:hover {
	transform: translateY(-2px);
}

/* ===== MOBILE ===== */
@media ( max-width :768px) {
	.main {
		margin-left: 0;
		padding: 15px;
	}
	.sidebar {
		left: -240px;
	}
	.sidebar.active {
		left: 0;
	}
	.main.shift {
		margin-left: 240px;
	}
}
</style>

</head>

<body>

	<%
	if (session.getAttribute("user_id") == null) {

		response.sendRedirect("../login.jsp");
		return;
	}

	Connection con = DBConnection.getConnection();

	int userId = (Integer) session.getAttribute("user_id");
	PreparedStatement ps = con.prepareStatement(

			"SELECT u.name,d.name AS dept_name " + "FROM users u " + "JOIN departments d " + "ON u.department_id=d.id "
			+ "WHERE u.id=?"

	);

	ps.setInt(1, userId);

	ResultSet rs = ps.executeQuery();

	String empName = "";
	String deptName = "";

	if (rs.next()) {

		empName = rs.getString("name");
		deptName = rs.getString("dept_name");
	}
	%>

	<div class="container-box">

	

		<div class="main">

			<div class="page-wrapper">

				<!-- TOPBAR -->

				<div class="topbar">

					<button onclick="toggleSidebar()" class="menu-btn">
						<i class="bi bi-list"></i>
					</button>

					<div>

						<h3 class="page-title">
							Welcome,
							<%=empName%>
						</h3>

						<div class="page-subtitle">Employee Leave Application
							Dashboard</div>

					</div>

					<a href="<%=request.getContextPath()%>/LogoutServlet"
						class="logout-btn"> Logout </a>

				</div>

				<!-- ERROR ALERT -->

				<%
				String error = request.getParameter("error");

				if (error != null) {
				%>

				<div class="alert alert-danger alert-dismissible fade show">

					<%
					if (error.equals("PastDate")) {
						out.print("From date cannot be past date.");
					}

					else if (error.equals("InvalidDate")) {
						out.print("To date cannot be before from date.");
					}

					else if (error.equals("Duplicate")) {
						out.print("Leave already applied for same dates.");
					}

					else {
						out.print("Something went wrong.");
					}
					%>

					<button type="button" class="btn-close" data-bs-dismiss="alert"></button>

				</div>

				<%
				}
				%>

				<!-- FORM CARD -->

				<div class="form-card">

					<div class="form-header">

						<div class="form-icon">
							<i class="bi bi-calendar-check"></i>
						</div>

						<h2>Apply For Leave</h2>

						<p>Submit your leave request professionally</p>

					</div>

					<form action="<%=request.getContextPath()%>/LeaveServlet"
						method="post">

						<!-- EMPLOYEE -->

						<div class="mb-4">

							<label>Employee Name</label> <input type="text"
								class="form-control" value="<%=empName%>" readonly>

						</div>

						<!-- DEPARTMENT -->

						<div class="mb-4">

							<label>Department</label> <input type="text" class="form-control"
								value="<%=deptName%>" readonly>

						</div>

						<!-- LEAVE TYPE -->

						<div class="mb-4">

							<label>Leave Type</label> <select name="leave_type"
								class="form-control" required>

								<option value="">Select Leave Type</option>

								<%
								Statement st = con.createStatement();

								ResultSet leaveRs = st.executeQuery("SELECT * FROM leave_types");

								while (leaveRs.next()) {
								%>

								<option value="<%=leaveRs.getString("type")%>">

									<%=leaveRs.getString("type")%>

								</option>

								<%
								}
								%>

							</select>

						</div>

						<!-- DATES -->

						<div class="row">

							<div class="col-md-6 mb-4">

								<label>From Date</label> <input type="date" name="from_date"
									class="form-control" required>

							</div>

							<div class="col-md-6 mb-4">

								<label>To Date</label> <input type="date" name="to_date"
									class="form-control" required>

							</div>

						</div>

						<!-- REASON -->

						<div class="mb-4">

							<label>Reason</label>

							<textarea name="reason" class="form-control"
								placeholder="Write leave reason..." required></textarea>

						</div>

						<!-- BUTTON -->

						<button class="submit-btn">

							<i class="bi bi-send-fill"></i> Submit Leave Request

						</button>

					</form>

				</div>

			</div>

		</div>

	</div>

	<script>
		function toggleSidebar() {

			document.querySelector(".sidebar").classList.toggle("active");

		}
	</script>

	<script
		src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>