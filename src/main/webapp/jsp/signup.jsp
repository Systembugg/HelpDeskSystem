<%@ page contentType="text/html;charset=UTF-8" %>
<%
    if (session.getAttribute("user") != null) {
        model.User u = (model.User) session.getAttribute("user");
        if ("admin".equals(u.getRole())) response.sendRedirect("adminDashboard.jsp");
        else if ("agent".equals(u.getRole())) response.sendRedirect("agentDashboard.jsp");
        else response.sendRedirect("userDashboard.jsp");
        return;
    }
    String error = request.getParameter("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Sign Up — HelpDesk</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

        :root {
            --primary: #4f46e5;
            --primary-dark: #4338ca;
            --primary-light: #eef2ff;
            --danger: #ef4444;
            --success: #22c55e;
            --text: #1e293b;
            --text-muted: #64748b;
            --border: #e2e8f0;
            --bg: #f8fafc;
            --white: #ffffff;
        }

        body {
            font-family: 'Inter', sans-serif;
            background: var(--bg);
            min-height: 100vh;
            display: grid;
            grid-template-columns: 1fr 1fr;
        }

        /* Left Panel */
        .left-panel {
            background: linear-gradient(135deg, #7c3aed 0%, #4f46e5 100%);
            display: flex;
            flex-direction: column;
            justify-content: center;
            align-items: center;
            padding: 60px;
            color: white;
            position: relative;
            overflow: hidden;
        }

        .left-panel::before {
            content: '';
            position: absolute;
            width: 400px; height: 400px;
            background: rgba(255,255,255,0.05);
            border-radius: 50%;
            top: -100px; right: -100px;
        }

        .left-panel::after {
            content: '';
            position: absolute;
            width: 300px; height: 300px;
            background: rgba(255,255,255,0.05);
            border-radius: 50%;
            bottom: -80px; left: -80px;
        }

        .brand {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 60px;
            z-index: 1;
        }

        .brand-icon {
            width: 48px; height: 48px;
            background: rgba(255,255,255,0.2);
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 24px;
        }

        .brand-name { font-size: 22px; font-weight: 700; }

        .left-content { z-index: 1; text-align: center; }

        .left-content h1 {
            font-size: 36px;
            font-weight: 700;
            line-height: 1.2;
            margin-bottom: 16px;
            letter-spacing: -1px;
        }

        .left-content p {
            font-size: 16px;
            opacity: 0.8;
            line-height: 1.6;
            max-width: 320px;
        }

        .steps {
            margin-top: 48px;
            display: flex;
            flex-direction: column;
            gap: 0;
            width: 100%;
            max-width: 320px;
        }

        .step-item {
            display: flex;
            align-items: flex-start;
            gap: 16px;
            padding: 16px 0;
            position: relative;
        }

        .step-item:not(:last-child)::after {
            content: '';
            position: absolute;
            left: 18px;
            top: 52px;
            width: 2px;
            height: calc(100% - 36px);
            background: rgba(255,255,255,0.2);
        }

        .step-num {
            width: 36px; height: 36px;
            background: rgba(255,255,255,0.2);
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            font-weight: 700;
            font-size: 14px;
            flex-shrink: 0;
        }

        .step-text h4 { font-size: 14px; font-weight: 600; margin-bottom: 2px; }
        .step-text p { font-size: 13px; opacity: 0.7; }

        /* Right Panel */
        .right-panel {
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 60px 40px;
            overflow-y: auto;
        }

        .form-container { width: 100%; max-width: 420px; }

        .form-header { margin-bottom: 32px; }

        .form-header h2 {
            font-size: 28px;
            font-weight: 700;
            color: var(--text);
            letter-spacing: -0.5px;
            margin-bottom: 8px;
        }

        .form-header p { color: var(--text-muted); font-size: 15px; }
        .form-header p a { color: var(--primary); text-decoration: none; font-weight: 500; }
        .form-header p a:hover { text-decoration: underline; }

        .alert {
            padding: 12px 16px;
            border-radius: 10px;
            margin-bottom: 20px;
            font-size: 14px;
            font-weight: 500;
        }

        .alert-error {
            background: #fef2f2;
            color: var(--danger);
            border: 1px solid #fecaca;
        }

        .form-group { margin-bottom: 18px; }

        label {
            display: block;
            font-size: 14px;
            font-weight: 500;
            color: var(--text);
            margin-bottom: 8px;
        }

        .input-wrapper { position: relative; }

        .input-icon {
            position: absolute;
            left: 14px;
            top: 50%;
            transform: translateY(-50%);
            font-size: 17px;
            pointer-events: none;
        }

        input[type="text"],
        input[type="email"],
        input[type="password"] {
            width: 100%;
            padding: 12px 14px 12px 44px;
            border: 1.5px solid var(--border);
            border-radius: 10px;
            font-size: 15px;
            font-family: 'Inter', sans-serif;
            color: var(--text);
            background: var(--white);
            transition: all 0.2s;
            outline: none;
        }

        input:focus {
            border-color: var(--primary);
            box-shadow: 0 0 0 3px rgba(79,70,229,0.1);
        }

        .toggle-password {
            position: absolute;
            right: 14px;
            top: 50%;
            transform: translateY(-50%);
            background: none;
            border: none;
            cursor: pointer;
            font-size: 17px;
            color: var(--text-muted);
            padding: 0;
        }

        .password-strength {
            margin-top: 8px;
            display: flex;
            gap: 4px;
        }

        .strength-bar {
            height: 3px;
            flex: 1;
            background: var(--border);
            border-radius: 2px;
            transition: background 0.3s;
        }

        .strength-text {
            font-size: 12px;
            color: var(--text-muted);
            margin-top: 4px;
        }

        .terms {
            display: flex;
            align-items: flex-start;
            gap: 10px;
            margin-bottom: 20px;
            font-size: 13px;
            color: var(--text-muted);
        }

        .terms input[type="checkbox"] {
            width: 16px;
            height: 16px;
            margin-top: 1px;
            padding: 0;
            flex-shrink: 0;
        }

        .terms a { color: var(--primary); text-decoration: none; }

        .btn-primary {
            width: 100%;
            padding: 13px;
            background: var(--primary);
            color: white;
            border: none;
            border-radius: 10px;
            font-size: 15px;
            font-weight: 600;
            font-family: 'Inter', sans-serif;
            cursor: pointer;
            transition: all 0.2s;
            letter-spacing: 0.2px;
        }

        .btn-primary:hover {
            background: var(--primary-dark);
            transform: translateY(-1px);
            box-shadow: 0 4px 12px rgba(79,70,229,0.3);
        }

        .btn-primary:active { transform: translateY(0); }

        .login-link {
            text-align: center;
            font-size: 14px;
            color: var(--text-muted);
            margin-top: 20px;
        }

        .login-link a {
            color: var(--primary);
            font-weight: 600;
            text-decoration: none;
        }

        .login-link a:hover { text-decoration: underline; }
    </style>
</head>
<body>

    <!-- Left Panel -->
    <div class="left-panel">
        <div class="brand">
            <div class="brand-icon">🎧</div>
            <span class="brand-name">HelpDesk Pro</span>
        </div>
        <div class="left-content">
            <h1>Get started today</h1>
            <p>Join thousands of teams using HelpDesk Pro to manage support efficiently.</p>
            <div class="steps">
                <div class="step-item">
                    <div class="step-num">1</div>
                    <div class="step-text">
                        <h4>Create your account</h4>
                        <p>Fill in your details to get started</p>
                    </div>
                </div>
                <div class="step-item">
                    <div class="step-num">2</div>
                    <div class="step-text">
                        <h4>Raise your first ticket</h4>
                        <p>Describe your issue and submit</p>
                    </div>
                </div>
                <div class="step-item">
                    <div class="step-num">3</div>
                    <div class="step-text">
                        <h4>Get it resolved</h4>
                        <p>Track status and get updates in real-time</p>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- Right Panel -->
    <div class="right-panel">
        <div class="form-container">

            <div class="form-header">
                <h2>Create account ✨</h2>
                <p>Already have an account? <a href="login.jsp">Sign in here</a></p>
            </div>

            <% if ("exists".equals(error)) { %>
            <div class="alert alert-error">❌ Email already registered. Please use a different email.</div>
            <% } %>

            <form action="<%= request.getContextPath() %>/SignupServlet" method="post">

                <div class="form-group">
                    <label>Full Name</label>
                    <div class="input-wrapper">
                        <span class="input-icon">👤</span>
                        <input type="text" name="name" placeholder="John Doe" required>
                    </div>
                </div>

                <div class="form-group">
                    <label>Email Address</label>
                    <div class="input-wrapper">
                        <span class="input-icon">📧</span>
                        <input type="email" name="email" placeholder="you@example.com" required>
                    </div>
                </div>

                <div class="form-group">
                    <label>Password</label>
                    <div class="input-wrapper">
                        <span class="input-icon">🔒</span>
                        <input type="password" name="password" id="password"
                               placeholder="Min. 6 characters"
                               oninput="checkStrength(this.value)" required>
                        <button type="button" class="toggle-password" onclick="togglePassword()">👁️</button>
                    </div>
                    <div class="password-strength">
                        <div class="strength-bar" id="bar1"></div>
                        <div class="strength-bar" id="bar2"></div>
                        <div class="strength-bar" id="bar3"></div>
                        <div class="strength-bar" id="bar4"></div>
                    </div>
                    <div class="strength-text" id="strengthText"></div>
                </div>

                <div class="terms">
                    <input type="checkbox" required>
                    <span>I agree to the <a href="#">Terms of Service</a> and <a href="#">Privacy Policy</a></span>
                </div>

                <button type="submit" class="btn-primary">Create Account →</button>

            </form>

            <div class="login-link">
                Already have an account? <a href="login.jsp">Login here</a>
            </div>

        </div>
    </div>

    <script>
        function togglePassword() {
            const input = document.getElementById('password');
            input.type = input.type === 'password' ? 'text' : 'password';
        }

        function checkStrength(val) {
            const bars = ['bar1','bar2','bar3','bar4'];
            const text = document.getElementById('strengthText');
            let strength = 0;

            if (val.length >= 6) strength++;
            if (val.length >= 10) strength++;
            if (/[A-Z]/.test(val) && /[0-9]/.test(val)) strength++;
            if (/[^A-Za-z0-9]/.test(val)) strength++;

            const colors = ['#ef4444','#f97316','#eab308','#22c55e'];
            const labels = ['Weak','Fair','Good','Strong'];

            bars.forEach((id, i) => {
                document.getElementById(id).style.background =
                    i < strength ? colors[strength - 1] : '#e2e8f0';
            });

            text.textContent = val.length > 0 ? labels[strength - 1] || '' : '';
            text.style.color = strength > 0 ? colors[strength - 1] : '#64748b';
        }
    </script>

</body>
</html>