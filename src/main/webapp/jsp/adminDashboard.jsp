<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="model.User, model.Ticket, dao.TicketDAO, dao.UserDAO, dao.CategoryDAO, java.util.*" %>
<%
    User u = (User) session.getAttribute("user");
    if (u == null) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }
    if (!"admin".equals(u.getRole())) {
        response.sendRedirect(request.getContextPath() + "/jsp/login.jsp");
        return;
    }

    List<Ticket> tickets = TicketDAO.getAllTickets();
    List<User> agents = UserDAO.getAllAgents();
    List<User> allUsers = UserDAO.getAllUsers();

    int open = TicketDAO.countByStatus("Open");
    int inProgress = TicketDAO.countByStatus("In Progress");
    int resolved = TicketDAO.countByStatus("Resolved");
    int closed = TicketDAO.countByStatus("Closed");
    int total = tickets.size();

    String success = request.getParameter("success");
    String tab = request.getParameter("tab");
    if (tab == null) tab = "tickets";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard — HelpDesk</title>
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
            --sidebar-bg: #0f172a;
            --sidebar-hover: rgba(255,255,255,0.08);
            --sidebar-active: rgba(79,70,229,0.4);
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

        .brand-text { color: white; font-size: 16px; font-weight: 700; }

        .sidebar-user {
            padding: 20px;
            display: flex;
            align-items: center;
            gap: 12px;
            border-bottom: 1px solid rgba(255,255,255,0.08);
        }

        .user-avatar {
            width: 40px; height: 40px;
            background: linear-gradient(135deg, #dc2626, #ef4444);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 16px;
            font-weight: 700;
            color: white;
            flex-shrink: 0;
        }

        .user-name { color: white; font-size: 14px; font-weight: 600; }
        .user-role { color: rgba(255,255,255,0.5); font-size: 12px; }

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

        .nav-item:hover { background: var(--sidebar-hover); color: white; }
        .nav-item.active { background: var(--sidebar-active); color: white; }
        .nav-icon { font-size: 18px; flex-shrink: 0; }

        .nav-badge {
            margin-left: auto;
            background: var(--danger);
            color: white;
            font-size: 11px;
            font-weight: 700;
            padding: 2px 7px;
            border-radius: 20px;
        }

        /* ── Main ── */
        .main {
            margin-left: 260px;
            flex: 1;
            display: flex;
            flex-direction: column;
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

        .topbar-left { display: flex; align-items: center; gap: 12px; }
        .topbar-title { font-size: 18px; font-weight: 700; color: var(--text); }

        .role-chip {
            background: #fee2e2;
            color: #dc2626;
            padding: 4px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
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

        .btn-primary { background: var(--primary); color: white; }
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

        .btn-ghost:hover { background: var(--bg); color: var(--text); }

        .btn-danger { background: var(--danger); color: white; }
        .btn-danger:hover { background: #dc2626; }

        .btn-success { background: var(--success); color: white; }
        .btn-success:hover { background: #16a34a; }

        /* ── Content ── */
        .content { padding: 32px; flex: 1; }

        /* ── Stats Grid ── */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(5, 1fr);
            gap: 16px;
            margin-bottom: 32px;
        }

        .stat-card {
            background: var(--white);
            border-radius: 14px;
            padding: 20px;
            border: 1px solid var(--border);
            display: flex;
            align-items: center;
            gap: 14px;
            transition: all 0.2s;
            cursor: pointer;
        }

        .stat-card:hover {
            transform: translateY(-2px);
            box-shadow: 0 8px 24px rgba(0,0,0,0.08);
        }

        .stat-card.active-filter {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(79,70,229,0.1);
        }

        .stat-icon {
            width: 48px; height: 48px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 22px;
            flex-shrink: 0;
        }

        .stat-value { font-size: 26px; font-weight: 700; color: var(--text); line-height: 1; margin-bottom: 3px; }
        .stat-label { font-size: 12px; color: var(--text-muted); font-weight: 500; }

        /* ── Tabs ── */
        .tabs {
            display: flex;
            gap: 4px;
            background: var(--white);
            border: 1px solid var(--border);
            border-radius: 10px;
            padding: 4px;
            margin-bottom: 24px;
            width: fit-content;
        }

        .tab-btn {
            padding: 9px 20px;
            border-radius: 7px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            border: none;
            font-family: 'Inter', sans-serif;
            color: var(--text-muted);
            background: transparent;
            transition: all 0.2s;
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .tab-btn:hover { color: var(--text); background: var(--bg); }
        .tab-btn.active { background: var(--primary); color: white; }

        /* ── Tab Panels ── */
        .tab-panel { display: none; }
        .tab-panel.active { display: block; }

        /* ── Toolbar ── */
        .toolbar {
            display: flex;
            gap: 12px;
            margin-bottom: 16px;
            align-items: center;
        }

        .search-box { position: relative; flex: 1; }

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

        /* ── Table Card ── */
        .table-card {
            background: var(--white);
            border-radius: 14px;
            border: 1px solid var(--border);
            overflow: hidden;
        }

        table { width: 100%; border-collapse: collapse; }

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
            padding: 15px 18px;
            font-size: 14px;
            border-bottom: 1px solid var(--border);
            vertical-align: middle;
        }

        tr:last-child td { border-bottom: none; }
        tr:hover td { background: var(--bg); }

        .ticket-title { font-weight: 600; color: var(--text); margin-bottom: 2px; }
        .ticket-meta { font-size: 12px; color: var(--text-muted); }

        /* ── Badges ── */
        .badge {
            display: inline-flex;
            align-items: center;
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
        .badge-admin { background: #fee2e2; color: #dc2626; }
        .badge-agent { background: var(--success-bg); color: #16a34a; }
        .badge-user { background: var(--primary-light); color: var(--primary); }

        /* ── Assign Form ── */
        .assign-form { display: flex; gap: 8px; align-items: center; }

        .assign-select {
            padding: 6px 10px;
            border: 1.5px solid var(--border);
            border-radius: 6px;
            font-size: 12px;
            font-family: 'Inter', sans-serif;
            outline: none;
            background: var(--white);
            cursor: pointer;
            max-width: 140px;
            transition: all 0.2s;
        }

        .assign-select:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(79,70,229,0.1);
        }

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

        .action-view { background: var(--primary-light); color: var(--primary); }
        .action-view:hover { background: #ddd6fe; }
        .action-assign { background: var(--success-bg); color: #16a34a; }
        .action-assign:hover { background: #bbf7d0; }
        .action-delete { background: var(--danger-bg); color: var(--danger); }
        .action-delete:hover { background: #fecaca; }

        /* ── Add Agent / Category Form Cards ── */
        .form-card {
            background: var(--white);
            border-radius: 14px;
            border: 1px solid var(--border);
            padding: 28px;
            margin-bottom: 24px;
        }

        .form-card-title {
            font-size: 16px;
            font-weight: 700;
            color: var(--text);
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .form-row { display: flex; gap: 14px; align-items: flex-end; flex-wrap: wrap; }

        .form-group { display: flex; flex-direction: column; gap: 6px; flex: 1; min-width: 160px; }

        .form-label { font-size: 13px; font-weight: 500; color: var(--text); }

        .form-input {
            padding: 10px 14px;
            border: 1.5px solid var(--border);
            border-radius: 8px;
            font-size: 14px;
            font-family: 'Inter', sans-serif;
            outline: none;
            transition: all 0.2s;
            background: var(--white);
            color: var(--text);
        }

        .form-input:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(79,70,229,0.1);
        }

        /* ── Empty State ── */
        .empty-state { text-align: center; padding: 60px 20px; }
        .empty-icon { font-size: 48px; margin-bottom: 16px; }
        .empty-title { font-size: 18px; font-weight: 700; color: var(--text); margin-bottom: 8px; }
        .empty-text { font-size: 14px; color: var(--text-muted); }

        /* ── Toast ── */
        .toast {
            position: fixed;
            top: 20px; right: 20px;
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

        /* ── User Table Avatar ── */
        .mini-avatar {
            width: 32px; height: 32px;
            border-radius: 50%;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 13px;
            font-weight: 700;
            color: white;
            flex-shrink: 0;
        }

        .user-cell { display: flex; align-items: center; gap: 10px; }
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
        <div>
            <div class="user-name"><%= u.getName() %></div>
            <div class="user-role">🔴 Admin</div>
        </div>
    </div>

    <nav class="sidebar-nav">
        <div class="nav-label">Manage</div>
        <button class="nav-item active" onclick="switchTab('tickets')">
            <span class="nav-icon">🎫</span> All Tickets
            <span class="nav-badge"><%= open %></span>
        </button>
        <button class="nav-item" onclick="switchTab('agents')">
            <span class="nav-icon">👷</span> Agents
        </button>
        <button class="nav-item" onclick="switchTab('users')">
            <span class="nav-icon">👥</span> Users
        </button>
        <button class="nav-item" onclick="switchTab('categories')">
            <span class="nav-icon">🏷️</span> Categories
        </button>

        <div class="nav-label" style="margin-top:12px;">Account</div>
        <a class="nav-item" href="<%= request.getContextPath() %>/LogoutServlet">
            <span class="nav-icon">🚪</span> Logout
        </a>
    </nav>
</aside>

<!-- ── Main ── -->
<div class="main">

    <!-- Topbar -->
    <div class="topbar">
        <div class="topbar-left">
            <div class="topbar-title">Admin Dashboard</div>
            <span class="role-chip">⚙️ Admin</span>
        </div>
        <a href="<%= request.getContextPath() %>/LogoutServlet" class="btn btn-ghost">🚪 Logout</a>
    </div>

    <!-- Content -->
    <div class="content">

        <!-- Stats -->
        <div class="stats-grid">
            <div class="stat-card" onclick="switchTab('tickets'); filterByStatus('')">
                <div class="stat-icon" style="background:#eef2ff;">📋</div>
                <div>
                    <div class="stat-value"><%= total %></div>
                    <div class="stat-label">Total Tickets</div>
                </div>
            </div>
            <div class="stat-card" onclick="switchTab('tickets'); filterByStatus('Open')">
                <div class="stat-icon" style="background:#fef2f2;">🔴</div>
                <div>
                    <div class="stat-value"><%= open %></div>
                    <div class="stat-label">Open</div>
                </div>
            </div>
            <div class="stat-card" onclick="switchTab('tickets'); filterByStatus('In Progress')">
                <div class="stat-icon" style="background:#fffbeb;">🟡</div>
                <div>
                    <div class="stat-value"><%= inProgress %></div>
                    <div class="stat-label">In Progress</div>
                </div>
            </div>
            <div class="stat-card" onclick="switchTab('tickets'); filterByStatus('Resolved')">
                <div class="stat-icon" style="background:#f0fdf4;">🟢</div>
                <div>
                    <div class="stat-value"><%= resolved %></div>
                    <div class="stat-label">Resolved</div>
                </div>
            </div>
            <div class="stat-card" onclick="switchTab('agents')">
                <div class="stat-icon" style="background:#f0fdf4;">👷</div>
                <div>
                    <div class="stat-value"><%= agents.size() %></div>
                    <div class="stat-label">Agents</div>
                </div>
            </div>
        </div>

        <!-- Tabs -->
        <div class="tabs">
            <button class="tab-btn active" id="tab-tickets" onclick="switchTab('tickets')">🎫 All Tickets</button>
            <button class="tab-btn" id="tab-agents" onclick="switchTab('agents')">👷 Agents</button>
            <button class="tab-btn" id="tab-users" onclick="switchTab('users')">👥 Users</button>
            <button class="tab-btn" id="tab-categories" onclick="switchTab('categories')">🏷️ Categories</button>
        </div>

        <!-- ── TAB 1: Tickets ── -->
        <div class="tab-panel active" id="panel-tickets">
            <div class="toolbar">
                <div class="search-box">
                    <span class="search-icon">🔍</span>
                    <input type="text" class="search-input" id="ticketSearch"
                           placeholder="Search tickets..."
                           onkeyup="filterTickets()">
                </div>
                <select class="filter-select" id="statusFilter" onchange="filterTickets()">
                    <option value="">All Status</option>
                    <option>Open</option>
                    <option>In Progress</option>
                    <option>Resolved</option>
                    <option>Closed</option>
                </select>
                <select class="filter-select" id="priorityFilter" onchange="filterTickets()">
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
                    <div class="empty-text">Tickets raised by users will appear here.</div>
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
                            <th>Assign Agent</th>
                            <th>Assigned To</th>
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
                            <div class="ticket-meta">
                                <%= t.getDescription().length() > 45
                                    ? t.getDescription().substring(0,45) + "..."
                                    : t.getDescription() %>
                            </div>
                        </td>
                        <td><%= t.getCategory() %></td>
                        <td><span class="badge <%= priorityClass %>"><%= t.getPriority() %></span></td>
                        <td><span class="badge <%= statusClass %>"><%= t.getStatus() %></span></td>
                        <td>
                            <form action="<%= request.getContextPath() %>/AssignTicketServlet"
                                  method="post" class="assign-form">
                                <input type="hidden" name="ticketId" value="<%= t.getId() %>">
                                <select name="agentId" class="assign-select">
                                    <option value="">Select agent</option>
                                    <% for (User agent : agents) { %>
                                    <option value="<%= agent.getId() %>"
                                        <%= agent.getId() == t.getAgentId() ? "selected" : "" %>>
                                        <%= agent.getName() %>
                                    </option>
                                    <% } %>
                                </select>
                                <button type="submit" class="action-btn action-assign">✅ Assign</button>
                            </form>
                        </td>
                        <td style="color:var(--text-muted);">
                            <%= (t.getAgentName() != null && !t.getAgentName().isEmpty())
                                ? "👷 " + t.getAgentName() : "—" %>
                        </td>
                        <td style="color:var(--text-muted);font-size:13px;">
                            <%= t.getCreatedAt() != null
                                ? t.getCreatedAt().toString().substring(0,10) : "—" %>
                        </td>
                        <td>
                            <div style="display:flex;gap:6px;flex-wrap:wrap;">
                                <a href="ticketDetail.jsp?id=<%= t.getId() %>"
                                   class="action-btn action-view">👁 View</a>
                                <form action="<%= request.getContextPath() %>/DeleteTicketServlet"
                                      method="post"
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

        <!-- ── TAB 2: Agents ── -->
        <div class="tab-panel" id="panel-agents">

            <!-- Add Agent Form -->
            <div class="form-card">
                <div class="form-card-title">👷 Add New Agent</div>
                <form action="<%= request.getContextPath() %>/AgentServlet" method="post">
                    <div class="form-row">
                        <div class="form-group">
                            <label class="form-label">Full Name</label>
                            <input type="text" name="name" class="form-input" placeholder="Agent name" required>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Email</label>
                            <input type="email" name="email" class="form-input" placeholder="agent@helpdesk.com" required>
                        </div>
                        <div class="form-group">
                            <label class="form-label">Password</label>
                            <input type="password" name="password" class="form-input" placeholder="Set password" required>
                        </div>
                        <button type="submit" class="btn btn-primary" style="align-self:flex-end;padding:10px 20px;">
                            ➕ Add Agent
                        </button>
                    </div>
                </form>
            </div>

            <!-- Agents Table -->
            <div class="table-card">
                <% if (agents.isEmpty()) { %>
                <div class="empty-state">
                    <div class="empty-icon">👷</div>
                    <div class="empty-title">No agents yet</div>
                    <div class="empty-text">Add agents above to start assigning tickets.</div>
                </div>
                <% } else { %>
                <table>
                    <thead>
                        <tr>
                            <th>#ID</th>
                            <th>Agent</th>
                            <th>Email</th>
                            <th>Role</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% for (User agent : agents) { %>
                    <tr>
                        <td style="color:var(--text-muted);font-weight:600;">#<%= agent.getId() %></td>
                        <td>
                            <div class="user-cell">
                                <div class="mini-avatar"
                                     style="background:linear-gradient(135deg,#059669,#10b981);">
                                    <%= agent.getName().charAt(0) %>
                                </div>
                                <%= agent.getName() %>
                            </div>
                        </td>
                        <td style="color:var(--text-muted);"><%= agent.getEmail() %></td>
                        <td><span class="badge badge-agent">Agent</span></td>
                        <td>
                            <form action="<%= request.getContextPath() %>/AgentServlet"
                                  method="post"
                                  onsubmit="return confirm('Remove this agent?')">
                                <input type="hidden" name="deleteId" value="<%= agent.getId() %>">
                                <button type="submit" class="action-btn action-delete">🗑 Remove</button>
                            </form>
                        </td>
                    </tr>
                    <% } %>
                    </tbody>
                </table>
                <% } %>
            </div>
        </div>

        <!-- ── TAB 3: Users ── -->
        <div class="tab-panel" id="panel-users">
            <div class="table-card">
                <% if (allUsers.isEmpty()) { %>
                <div class="empty-state">
                    <div class="empty-icon">👥</div>
                    <div class="empty-title">No users yet</div>
                </div>
                <% } else { %>
                <table>
                    <thead>
                        <tr>
                            <th>#ID</th>
                            <th>User</th>
                            <th>Email</th>
                            <th>Role</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% for (User usr : allUsers) {
                        String avatarColor = "linear-gradient(135deg,#4f46e5,#7c3aed)";
                        if ("agent".equals(usr.getRole())) avatarColor = "linear-gradient(135deg,#059669,#10b981)";
                        else if ("admin".equals(usr.getRole())) avatarColor = "linear-gradient(135deg,#dc2626,#ef4444)";
                    %>
                    <tr>
                        <td style="color:var(--text-muted);font-weight:600;">#<%= usr.getId() %></td>
                        <td>
                            <div class="user-cell">
                                <div class="mini-avatar" style="background:<%= avatarColor %>;">
                                    <%= usr.getName().charAt(0) %>
                                </div>
                                <%= usr.getName() %>
                            </div>
                        </td>
                        <td style="color:var(--text-muted);"><%= usr.getEmail() %></td>
                        <td>
                            <span class="badge badge-<%= usr.getRole() %>">
                                <%= usr.getRole().substring(0,1).toUpperCase() + usr.getRole().substring(1) %>
                            </span>
                        </td>
                        <td>
                            <% if (!"admin".equals(usr.getRole())) { %>
                            <form action="<%= request.getContextPath() %>/AgentServlet"
                                  method="post"
                                  onsubmit="return confirm('Delete this user?')">
                                <input type="hidden" name="deleteUserId" value="<%= usr.getId() %>">
                                <button type="submit" class="action-btn action-delete">🗑 Delete</button>
                            </form>
                            <% } else { %>
                            <span style="color:var(--text-muted);font-size:13px;">—</span>
                            <% } %>
                        </td>
                    </tr>
                    <% } %>
                    </tbody>
                </table>
                <% } %>
            </div>
        </div>

        <!-- ── TAB 4: Categories ── -->
        <div class="tab-panel" id="panel-categories">

            <!-- Add Category Form -->
            <div class="form-card">
                <div class="form-card-title">🏷️ Add New Category</div>
                <form action="<%= request.getContextPath() %>/CategoryServlet" method="post">
                    <div class="form-row">
                        <div class="form-group">
                            <label class="form-label">Category Name</label>
                            <input type="text" name="name" class="form-input"
                                   placeholder="e.g. Network Issue" required>
                        </div>
                        <button type="submit" class="btn btn-primary" style="align-self:flex-end;padding:10px 20px;">
                            ➕ Add Category
                        </button>
                    </div>
                </form>
            </div>

            <!-- Categories Table -->
            <div class="table-card">
                <%
                    List<model.Category> categories = CategoryDAO.getAllCategories();
                    if (categories.isEmpty()) {
                %>
                <div class="empty-state">
                    <div class="empty-icon">🏷️</div>
                    <div class="empty-title">No categories yet</div>
                    <div class="empty-text">Add categories above.</div>
                </div>
                <% } else { %>
                <table>
                    <thead>
                        <tr>
                            <th>#ID</th>
                            <th>Category Name</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% for (model.Category cat : categories) { %>
                    <tr>
                        <td style="color:var(--text-muted);font-weight:600;">#<%= cat.getId() %></td>
                        <td>
                            <span style="display:inline-flex;align-items:center;gap:8px;">
                                <span style="background:var(--primary-light);color:var(--primary);
                                             padding:4px 12px;border-radius:20px;font-size:13px;font-weight:600;">
                                    🏷️ <%= cat.getName() %>
                                </span>
                            </span>
                        </td>
                        <td>
                            <a href="<%= request.getContextPath() %>/CategoryServlet?id=<%= cat.getId() %>"
                               class="action-btn action-delete"
                               onclick="return confirm('Delete this category?')">
                                🗑 Delete
                            </a>
                        </td>
                    </tr>
                    <% } %>
                    </tbody>
                </table>
                <% } %>
            </div>
        </div>

    </div>
</div>

<!-- Toast -->
<% if (success != null) {
    String toastMsg = "✅ Action completed!";
    if ("assigned".equals(success)) toastMsg = "✅ Ticket assigned!";
    else if ("deleted".equals(success)) toastMsg = "🗑️ Deleted successfully!";
    else if ("updated".equals(success)) toastMsg = "✅ Status updated!";
    else if ("added".equals(success)) toastMsg = "✅ Added successfully!";
%>
<div class="toast" id="toast"><%= toastMsg %></div>
<% } %>

<script>
    // Active tab on load
    const initTab = '<%= tab %>';
    if (initTab) switchTab(initTab);

    function switchTab(name) {
        // Hide all panels
        document.querySelectorAll('.tab-panel').forEach(p => p.classList.remove('active'));
        document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
        document.querySelectorAll('.nav-item').forEach(n => n.classList.remove('active'));

        // Show selected
        document.getElementById('panel-' + name).classList.add('active');
        document.getElementById('tab-' + name).classList.add('active');
    }

    function filterByStatus(status) {
        document.getElementById('statusFilter').value = status;
        filterTickets();
    }

    function filterTickets() {
        const search = document.getElementById('ticketSearch').value.toLowerCase();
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

    // Auto hide toast
    setTimeout(() => {
        const t = document.getElementById('toast');
        if (t) t.style.display = 'none';
    }, 3000);
</script>

</body>
</html>