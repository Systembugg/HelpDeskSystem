<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="model.User, model.Category, dao.CategoryDAO, java.util.*" %>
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

    List<Category> categories = CategoryDAO.getAllCategories();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Raise Ticket — HelpDesk</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        :root {
            --primary: #4f46e5;
            --primary-dark: #4338ca;
            --primary-light: #eef2ff;
            --success: #22c55e;
            --warning: #f59e0b;
            --danger: #ef4444;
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
        .nav-icon { font-size: 18px; flex-shrink: 0; }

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
            padding: 40px 32px;
            flex: 1;
            display: flex;
            justify-content: center;
            align-items: flex-start;
        }

        .form-wrapper { width: 100%; max-width: 680px; }

        /* ── Form Card ── */
        .form-card {
            background: var(--white);
            border-radius: 16px;
            border: 1px solid var(--border);
            overflow: hidden;
        }

        .form-card-header {
            padding: 28px 32px;
            border-bottom: 1px solid var(--border);
            background: linear-gradient(135deg, #1e1b4b, #312e81);
            color: white;
        }

        .form-card-header h2 {
            font-size: 22px;
            font-weight: 700;
            margin-bottom: 6px;
        }

        .form-card-header p {
            font-size: 14px;
            opacity: 0.7;
        }

        .form-card-body { padding: 32px; }

        .form-group { margin-bottom: 24px; }

        label {
            display: block;
            font-size: 14px;
            font-weight: 600;
            color: var(--text);
            margin-bottom: 8px;
        }

        label span {
            color: var(--danger);
            margin-left: 2px;
        }

        .form-hint {
            font-size: 12px;
            color: var(--text-muted);
            font-weight: 400;
            margin-left: 4px;
        }

        input[type="text"],
        select,
        textarea {
            width: 100%;
            padding: 12px 16px;
            border: 1.5px solid var(--border);
            border-radius: 10px;
            font-size: 15px;
            font-family: 'Inter', sans-serif;
            color: var(--text);
            background: var(--white);
            outline: none;
            transition: all 0.2s;
        }

        input[type="text"]:focus,
        select:focus,
        textarea:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(79,70,229,0.1);
        }

        textarea {
            resize: vertical;
            min-height: 120px;
            line-height: 1.6;
        }

        .form-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
        }

        /* ── Priority Cards ── */
        .priority-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 10px;
        }

        .priority-option { display: none; }

        .priority-label {
            display: flex;
            flex-direction: column;
            align-items: center;
            gap: 8px;
            padding: 14px 10px;
            border: 2px solid var(--border);
            border-radius: 10px;
            cursor: pointer;
            transition: all 0.2s;
            text-align: center;
        }

        .priority-label:hover { border-color: var(--primary); background: var(--primary-light); }

        .priority-option:checked + .priority-label {
            border-color: var(--primary);
            background: var(--primary-light);
        }

        .priority-icon { font-size: 22px; }
        .priority-name { font-size: 13px; font-weight: 600; color: var(--text); }
        .priority-desc { font-size: 11px; color: var(--text-muted); }

        .priority-option:checked + .priority-label .priority-name { color: var(--primary); }

        /* ── Submit ── */
        .form-footer {
            display: flex;
            align-items: center;
            justify-content: flex-end;
            gap: 12px;
            padding-top: 8px;
            border-top: 1px solid var(--border);
            margin-top: 8px;
        }

        .btn {
            padding: 12px 24px;
            border-radius: 10px;
            font-size: 15px;
            font-weight: 600;
            cursor: pointer;
            border: none;
            font-family: 'Inter', sans-serif;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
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

        /* ── Char counter ── */
        .input-footer {
            display: flex;
            justify-content: space-between;
            margin-top: 6px;
        }

        .char-count { font-size: 12px; color: var(--text-muted); }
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
            <div class="user-role">🟢 <%= u.getRole() %></div>
        </div>
    </div>

    <nav class="sidebar-nav">
        <div class="nav-label">Menu</div>
        <a class="nav-item" href="userDashboard.jsp">
            <span class="nav-icon">🏠</span> Dashboard
        </a>
        <a class="nav-item active" href="raiseTicket.jsp">
            <span class="nav-icon">➕</span> New Ticket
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
            <a href="userDashboard.jsp" class="back-btn">← Back</a>
            <div class="topbar-title">Raise a Ticket</div>
        </div>
    </div>

    <!-- Content -->
    <div class="content">
        <div class="form-wrapper">
            <div class="form-card">

                <div class="form-card-header">
                    <h2>🎫 Submit a Support Ticket</h2>
                    <p>Describe your issue clearly so our team can help you faster.</p>
                </div>

                <div class="form-card-body">
                    <form action="<%= request.getContextPath() %>/TicketServlet" method="post">

                        <!-- Title -->
                        <div class="form-group">
                            <label>Ticket Title <span>*</span></label>
                            <input type="text" name="title"
                                   placeholder="Brief summary of your issue"
                                   maxlength="100"
                                   oninput="updateCount(this, 'titleCount', 100)"
                                   required>
                            <div class="input-footer">
                                <span></span>
                                <span class="char-count" id="titleCount">0 / 100</span>
                            </div>
                        </div>

                        <!-- Category + Priority row -->
                        <div class="form-row">
                            <div class="form-group">
                                <label>Category <span>*</span></label>
                                <select name="category" required>
                                    <option value="">-- Select category --</option>
                                    <% for (Category cat : categories) { %>
                                    <option value="<%= cat.getName() %>"><%= cat.getName() %></option>
                                    <% } %>
                                </select>
                            </div>
                        </div>

                        <!-- Priority -->
                        <div class="form-group">
                            <label>Priority <span>*</span>
                                <span class="form-hint">How urgent is this?</span>
                            </label>
                            <div class="priority-grid">
                                <div>
                                    <input type="radio" name="priority" value="Low"
                                           id="p-low" class="priority-option" checked>
                                    <label for="p-low" class="priority-label">
                                        <span class="priority-icon">🟢</span>
                                        <span class="priority-name">Low</span>
                                        <span class="priority-desc">Not urgent</span>
                                    </label>
                                </div>
                                <div>
                                    <input type="radio" name="priority" value="Medium"
                                           id="p-medium" class="priority-option">
                                    <label for="p-medium" class="priority-label">
                                        <span class="priority-icon">🟡</span>
                                        <span class="priority-name">Medium</span>
                                        <span class="priority-desc">Moderate</span>
                                    </label>
                                </div>
                                <div>
                                    <input type="radio" name="priority" value="High"
                                           id="p-high" class="priority-option">
                                    <label for="p-high" class="priority-label">
                                        <span class="priority-icon">🟠</span>
                                        <span class="priority-name">High</span>
                                        <span class="priority-desc">Important</span>
                                    </label>
                                </div>
                                <div>
                                    <input type="radio" name="priority" value="Critical"
                                           id="p-critical" class="priority-option">
                                    <label for="p-critical" class="priority-label">
                                        <span class="priority-icon">🔴</span>
                                        <span class="priority-name">Critical</span>
                                        <span class="priority-desc">Urgent!</span>
                                    </label>
                                </div>
                            </div>
                        </div>

                        <!-- Description -->
                        <div class="form-group">
                            <label>Description <span>*</span></label>
                            <textarea name="description"
                                      placeholder="Explain your issue in detail — what happened, what you expected, any error messages..."
                                      maxlength="1000"
                                      oninput="updateCount(this, 'descCount', 1000)"
                                      required></textarea>
                            <div class="input-footer">
                                <span></span>
                                <span class="char-count" id="descCount">0 / 1000</span>
                            </div>
                        </div>

                        <!-- Footer -->
                        <div class="form-footer">
                            <a href="userDashboard.jsp" class="btn btn-ghost">Cancel</a>
                            <button type="submit" class="btn btn-primary">🎫 Submit Ticket →</button>
                        </div>

                    </form>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    function updateCount(input, counterId, max) {
        document.getElementById(counterId).textContent =
            input.value.length + ' / ' + max;
    }
</script>

</body>
</html>