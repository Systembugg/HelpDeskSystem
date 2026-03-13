<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="model.User, model.Ticket, model.Comment, dao.TicketDAO, dao.CommentDAO, java.util.*" %>
<%
    User u = (User) session.getAttribute("user");
    if (u == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    String idParam = request.getParameter("id");
    if (idParam == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    int ticketId = Integer.parseInt(idParam);
    Ticket t = TicketDAO.getTicketById(ticketId);

    if (t == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    List<Comment> comments = CommentDAO.getCommentsByTicket(ticketId);

    // Determine back URL based on role
    String backUrl = "userDashboard.jsp";
    if ("admin".equals(u.getRole())) backUrl = "adminDashboard.jsp";
    else if ("agent".equals(u.getRole())) backUrl = "agentDashboard.jsp";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Ticket #<%= t.getId() %> — HelpDesk</title>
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
        }

        .nav-item:hover { background: var(--sidebar-hover); color: white; }
        .nav-item.active { background: var(--sidebar-active); color: white; }
        .nav-icon { font-size: 18px; }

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

        .back-btn {
            display: flex;
            align-items: center;
            gap: 6px;
            color: var(--text-muted);
            text-decoration: none;
            font-size: 14px;
            font-weight: 500;
            padding: 7px 12px;
            border-radius: 8px;
            border: 1.5px solid var(--border);
            transition: all 0.2s;
        }

        .back-btn:hover { background: var(--bg); color: var(--text); }
        .topbar-title { font-size: 18px; font-weight: 700; color: var(--text); }

        /* ── Content ── */
        .content {
            padding: 32px;
            flex: 1;
            display: grid;
            grid-template-columns: 1fr 320px;
            gap: 24px;
            align-items: flex-start;
        }

        /* ── Ticket Card ── */
        .ticket-card {
            background: var(--white);
            border-radius: 16px;
            border: 1px solid var(--border);
            overflow: hidden;
        }

        .ticket-header {
            padding: 28px 32px;
            border-bottom: 1px solid var(--border);
            background: linear-gradient(135deg, #0f172a, #1e1b4b);
            color: white;
        }

        .ticket-id {
            font-size: 13px;
            opacity: 0.5;
            font-weight: 600;
            margin-bottom: 8px;
            text-transform: uppercase;
            letter-spacing: 1px;
        }

        .ticket-title-text {
            font-size: 22px;
            font-weight: 700;
            margin-bottom: 16px;
            line-height: 1.3;
        }

        .ticket-badges { display: flex; gap: 8px; flex-wrap: wrap; }

        .badge {
            display: inline-flex;
            align-items: center;
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }

        .badge-open { background: rgba(239,68,68,0.2); color: #fca5a5; }
        .badge-inprogress { background: rgba(245,158,11,0.2); color: #fcd34d; }
        .badge-resolved { background: rgba(34,197,94,0.2); color: #86efac; }
        .badge-closed { background: rgba(148,163,184,0.2); color: #cbd5e1; }
        .badge-low { background: rgba(59,130,246,0.2); color: #93c5fd; }
        .badge-medium { background: rgba(245,158,11,0.2); color: #fcd34d; }
        .badge-high { background: rgba(234,88,12,0.2); color: #fdba74; }
        .badge-critical { background: rgba(239,68,68,0.2); color: #fca5a5; }

        .ticket-body { padding: 28px 32px; }

        .section-label {
            font-size: 12px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 1px;
            color: var(--text-muted);
            margin-bottom: 10px;
        }

        .ticket-description {
            font-size: 15px;
            line-height: 1.7;
            color: var(--text);
            background: var(--bg);
            padding: 18px 20px;
            border-radius: 10px;
            border: 1px solid var(--border);
            margin-bottom: 32px;
            white-space: pre-wrap;
        }

        /* ── Comments ── */
        .comments-section { }

        .comments-list {
            display: flex;
            flex-direction: column;
            gap: 14px;
            margin-bottom: 24px;
        }

        .comment-item {
            display: flex;
            gap: 12px;
        }

        .comment-avatar {
            width: 36px; height: 36px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 14px;
            font-weight: 700;
            color: white;
            flex-shrink: 0;
            margin-top: 2px;
        }

        .comment-bubble {
            flex: 1;
            background: var(--bg);
            border: 1px solid var(--border);
            border-radius: 12px;
            padding: 14px 16px;
        }

        .comment-bubble.mine {
            background: var(--primary-light);
            border-color: #c7d2fe;
        }

        .comment-bubble.agent-comment {
            background: #f0fdf4;
            border-color: #bbf7d0;
        }

        .comment-top {
            display: flex;
            align-items: center;
            justify-content: space-between;
            margin-bottom: 6px;
        }

        .comment-author {
            font-size: 13px;
            font-weight: 700;
            color: var(--text);
            display: flex;
            align-items: center;
            gap: 6px;
        }

        .comment-role {
            font-size: 11px;
            padding: 2px 7px;
            border-radius: 10px;
            font-weight: 600;
        }

        .role-admin { background: #fee2e2; color: #dc2626; }
        .role-agent { background: #dcfce7; color: #16a34a; }
        .role-user { background: var(--primary-light); color: var(--primary); }

        .comment-time {
            font-size: 12px;
            color: var(--text-muted);
        }

        .comment-text {
            font-size: 14px;
            line-height: 1.6;
            color: var(--text);
        }

        /* ── Add Comment ── */
        .add-comment {
            background: var(--white);
            border: 1.5px solid var(--border);
            border-radius: 12px;
            padding: 16px;
        }

        .add-comment-label {
            font-size: 13px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 10px;
            display: flex;
            align-items: center;
            gap: 6px;
        }

        textarea {
            width: 100%;
            padding: 12px 14px;
            border: 1.5px solid var(--border);
            border-radius: 8px;
            font-size: 14px;
            font-family: 'Inter', sans-serif;
            color: var(--text);
            resize: vertical;
            min-height: 90px;
            outline: none;
            transition: all 0.2s;
        }

        textarea:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(79,70,229,0.1);
        }

        .btn {
            padding: 10px 20px;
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
            margin-top: 10px;
        }

        .btn-primary { background: var(--primary); color: white; }
        .btn-primary:hover {
            background: var(--primary-dark);
            transform: translateY(-1px);
            box-shadow: 0 4px 12px rgba(79,70,229,0.3);
        }

        /* ── Right Sidebar (Info Panel) ── */
        .info-panel {
            display: flex;
            flex-direction: column;
            gap: 16px;
        }

        .info-card {
            background: var(--white);
            border-radius: 14px;
            border: 1px solid var(--border);
            overflow: hidden;
        }

        .info-card-header {
            padding: 14px 18px;
            border-bottom: 1px solid var(--border);
            font-size: 13px;
            font-weight: 700;
            color: var(--text);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            background: var(--bg);
        }

        .info-card-body { padding: 18px; }

        .info-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 8px 0;
            border-bottom: 1px solid var(--border);
            font-size: 14px;
        }

        .info-row:last-child { border-bottom: none; }

        .info-key {
            color: var(--text-muted);
            font-weight: 500;
            font-size: 13px;
        }

        .info-value {
            font-weight: 600;
            color: var(--text);
            font-size: 13px;
            text-align: right;
        }

        /* ── Status Update (for admin/agent) ── */
        .status-update-card {
            background: var(--white);
            border-radius: 14px;
            border: 1px solid var(--border);
            overflow: hidden;
        }

        .status-update-header {
            padding: 14px 18px;
            border-bottom: 1px solid var(--border);
            font-size: 13px;
            font-weight: 700;
            color: var(--text);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            background: var(--bg);
        }

        .status-update-body { padding: 18px; }

        select {
            width: 100%;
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
            margin-bottom: 10px;
        }

        select:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(79,70,229,0.1);
        }

        /* ── Empty comments ── */
        .no-comments {
            text-align: center;
            padding: 28px;
            color: var(--text-muted);
            font-size: 14px;
            background: var(--bg);
            border-radius: 10px;
            border: 1px dashed var(--border);
            margin-bottom: 20px;
        }
    </style>
</head>
<body>

<%
    String avatarBg = "linear-gradient(135deg,#4f46e5,#7c3aed)";
    if ("admin".equals(u.getRole())) avatarBg = "linear-gradient(135deg,#dc2626,#ef4444)";
    else if ("agent".equals(u.getRole())) avatarBg = "linear-gradient(135deg,#059669,#10b981)";

    String statusClass = "badge-open";
    if ("In Progress".equals(t.getStatus())) statusClass = "badge-inprogress";
    else if ("Resolved".equals(t.getStatus())) statusClass = "badge-resolved";
    else if ("Closed".equals(t.getStatus())) statusClass = "badge-closed";

    String priorityClass = "badge-low";
    if ("Medium".equals(t.getPriority())) priorityClass = "badge-medium";
    else if ("High".equals(t.getPriority())) priorityClass = "badge-high";
    else if ("Critical".equals(t.getPriority())) priorityClass = "badge-critical";
%>

<!-- ── Sidebar ── -->
<aside class="sidebar">
    <div class="sidebar-brand">
        <div class="brand-icon">🎧</div>
        <span class="brand-text">HelpDesk Pro</span>
    </div>

    <div class="sidebar-user">
        <div class="user-avatar" style="background:<%= avatarBg %>;">
            <%= u.getName().charAt(0) %>
        </div>
        <div>
            <div class="user-name"><%= u.getName() %></div>
            <div class="user-role">
                <%= "admin".equals(u.getRole()) ? "🔴" : "agent".equals(u.getRole()) ? "🟢" : "🔵" %>
                <%= u.getRole() %>
            </div>
        </div>
    </div>

    <nav class="sidebar-nav">
        <div class="nav-label">Menu</div>
        <a class="nav-item" href="<%= backUrl %>">
            <span class="nav-icon">🏠</span> Dashboard
        </a>
        <a class="nav-item active" href="#">
            <span class="nav-icon">🎫</span> Ticket Detail
        </a>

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
            <a href="<%= backUrl %>" class="back-btn">← Back</a>
            <div class="topbar-title">Ticket #<%= t.getId() %></div>
        </div>
    </div>

    <!-- Content -->
    <div class="content">

        <!-- Left — Ticket + Comments -->
        <div>

            <!-- Ticket Card -->
            <div class="ticket-card" style="margin-bottom:24px;">
                <div class="ticket-header">
                    <div class="ticket-id">Ticket #<%= t.getId() %> · <%= t.getCategory() %></div>
                    <div class="ticket-title-text"><%= t.getTitle() %></div>
                    <div class="ticket-badges">
                        <span class="badge <%= statusClass %>"><%= t.getStatus() %></span>
                        <span class="badge <%= priorityClass %>"><%= t.getPriority() %></span>
                    </div>
                </div>
                <div class="ticket-body">
                    <div class="section-label">Description</div>
                    <div class="ticket-description"><%= t.getDescription() %></div>
                </div>
            </div>

            <!-- Comments -->
            <div class="ticket-card">
                <div class="ticket-body">
                    <div class="section-label">💬 Comments (<%= comments.size() %>)</div>

                    <div class="comments-list">
                        <% if (comments.isEmpty()) { %>
                        <div class="no-comments">
                            💬 No comments yet — be the first to respond!
                        </div>
                        <% } else {
                            for (Comment cm : comments) {
                                boolean isMe = cm.getUserId() == u.getId();
                                boolean isAgent = "agent".equals(cm.getUserRole());
                                boolean isAdmin = "admin".equals(cm.getUserRole());

                                String cmAvatarBg = "linear-gradient(135deg,#4f46e5,#7c3aed)";
                                if (isAdmin) cmAvatarBg = "linear-gradient(135deg,#dc2626,#ef4444)";
                                else if (isAgent) cmAvatarBg = "linear-gradient(135deg,#059669,#10b981)";

                                String bubbleClass = isMe ? "mine" : isAgent ? "agent-comment" : "";
                                String roleClass = isAdmin ? "role-admin" : isAgent ? "role-agent" : "role-user";
                                String roleLabel = isAdmin ? "Admin" : isAgent ? "Agent" : "User";
                        %>
                        <div class="comment-item">
                            <div class="comment-avatar" style="background:<%= cmAvatarBg %>;">
                                <%= cm.getUserName().charAt(0) %>
                            </div>
                            <div class="comment-bubble <%= bubbleClass %>">
                                <div class="comment-top">
                                    <div class="comment-author">
                                        <%= cm.getUserName() %>
                                        <span class="comment-role <%= roleClass %>"><%= roleLabel %></span>
                                        <% if (isMe) { %>
                                        <span style="font-size:11px;color:var(--text-muted);">(you)</span>
                                        <% } %>
                                    </div>
                                    <div class="comment-time">
                                        <%= cm.getCreatedAt() != null
                                            ? cm.getCreatedAt().toString().substring(0,16)
                                            : "" %>
                                    </div>
                                </div>
                                <div class="comment-text"><%= cm.getMessage() %></div>
                            </div>
                        </div>
                        <% } } %>
                    </div>

                    <!-- Add Comment Form -->
                    <div class="add-comment">
                        <div class="add-comment-label">✍️ Add a comment</div>
                        <form action="<%= request.getContextPath() %>/CommentServlet" method="post">
                            <input type="hidden" name="ticketId" value="<%= t.getId() %>">
                            <textarea name="message"
                                      placeholder="Write your comment..."
                                      required></textarea>
                            <button type="submit" class="btn btn-primary">💬 Post Comment</button>
                        </form>
                    </div>

                </div>
            </div>
        </div>

        <!-- Right — Info Panel -->
        <div class="info-panel">

            <!-- Ticket Info -->
            <div class="info-card">
                <div class="info-card-header">📋 Ticket Info</div>
                <div class="info-card-body">
                    <div class="info-row">
                        <span class="info-key">Status</span>
                        <span class="badge <%= statusClass %>"><%= t.getStatus() %></span>
                    </div>
                    <div class="info-row">
                        <span class="info-key">Priority</span>
                        <span class="badge <%= priorityClass %>"><%= t.getPriority() %></span>
                    </div>
                    <div class="info-row">
                        <span class="info-key">Category</span>
                        <span class="info-value"><%= t.getCategory() %></span>
                    </div>
                    <div class="info-row">
                        <span class="info-key">Assigned To</span>
                        <span class="info-value">
                            <%= (t.getAgentName() != null && !t.getAgentName().isEmpty())
                                ? "👷 " + t.getAgentName() : "—" %>
                        </span>
                    </div>
                    <div class="info-row">
                        <span class="info-key">Created</span>
                        <span class="info-value">
                            <%= t.getCreatedAt() != null
                                ? t.getCreatedAt().toString().substring(0,10) : "—" %>
                        </span>
                    </div>
                    <div class="info-row">
                        <span class="info-key">Updated</span>
                        <span class="info-value">
                            <%= t.getUpdatedAt() != null
                                ? t.getUpdatedAt().toString().substring(0,10) : "—" %>
                        </span>
                    </div>
                </div>
            </div>

            <!-- Status Update (Admin & Agent only) -->
            <% if ("admin".equals(u.getRole()) || "agent".equals(u.getRole())) { %>
            <div class="status-update-card">
                <div class="status-update-header">⚙️ Update Status</div>
                <div class="status-update-body">
                    <form action="<%= request.getContextPath() %>/UpdateTicketServlet" method="post">
                        <input type="hidden" name="id" value="<%= t.getId() %>">
                        <select name="status">
                            <option <%= "Open".equals(t.getStatus()) ? "selected" : "" %>>Open</option>
                            <option <%= "In Progress".equals(t.getStatus()) ? "selected" : "" %>>In Progress</option>
                            <option <%= "Resolved".equals(t.getStatus()) ? "selected" : "" %>>Resolved</option>
                            <option <%= "Closed".equals(t.getStatus()) ? "selected" : "" %>>Closed</option>
                        </select>
                        <button type="submit" class="btn btn-primary" style="width:100%;justify-content:center;">
                            ✅ Update Status
                        </button>
                    </form>
                </div>
            </div>
            <% } %>

            <!-- Delete (Admin only) -->
            <% if ("admin".equals(u.getRole())) { %>
            <form action="<%= request.getContextPath() %>/DeleteTicketServlet"
                  method="post"
                  onsubmit="return confirm('Permanently delete this ticket?')">
                <input type="hidden" name="id" value="<%= t.getId() %>">
                <button type="submit" class="btn"
                        style="width:100%;justify-content:center;background:#fef2f2;color:var(--danger);border:1.5px solid #fecaca;">
                    🗑️ Delete Ticket
                </button>
            </form>
            <% } %>

        </div>
    </div>
</div>

</body>
</html>