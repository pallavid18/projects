<%@ page language="java" contentType="text/html; charset=UTF-8"
pageEncoding="UTF-8"%>

<%
String error = request.getParameter("error");
String logout = request.getParameter("logout");
%>

<!DOCTYPE html>
<html>
<head>

<meta charset="UTF-8">

<title>ELMS Login</title>

<link
href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css"
rel="stylesheet">

<link
href="https://cdn.jsdelivr.net/npm/bootstrap-icons/font/bootstrap-icons.css"
rel="stylesheet">

<style>

:root{
	--primary:#7c3aed;
	--primary-dark:#6d28d9;
	--bg:#f4f7fc;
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
	min-height:100vh;
	display:flex;
	align-items:center;
	justify-content:center;
	background:
	linear-gradient(
	135deg,
	#eef2ff,
	#f5f3ff,
	#ffffff
	);
	position:relative;
	overflow:hidden;
}

/* BACKGROUND */

.bg-shape{
	position:absolute;
	border-radius:50%;
	filter:blur(10px);
	opacity:0.5;
}

.shape1{
	width:420px;
	height:420px;
	background:#c4b5fd;
	top:-120px;
	left:-120px;
}

.shape2{
	width:350px;
	height:350px;
	background:#ddd6fe;
	bottom:-120px;
	right:-120px;
}

.shape3{
	width:220px;
	height:220px;
	background:#a78bfa;
	top:40%;
	left:45%;
	opacity:0.18;
}

/* LOGIN CONTAINER */

.login-container{
	width:100%;
	max-width:460px;
	padding:20px;
	position:relative;
	z-index:10;
}

/* LOGIN CARD */

.login-card{
	background:rgba(255,255,255,0.82);
	backdrop-filter:blur(18px);
	border:1px solid rgba(255,255,255,0.5);
	border-radius:32px;
	padding:42px 36px;
	box-shadow:
	0 20px 50px rgba(124,58,237,0.15);
	animation:fadeIn 0.8s ease;
}

@keyframes fadeIn{

	from{
		transform:translateY(30px);
		opacity:0;
	}

	to{
		transform:translateY(0);
		opacity:1;
	}
}

/* LOGO */

.logo-box{
	width:88px;
	height:88px;
	margin:auto;
	border-radius:24px;
	background:
	linear-gradient(
	135deg,
	#7c3aed,
	#9333ea
	);
	display:flex;
	align-items:center;
	justify-content:center;
	color:white;
	font-size:38px;
	margin-bottom:24px;
	box-shadow:
	0 14px 28px rgba(124,58,237,0.25);
}

/* TITLE */

.login-title{
	text-align:center;
	font-size:34px;
	font-weight:800;
	color:var(--text);
	margin-bottom:10px;
}

.login-subtitle{
	text-align:center;
	color:var(--light);
	font-size:15px;
	margin-bottom:32px;
	line-height:1.6;
}

/* ALERT */

.alert{
	border:none;
	border-radius:16px;
	padding:14px 18px;
	font-size:14px;
	box-shadow:0 8px 18px rgba(0,0,0,0.05);
}

/* INPUTS */

.input-group-custom{
	position:relative;
	margin-bottom:22px;
}

.input-group-custom i{
	position:absolute;
	top:50%;
	left:18px;
	transform:translateY(-50%);
	color:#7c3aed;
	font-size:18px;
	z-index:2;
}

.input-group-custom input{
	width:100%;
	height:58px;
	border:none;
	border-radius:18px;
	padding:0 55px 0 52px;
	background:#f8fafc;
	font-size:15px;
	outline:none;
	transition:0.3s;
	box-shadow:
	inset 0 0 0 1px #e5e7eb;
}

.input-group-custom input:focus{
	background:white;
	box-shadow:
	0 0 0 4px rgba(124,58,237,0.10);
}

/* PASSWORD TOGGLE */

.toggle-password{
	position:absolute;
	right:18px;
	top:50%;
	transform:translateY(-50%);
	cursor:pointer;
	color:#6b7280;
	font-size:18px;
	z-index:2;
}

/* LOGIN BUTTON */

.login-btn{
	width:100%;
	height:58px;
	border:none;
	border-radius:18px;
	background:
	linear-gradient(
	135deg,
	#7c3aed,
	#9333ea
	);
	color:white;
	font-size:16px;
	font-weight:700;
	transition:0.3s;
	box-shadow:
	0 12px 24px rgba(124,58,237,0.22);
}

.login-btn:hover{
	transform:translateY(-3px);
	box-shadow:
	0 18px 30px rgba(124,58,237,0.28);
}

/* EXTRA */

.login-footer{
	text-align:center;
	margin-top:24px;
	color:#6b7280;
	font-size:14px;
}

.brand{
	font-weight:700;
	color:#7c3aed;
}

/* RESPONSIVE */

@media(max-width:500px){

	.login-card{
		padding:34px 24px;
	}

	.login-title{
		font-size:28px;
	}
}

</style>

</head>

<body>

<!-- BACKGROUND -->

<div class="bg-shape shape1"></div>
<div class="bg-shape shape2"></div>
<div class="bg-shape shape3"></div>

<!-- LOGIN -->

<div class="login-container">

	<div class="login-card">

		<div class="logo-box">

			<i class="bi bi-calendar2-check-fill"></i>

		</div>

		<h2 class="login-title">

			ELMS Login

		</h2>

		<p class="login-subtitle">

			Employee Leave Management System<br>

			Smart HRMS Portal for Employees & Admin

		</p>

<% if(error != null){ %>

<div class="alert alert-danger alert-dismissible fade show">

	<i class="bi bi-exclamation-triangle-fill"></i>

	Invalid Email or Password

	<button type="button"
	class="btn-close"
	data-bs-dismiss="alert"></button>

</div>

<% } %>

<% if(logout != null){ %>

<div class="alert alert-success alert-dismissible fade show">

	<i class="bi bi-check-circle-fill"></i>

	Logout Successful

	<button type="button"
	class="btn-close"
	data-bs-dismiss="alert"></button>

</div>

<% } %>

		<form action="LoginServlet"
		method="post">

			<!-- EMAIL -->

			<div class="input-group-custom">

				<i class="bi bi-envelope-fill"></i>

				<input type="email"
				name="email"
				placeholder="Enter your email"
				required>

			</div>

			<!-- PASSWORD -->

			<div class="input-group-custom">

				<i class="bi bi-lock-fill"></i>

				<input type="password"
				name="password"
				id="password"
				placeholder="Enter your password"
				required>

				<span class="toggle-password"
				onclick="togglePassword()">

					<i class="bi bi-eye-fill"
					id="eyeIcon"></i>

				</span>

			</div>

			<!-- BUTTON -->

			<button class="login-btn">

				<i class="bi bi-box-arrow-in-right"></i>

				Login to Dashboard

			</button>

		</form>

		<div class="login-footer">

			© 2026
			<span class="brand">ELMS</span>

			• Smart Leave Management System

		</div>

	</div>

</div>

<script>

function togglePassword(){

	const password =
	document.getElementById("password");

	const eyeIcon =
	document.getElementById("eyeIcon");

	if(password.type === "password"){

		password.type = "text";

		eyeIcon.classList.remove("bi-eye-fill");

		eyeIcon.classList.add("bi-eye-slash-fill");

	}else{

		password.type = "password";

		eyeIcon.classList.remove("bi-eye-slash-fill");

		eyeIcon.classList.add("bi-eye-fill");
	}
}

</script>

<script
src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js">
</script>

</body>
</html>