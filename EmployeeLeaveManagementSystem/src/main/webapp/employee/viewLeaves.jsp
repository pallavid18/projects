<%@ page language="java" contentType="text/html; charset=UTF-8"
pageEncoding="UTF-8" import="java.sql.*,util.DBConnection"%>

<%
if(session.getAttribute("user_id") == null){
    response.sendRedirect("../login.jsp");
    return;
}

Connection con = DBConnection.getConnection();

int userId = (Integer) session.getAttribute("user_id");

/* EMPLOYEE NAME */

PreparedStatement userPs =
con.prepareStatement("SELECT name FROM users WHERE id=?");

userPs.setInt(1,userId);

ResultSet userRs =
userPs.executeQuery();

String empName = "";

if(userRs.next()){
    empName = userRs.getString("name");
}

/* PAGINATION */

int currentPage = 1;
int recordsPerPage = 5;

if(request.getParameter("page") != null){
    currentPage = Integer.parseInt(request.getParameter("page"));
}

int start = (currentPage - 1) * recordsPerPage;

/* TOTAL RECORDS */

PreparedStatement totalCountPs =
con.prepareStatement(
"SELECT COUNT(*) FROM leaves WHERE user_id=?"
);

totalCountPs.setInt(1,userId);

ResultSet totalCountRs =
totalCountPs.executeQuery();

int totalRecords = 0;

if(totalCountRs.next()){
    totalRecords = totalCountRs.getInt(1);
}

int totalPages =
(int)Math.ceil((double)totalRecords / recordsPerPage);

/* STATS */

int totalLeaves = 0;
int approvedLeaves = 0;
int pendingLeaves = 0;
int rejectedLeaves = 0;

PreparedStatement totalPs =
con.prepareStatement("SELECT COUNT(*) FROM leaves WHERE user_id=?");
totalPs.setInt(1,userId);
ResultSet totalRs = totalPs.executeQuery();
if(totalRs.next()) totalLeaves = totalRs.getInt(1);

PreparedStatement approvedPs =
con.prepareStatement("SELECT COUNT(*) FROM leaves WHERE user_id=? AND status='Approved'");
approvedPs.setInt(1,userId);
ResultSet approvedRs = approvedPs.executeQuery();
if(approvedRs.next()) approvedLeaves = approvedRs.getInt(1);

PreparedStatement pendingPs =
con.prepareStatement("SELECT COUNT(*) FROM leaves WHERE user_id=? AND status='Pending'");
pendingPs.setInt(1,userId);
ResultSet pendingRs = pendingPs.executeQuery();
if(pendingRs.next()) pendingLeaves = pendingRs.getInt(1);

PreparedStatement rejectedPs =
con.prepareStatement("SELECT COUNT(*) FROM leaves WHERE user_id=? AND status='Rejected'");
rejectedPs.setInt(1,userId);
ResultSet rejectedRs = rejectedPs.executeQuery();
if(rejectedRs.next()) rejectedLeaves = rejectedRs.getInt(1);
%>

<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>View Leaves</title>

<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css"
rel="stylesheet">

<link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css"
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

