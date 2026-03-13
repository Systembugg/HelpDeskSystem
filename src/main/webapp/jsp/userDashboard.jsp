<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="model.User, model.Ticket, dao.TicketDAO, java.util.*" %>
<%
    User u = (User) session.getAttribute("user");
    if (u == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    if (!"user".equals(u.getRole())) {
        response.sendRedirect("login.jsp");
        return;
    }

    List<Ticket> tickets = TicketDAO.getTickets(u.getId());

    // Count by status
    int open = 0, inProgress = 0, resolved = 0, closed = 0;
    for (Ticket t : tickets) {
        if ("Open".equals(t.getStatus())) open++;
        else if ("In Progress".equals(t.getStatus())) inProgress++;
        else if ("Resolved".equals(t.getStatus())) resolved++;
        else if ("Closed".equals(t.getStatus())) closed++;
    }

    String success = request.getParameter("success");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>My Dashboard — HelpDesk</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        :root {
            --primary: #4f46e5;
            --primary-dark: #4338ca;
            --primary-light: #eef2ff;
            --success: #22c55e;
            --success-bg: #f0fdf4;
            --warning: #f59e0b;
            --warning-bg: #fffbeb;
            --danger: #ef4444;
            --danger-bg: #fef2f2;
            --info: #3b82f6;
            --info-bg: #eff6ff;
            --text: #1e293b;
            --text-muted: #64748b;
            --border: #e2e8f0;
            --bg: #f8fafc;
            --white: #ffffff;
            --sidebar-bg: #1e1b4b;
            --sidebar-hover: rgba(255,255,255,0.08);
            --sidebar-active: rgba(79,70,229,0.5);
        }

        body {
            font-family: 'Inter', sans-serif;
            background: var(--bg);
            color: var(--text);
            display: flex;
            min-height: 100vh;
        }

        /* ── Sidebar ── */
        .sidebar {
            width: 260px;
            background: var(--sidebar-bg);
            min-height: 100vh;
            display: flex;
            flex-direction: column;
            position: fixed;
            left: 0; top: 0;
            z-index: 100;
            transition: width 0.3s;
        }

        .sidebar-brand {
            padding: 24px 20px;
            display: flex;
            align-items: center;
            gap: 12px;
            border-bottom: 1px solid rgba(255,255,255,0.08);
        }

        .brand-icon {
            width: 40px; height: 40px;
            background: var(--primary);
            border-radius: 10px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 20px;
            flex-shrink: 0;
        }

        .brand-text {
            color: white;
            font-size: 16px;
            font-weight: 700;
            letter-spacing: -0.3px;
        }

        .sidebar-user {
            padding: 20px;
            display: flex;
            align-items: center;
            gap: 12px;
            border-bottom: 1px solid rgba(255,255,255,0.08);
        }

        .user-avatar {
            width: 40px; height: 40px;
            background: linear-gradient(135deg, #4f46e5, #7c3aed);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 16px;
            font-weight: 700;
            color: white;
            flex-shrink: 0;
        }

        .user-info { overflow: hidden; }

        .user-name {
            color: white;
            font-size: 14px;
            font-weight: 600;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }

        .user-role {
            color: rgba(255,255,255,0.5);
            font-size: 12px;
            text-transform: capitalize;
        }

        .sidebar-nav {
            flex: 1;
            padding: 16px 12px;
            display: flex;
            flex-direction: column;
            gap: 4px;
        }

        .nav-label {
            color: rgba(255,255,255,0.3);
            font-size: 11px;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 1px;
            padding: 8px 8px 4px;
        }

        .nav-item {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 11px 12px;
            border-radius: 8px;
            color: rgba(255,255,255,0.7);
            text-decoration: none;
            font-size: 14px;
            font-weight: 500;
            transition: all 0.2s;
            cursor: pointer;
            border: none;
            background: none;
            width: 100%;
            text-align: left;
        }

        .nav-item:hover {
            background: var(--sidebar-hover);
            color: white;
        }

        .nav-item.active {
            background: var(--sidebar-active);
            color: white;
        }

        .nav-icon { font-size: 18px; flex-shrink: 0; }

        .sidebar-footer {
            padding: 16px 12px;
            border-top: 1px solid rgba(255,255,255,0.08);
        }

        /* ── Main Content ── */
        .main {
            margin-left: 260px;
            flex: 1;
            display: flex;
            flex-direction: column;
            min-height: 100vh;
        }

        /* ── Topbar ── */
        .topbar {
            background: var(--white);
            border-bottom: 1px solid var(--border);
            padding: 0 32px;
            height: 64px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            position: sticky;
            top: 0;
            z-index: 50;
        }

        .topbar-title {
            font-size: 18px;
            font-weight: 700;
            color: var(--text);
        }

        .topbar-right {
            display: flex;
            align-items: center;
            gap: 12px;
        }

        .btn {
            padding: 9px 18px;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            border: none;
            font-family: 'Inter', sans-serif;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            transition: all 0.2s;
        }

        .btn-primary {
            background: var(--primary);
            color: white;
        }

        .btn-primary:hover {
            background: var(--primary-dark);
            transform: translateY(-1px);
            box-shadow: 0 4px 12px rgba(79,70,229,0.3);
        }

        .btn-ghost {
            background: transparent;
            color: var(--text-muted);
            border: 1.5px solid var(--border);
        }

        .btn-ghost:hover {
            background: var(--bg);
            color: var(--text);
        }

        /* ── Content Area ── */
        .content {
            padding: 32px;
            flex: 1;
        }

        /* ── Toast ── */
        .toast {
            position: fixed;
            top: 20px;
            right: 20px;
            background: var(--success);
            color: white;
            padding: 14px 20px;
            border-radius: 10px;
            font-size: 14px;
            font-weight: 500;
            box-shadow: 0 8px 24px rgba(34,197,94,0.3);
            z-index: 999;
            display: flex;
            align-items: center;
            gap: 8px;
            animation: slideIn 0.3s ease;
        }

        @keyframes slideIn {
            from { transform: translateX(100px); opacity: 0; }
            to { transform: translateX(0); opacity: 1; }
        }

        /* ── Stats Cards ── */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 20px;
            margin-bottom: 32px;
        }

        .stat-card {
            background: var(--white);
            border-radius: 14px;
            padding: 22px;
            border: 1px solid var(--border);
            display: flex;
            align-items: center;
            gap: 16px;
            transition: all 0.2s;
        }

        .stat-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 24px rgba(0,0,0,0.08);
        }

        .stat-icon {
            width: 52px; height: 52px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
            flex-shrink: 0;
        }

        .stat-info { flex: 1; }

        .stat-value {
            font-size: 28px;
            font-weight: 700;
            color: var(--text);
            line-height: 1;
            margin-bottom: 4px;
        }

        .stat-label {
            font-size: 13px;
            color: var(--text-muted);
            font-weight: 500;
        }

        /* ── Section Header ── */
        .section-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 20px;
        }

        .section-title {
            font-size: 17px;
            font-weight: 700;
            color: var(--text);
        }

        /* ── Search & Filter ── */
        .toolbar {
            display: flex;
            gap: 12px;
            margin-bottom: 16px;
        }

        .search-box {
            position: relative;
            flex: 1;
        }

        .search-icon {
            position: absolute;
            left: 14px;
            top: 50%;
            transform: translateY(-50%);
            font-size: 16px;
            pointer-events: none;
        }

        .search-input {
            width: 100%;
            padding: 10px 14px 10px 42px;
            border: 1.5px solid var(--border);
            border-radius: 8px;
            font-size: 14px;
            font-family: 'Inter', sans-serif;
            outline: none;
            transition: all 0.2s;
            background: var(--white);
        }

        .search-input:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(79,70,229,0.1);
        }

        .filter-select {
            padding: 10px 14px;
            border: 1.5px solid var(--border);
            border-radius: 8px;
            font-size: 14px;
            font-family: 'Inter', sans-serif;
            outline: none;
            background: var(--white);
            color: var(--text);
            cursor: pointer;
            transition: all 0.2s;
        }

        .filter-select:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(79,70,229,0.1);
        }

        /* ── Table ── */
        .table-card {
            background: var(--white);
            border-radius: 14px;
            border: 1px solid var(--border);
            overflow: hidden;
        }

        table {
            width: 100%;
            border-collapse: collapse;
        }

        thead {
            background: var(--bg);
            border-bottom: 1px solid var(--border);
        }

        th {
            padding: 13px 18px;
            text-align: left;
            font-size: 12px;
            font-weight: 600;
            color: var(--text-muted);
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        td {
            padding: 16px 18px;
            font-size: 14px;
            border-bottom: 1px solid var(--border);
            vertical-align: middle;
        }

        tr:last-child td { border-bottom: none; }

        tr:hover td { background: var(--bg); }

        .ticket-title {
            font-weight: 600;
            color: var(--text);
            margin-bottom: 3px;
        }

        .ticket-meta {
            font-size: 12px;
            color: var(--text-muted);
        }

        /* ── Badges ── */
        .badge {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            padding: 4px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }

        .badge-open { background: var(--danger-bg); color: var(--danger); }
        .badge-inprogress { background: var(--warning-bg); color: var(--warning); }
        .badge-resolved { background: var(--success-bg); color: var(--success); }
        .badge-closed { background: #f1f5f9; color: var(--text-muted); }

        .badge-low { background: var(--info-bg); color: var(--info); }
        .badge-medium { background: var(--warning-bg); color: var(--warning); }
        .badge-high { background: #fff7ed; color: #ea580c; }
        .badge-critical { background: var(--danger-bg); color: var(--danger); }

        /* ── Action Buttons ── */
        .action-btn {
            padding: 6px 12px;
            border-radius: 6px;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer;
            border: none;
            font-family: 'Inter', sans-serif;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 4px;
            transition: all 0.2s;
        }

        .action-view {
            background: var(--primary-light);
            color: var(--primary);
        }

        .action-view:hover { background: #ddd6fe; }

        .action-delete {
            background: var(--danger-bg);
            color: var(--danger);
        }

        .action-delete:hover { background: #fecaca; }

        /* ── Empty State ── */
        .empty-state {
            text-align: center;
            padding: 60px 20px;
        }

        .empty-icon { font-size: 48px; margin-bottom: 16px; }

        .empty-title {
            font-size: 18px;
            font-weight: 700;
            color: var(--text);
            margin-bottom: 8px;
        }

        .empty-text {
            font-size: 14px;
            color: var(--text-muted);
            margin-bottom: 24px;
        }
    </style>
</head>
<body>

<!-- ── Sidebar ── -->
<aside class="sidebar">
    <div class="sidebar-brand">
        <div class="brand-icon">🎧</div>
        <span class="brand-text">HelpDesk Pro</span>
    </div>

    <div class="sidebar-user">
        <div class="user-avatar"><%= u.getName().charAt(0) %></div>
        <div class="user-info">
            <div class="user-name"><%= u.getName() %></div>
            <div class="user-role">🟢 <%= u.getRole() %></div>
        </div>
    </div>

    <nav class="sidebar-nav">
        <div class="nav-label">Menu</div>
        <a class="nav-item active" href="userDashboard.jsp">
            <span class="nav-icon">🏠</span> Dashboard
        </a>
        <a class="nav-item" href="raiseTicket.jsp">
            <span class="nav-icon">➕</span> New Ticket
        </a>

        <div class="nav-label" style="margin-top:12px">Account</div>
        <a class="nav-item" href="<%= request.getContextPath() %>/LogoutServlet">
            <span class="nav-icon">🚪</span> Logout
        </a>
    </nav>
</aside>

<!-- ── Main ── -->
<div class="main">

    <!-- Topbar -->
    <div class="topbar">
        <div class="topbar-title">My Dashboard</div>
        <div class="topbar-right">
            <a href="raiseTicket.jsp" class="btn btn-primary">➕ New Ticket</a>
        </div>
    </div>

    <!-- Content -->
    <div class="content">

        <!-- Stats -->
        <div class="stats-grid">
            <div class="stat-card">
                <div class="stat-icon" style="background:#fef2f2;">🔴</div>
                <div class="stat-info">
                    <div class="stat-value"><%= open %></div>
                    <div class="stat-label">Open</div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon" style="background:#fffbeb;">🟡</div>
                <div class="stat-info">
                    <div class="stat-value"><%= inProgress %></div>
                    <div class="stat-label">In Progress</div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon" style="background:#f0fdf4;">🟢</div>
                <div class="stat-info">
                    <div class="stat-value"><%= resolved %></div>
                    <div class="stat-label">Resolved</div>
                </div>
            </div>
            <div class="stat-card">
                <div class="stat-icon" style="background:#f1f5f9;">⚫</div>
                <div class="stat-info">
                    <div class="stat-value"><%= closed %></div>
                    <div class="stat-label">Closed</div>
                </div>
            </div>
        </div>

        <!-- Tickets Table -->
        <div class="section-header">
            <div class="section-title">My Tickets</div>
        </div>

        <!-- Search & Filter -->
        <div class="toolbar">
            <div class="search-box">
                <span class="search-icon">🔍</span>
                <input type="text" class="search-input"
                       placeholder="Search tickets..."
                       onkeyup="filterTable()">
            </div>
            <select class="filter-select" onchange="filterTable()" id="statusFilter">
                <option value="">All Status</option>
                <option>Open</option>
                <option>In Progress</option>
                <option>Resolved</option>
                <option>Closed</option>
            </select>
            <select class="filter-select" onchange="filterTable()" id="priorityFilter">
                <option value="">All Priority</option>
                <option>Low</option>
                <option>Medium</option>
                <option>High</option>
                <option>Critical</option>
            </select>
        </div>

        <div class="table-card">
            <% if (tickets.isEmpty()) { %>
            <div class="empty-state">
                <div class="empty-icon">🎫</div>
                <div class="empty-title">No tickets yet</div>
                <div class="empty-text">Raise your first ticket and we'll get it sorted!</div>
                <a href="raiseTicket.jsp" class="btn btn-primary">➕ Raise a Ticket</a>
            </div>
            <% } else { %>
            <table id="ticketTable">
                <thead>
                    <tr>
                        <th>#ID</th>
                        <th>Ticket</th>
                        <th>Category</th>
                        <th>Priority</th>
                        <th>Status</th>
                        <th>Agent</th>
                        <th>Date</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                <% for (Ticket t : tickets) {
                    String statusClass = "badge-open";
                    if ("In Progress".equals(t.getStatus())) statusClass = "badge-inprogress";
                    else if ("Resolved".equals(t.getStatus())) statusClass = "badge-resolved";
                    else if ("Closed".equals(t.getStatus())) statusClass = "badge-closed";

                    String priorityClass = "badge-low";
                    if ("Medium".equals(t.getPriority())) priorityClass = "badge-medium";
                    else if ("High".equals(t.getPriority())) priorityClass = "badge-high";
                    else if ("Critical".equals(t.getPriority())) priorityClass = "badge-critical";
                %>
                <tr>
                    <td style="color:var(--text-muted);font-weight:600;">#<%= t.getId() %></td>
                    <td>
                        <div class="ticket-title"><%= t.getTitle() %></div>
                        <div class="ticket-meta"><%= t.getDescription().length() > 50 ? t.getDescription().substring(0,50) + "..." : t.getDescription() %></div>
                    </td>
                    <td><%= t.getCategory() %></td>
                    <td><span class="badge <%= priorityClass %>"><%= t.getPriority() %></span></td>
                    <td><span class="badge <%= statusClass %>"><%= t.getStatus() %></span></td>
                    <td style="color:var(--text-muted);">
                        <%= (t.getAgentName() != null && !t.getAgentName().isEmpty()) ? t.getAgentName() : "—" %>
                    </td>
                    <td style="color:var(--text-muted);font-size:13px;">
                        <%= t.getCreatedAt() != null ? t.getCreatedAt().toString().substring(0,10) : "—" %>
                    </td>
                    <td>
                        <div style="display:flex;gap:6px;">
                            <a href="ticketDetail.jsp?id=<%= t.getId() %>" class="action-btn action-view">👁 View</a>
                            <form action="<%= request.getContextPath() %>/DeleteTicketServlet" method="post"
                                  onsubmit="return confirm('Delete this ticket?')">
                                <input type="hidden" name="id" value="<%= t.getId() %>">
                                <button type="submit" class="action-btn action-delete">🗑 Delete</button>
                            </form>
                        </div>
                    </td>
                </tr>
                <% } %>
                </tbody>
            </table>
            <% } %>
        </div>

    </div>
</div>

<!-- Toast -->
<% if ("created".equals(success)) { %>
<div class="toast" id="toast">✅ Ticket created successfully!</div>
<% } else if ("deleted".equals(success)) { %>
<div class="toast" id="toast">🗑️ Ticket deleted.</div>
<% } %>

<script>
    // Auto hide toast
    setTimeout(() => {
        const t = document.getElementById('toast');
        if (t) t.style.display = 'none';
    }, 3000);

    // Search + Filter
    function filterTable() {
        const search = document.querySelector('.search-input').value.toLowerCase();
        const status = document.getElementById('statusFilter').value.toLowerCase();
        const priority = document.getElementById('priorityFilter').value.toLowerCase();
        const rows = document.querySelectorAll('#ticketTable tbody tr');

        rows.forEach(row => {
            const text = row.textContent.toLowerCase();
            const rowStatus = row.cells[4].textContent.trim().toLowerCase();
            const rowPriority = row.cells[3].textContent.trim().toLowerCase();

            const matchSearch = text.includes(search);
            const matchStatus = !status || rowStatus.includes(status);
            const matchPriority = !priority || rowPriority.includes(priority);

            row.style.display = (matchSearch && matchStatus && matchPriority) ? '' : 'none';
        });
    }
</script>

</body>
</html>