.user-btn{
    background:linear-gradient(135deg,#7c3aed,#9333ea);
    color:white;
    padding:14px 24px;
    border-radius:14px;
    font-weight:600;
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
    margin-bottom:8px;
}

/* STATS */

.stats-grid{
    display:grid;
    grid-template-columns:repeat(auto-fit,minmax(210px,1fr));
    gap:18px;
    margin-bottom:28px;
}

.stat-card{
    background:white;
    border-radius:20px;
    padding:22px;
    box-shadow:0 4px 18px rgba(0,0,0,0.05);
    transition:0.3s;
    position:relative;
    overflow:hidden;
}

.stat-card::before{
    content:'';
    position:absolute;
    top:0;
    left:0;
    width:100%;
    height:5px;
    background:linear-gradient(135deg,#7c3aed,#9333ea);
}

.stat-card:hover{
    transform:translateY(-6px);
    box-shadow:0 14px 30px rgba(124,58,237,0.15);
}

.stat-card h5{
    color:#6b7280;
    font-weight:600;
}

.stat-card h2{
    font-size:38px;
    font-weight:700;
    color:#111827;
}

/* SECTION */

.section-card{
    background:white;
    border-radius:24px;
    padding:30px;
    box-shadow:0 4px 18px rgba(0,0,0,0.05);
}

.table-header{
    display:flex;
    justify-content:space-between;
    align-items:center;
    margin-bottom:22px;
    flex-wrap:wrap;
    gap:15px;
}

.back-btn{
    background:#eef2ff;
    color:#5b3df5;
    text-decoration:none;
    padding:12px 20px;
    border-radius:14px;
    font-weight:600;
    transition:0.3s;
}

.back-btn:hover{
    background:#ddd6fe;
    color:#5b3df5;
    transform:translateY(-3px);
}

/* TABLE */

.table-wrapper{
    border-radius:18px;
    overflow:hidden;
    box-shadow:0 4px 14px rgba(0,0,0,0.04);
}

.custom-table{
    width:100%;
    border-collapse:collapse;
}

.custom-table thead{
    background:linear-gradient(135deg,#7c3aed,#9333ea);
}

.custom-table th{
    padding:16px;
    color:white;
    font-weight:600;
    text-align:center;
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

.status-approved,
.status-rejected,
.status-pending{
    padding:8px 16px;
    border-radius:30px;
    font-size:13px;
    font-weight:700;
    display:inline-block;
}

.status-approved{
    background:#dcfce7;
    color:#166534;
}

.status-rejected{
    background:#fee2e2;
    color:#991b1b;
}

.status-pending{
    background:#fef3c7;
    color:#92400e;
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
    color:#7c3aed;
    transform:translateY(-3px);
}

.active-page{
    background:linear-gradient(135deg,#7c3aed,#9333ea);
    color:white !important;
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

    <a href="markAttendance.jsp">
        <i class="bi bi-calendar-check"></i>
        Attendance
    </a>

    <a href="viewLeaves.jsp" class="active-menu">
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

    <div class="topbar">

        <div>
            <h1>My Leaves</h1>
            <p>Home / View Leaves</p>
        </div>

        <div class="user-btn">
            <i class="bi bi-person-circle"></i>
            <%=empName%>
        </div>

    </div>

    <div class="welcome-box">

        <h1>Leave History 📄</h1>

        <p style="font-size:18px;margin:0;">
            Track all your leave applications and approval status.
        </p>

    </div>

    <div class="stats-grid">

        <div class="stat-card">
            <h5>Total Leaves</h5>
            <h2><%=totalLeaves%></h2>
        </div>

        <div class="stat-card">
            <h5>Approved</h5>
            <h2><%=approvedLeaves%></h2>
        </div>

        <div class="stat-card">
            <h5>Pending</h5>
            <h2><%=pendingLeaves%></h2>
        </div>

        <div class="stat-card">
            <h5>Rejected</h5>
            <h2><%=rejectedLeaves%></h2>
        </div>

    </div>

    <div class="section-card">

        <div class="table-header">

            <div>
                <h4 class="fw-bold m-0">
                    <i class="bi bi-calendar-check"></i>
                    Leave Applications
                </h4>
                <p style="color:#6b7280;margin-top:6px;">
                    Showing 5 records per page
                </p>
            </div>

            <a href="dashboard.jsp" class="back-btn">
                <i class="bi bi-arrow-left"></i>
                Back
            </a>

        </div>

        <div class="table-wrapper">

            <table class="custom-table">

                <thead>
                    <tr>
                        <th>Leave Type</th>
                        <th>From Date</th>
                        <th>To Date</th>
                        <th>Status</th>
                    </tr>
                </thead>

                <tbody>

                <%
                PreparedStatement ps =
                con.prepareStatement(
                "SELECT * FROM leaves " +
                "WHERE user_id=? " +
                "ORDER BY id DESC " +
                "LIMIT ?,?"
                );

                ps.setInt(1,userId);
                ps.setInt(2,start);
                ps.setInt(3,recordsPerPage);

                ResultSet rs =
                ps.executeQuery();

                while(rs.next()){
                    String leaveStatus = rs.getString("status");
                %>

                    <tr>

                        <td><%=rs.getString("leave_type")%></td>

                        <td><%=rs.getDate("from_date")%></td>

                        <td><%=rs.getDate("to_date")%></td>

                        <td>

                        <%
                        if(leaveStatus.equalsIgnoreCase("Approved")){
                        %>

                            <span class="status-approved">Approved</span>

                        <%
                        }else if(leaveStatus.equalsIgnoreCase("Rejected")){
                        %>

                            <span class="status-rejected">Rejected</span>

                        <%
                        }else{
                        %>

                            <span class="status-pending">Pending</span>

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

        <div class="pagination-box">

        <%
        if(currentPage > 1){
        %>

            <a class="page-btn"
            href="viewLeaves.jsp?page=<%=currentPage-1%>">
                <i class="bi bi-chevron-left"></i>
            </a>

        <%
        }

        for(int i=1; i<=totalPages; i++){
        %>

            <a class="page-btn <%=currentPage == i ? "active-page" : ""%>"
            href="viewLeaves.jsp?page=<%=i%>">
                <%=i%>
            </a>

        <%
        }

        if(currentPage < totalPages){
        %>

            <a class="page-btn"
            href="viewLeaves.jsp?page=<%=currentPage+1%>">
                <i class="bi bi-chevron-right"></i>
            </a>

        <%
        }
        %>

        </div>

    </div>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>