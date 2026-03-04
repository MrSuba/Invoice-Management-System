<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, entity.Invoice, dao.InvoiceDAO, dao.InvoiceDAOImpl, java.text.SimpleDateFormat" %>
<%
    if (session.getAttribute("user") == null) {
        response.sendRedirect("signin.jsp");
        return;
    }
%>


<%
    InvoiceDAO invoiceDAO = new InvoiceDAOImpl();
    List<Invoice> invoices = invoiceDAO.findAll();

    // Calculate statistics
    int totalInvoices = invoices.size();
    double totalRevenue = 0;
    int paidCount = 0;
    int pendingCount = 0;
    int overdueCount = 0;

    Date today = new Date();
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
    String todayStr = sdf.format(today);

    for (Invoice inv : invoices) {
        totalRevenue += inv.getTotalAmount();

        if ("PAID".equals(inv.getStatus())) {
            paidCount++;
        } else if ("PENDING".equals(inv.getStatus())) {
            pendingCount++;
            // Check if overdue
            if (inv.getDueDate() != null) {
                String dueDateStr = sdf.format(inv.getDueDate());
                if (dueDateStr.compareTo(todayStr) < 0) {
                    overdueCount++;
                }
            }
        } else if ("OVERDUE".equals(inv.getStatus())) {
            overdueCount++;
        }
    }
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Invoicy - Invoicy Dashboard</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <link rel="stylesheet" href="css/modern-invoicy.css">
    <link rel="shortcut icon" href="images/logo.png" type="">
    <style>
        /* Stats Grid - 4 columns */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 25px;
            margin-bottom: 40px;
        }

        .stat-card {
            background: var(--bg-secondary);
            border-radius: 24px;
            padding: 25px;
            display: flex;
            align-items: center;
            gap: 20px;
            box-shadow: var(--card-shadow);
            transition: all 0.3s;
        }

        .stat-card:hover {
            transform: translateY(-5px);
        }

        .stat-icon {
            width: 70px;
            height: 70px;
            border-radius: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 2rem;
            color: white;
        }

        .stat-info {
            flex: 1;
        }

        .stat-label {
            display: block;
            color: var(--text-secondary);
            font-size: 0.9rem;
            margin-bottom: 5px;
        }

        .stat-value {
            display: block;
            font-size: 2rem;
            font-weight: 700;
            color: var(--text-primary);
            margin-bottom: 5px;
        }

        .stat-trend {
            font-size: 0.85rem;
            display: inline-flex;
            align-items: center;
            gap: 4px;
        }

        .stat-trend.positive {
            color: #10b981;
        }

        .stat-trend.negative {
            color: #ef4444;
        }

        /* Status Chart Card - Now full width with perfect circle */
        .chart-card {
            background: var(--bg-secondary);
            border-radius: 24px;
            padding: 25px;
            box-shadow: var(--card-shadow);
            margin-bottom: 40px;
            display: flex;
            flex-direction: column;
            align-items: center;
        }

        .chart-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
            width: 100%;
        }

        .chart-header h3 {
            font-size: 1.2rem;
            font-weight: 600;
            color: var(--text-primary);
        }

        .chart-container {
            height: 350px;
            width: 350px;
            position: relative;
            margin: 0 auto;
        }

        @media (max-width: 1200px) {
            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }
        }

        @media (max-width: 768px) {
            .stats-grid {
                grid-template-columns: 1fr;
            }

            .chart-container {
                height: 280px;
                width: 280px;
            }
        }
    </style>
</head>
<body>
<!-- Theme Toggle -->
<div class="theme-toggle" id="themeToggle">
    <i class="fas fa-moon"></i>
    <i class="fas fa-sun"></i>
</div>

<!-- Sidebar -->
<div class="sidebar">
    <!-- Logo with your custom image -->
    <div class="logo" style="display: flex; align-items: center; gap: 12px; margin-bottom: 40px; padding: 0 10px;">
        <img src="images/logo.png" alt="Invoicy Logo"
             style="height: 45px; width: 45px; object-fit: contain; border-radius: 12px; box-shadow: 0 10px 20px -5px rgba(102, 126, 234, 0.4);">
        <span style="font-size: 1.5rem; font-weight: 800; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); -webkit-background-clip: text; -webkit-text-fill-color: transparent;">Invoicy</span>
    </div>

    <nav class="nav-menu">
        <a href="index.jsp" class="nav-item active">
            <i class="fas fa-home"></i>
            <span>Dashboard</span>
        </a>
        <a href="create-invoice.jsp" class="nav-item">
            <i class="fas fa-plus-circle"></i>
            <span>New Invoice</span>
        </a>
        <a href="invoices.jsp" class="nav-item">
            <i class="fas fa-file-invoice"></i>
            <span>All Invoices</span>
        </a>
    </nav>

    <div class="sidebar-footer">
        <div class="user-info">
            <i class="fas fa-user-circle"></i>
            <span><%= session.getAttribute("userName") != null ? session.getAttribute("userName") : "Admin User" %></span>
        </div>
        <a href="AuthServlet?action=logout" class="logout-btn" style="display: flex; align-items: center; gap: 10px; padding: 10px; color: var(--text-secondary); text-decoration: none; margin-top: 10px; border-radius: 12px; transition: all 0.3s;">
            <i class="fas fa-sign-out-alt"></i>
            <span>Logout</span>
        </a>
    </div>
</div>

<!-- Main Content -->
<main class="main-content">
    <!-- Header -->
    <header class="header">
        <div class="header-title">
            <h1>Dashboard</h1>
        </div>
        <div class="header-actions">
            <div class="notification-badge">
                <i class="fas fa-bell"></i>
                <span class="badge"><%= overdueCount > 0 ? overdueCount : "0" %></span>
            </div>
            <a href="create-invoice.jsp" class="btn btn-primary">
                <i class="fas fa-plus"></i>
                <span>Create Invoice</span>
            </a>
        </div>
    </header>

    <!-- Stats Cards -->
    <div class="stats-grid">
        <!-- Total Invoices -->
        <div class="stat-card">
            <div class="stat-icon" style="background: linear-gradient(145deg, #4158D0, #C850C0);">
                <i class="fas fa-file-invoice"></i>
            </div>
            <div class="stat-info">
                <span class="stat-label">Total Invoices</span>
                <span class="stat-value" id="totalInvoices"><%= totalInvoices %></span>

            </div>
        </div>

        <!-- Total Revenue -->
        <div class="stat-card">

            <div class="stat-info">
                <span class="stat-label">Total Revenue</span>
                <span class="stat-value">Rs.<%= String.format("%,.2f", totalRevenue) %></span>

            </div>
        </div>

        <!-- Paid Invoices -->
        <div class="stat-card">
            <div class="stat-icon" style="background: linear-gradient(145deg, #11998e, #38ef7d);">
                <i class="fas fa-check-circle"></i>
            </div>
            <div class="stat-info">
                <span class="stat-label">Paid</span>
                <span class="stat-value"><%= paidCount %></span>
                <span class="stat-trend">
                        <i class="fas fa-clock"></i> <%= paidCount %> invoices
                    </span>
            </div>
        </div>

        <!-- Overdue Invoices -->
        <div class="stat-card">
            <div class="stat-icon" style="background: linear-gradient(145deg, #fa709a, #fee140);">
                <i class="fas fa-exclamation-triangle"></i>
            </div>
            <div class="stat-info">
                <span class="stat-label">Overdue</span>
                <span class="stat-value"><%= overdueCount %></span>
                <span class="stat-trend negative">
                        <i class="fas fa-exclamation-circle"></i> Action needed
                    </span>
            </div>
        </div>
    </div>

    <!-- Status Chart Only - Perfect Circle -->
    <div class="chart-card">
        <div class="chart-header">
            <h3><i class="fas fa-chart-pie"></i> Invoice Status Distribution</h3>
        </div>
        <div class="chart-container">
            <canvas id="statusChart"></canvas>
        </div>
    </div>

    <!-- Recent Invoices -->
    <div class="recent-invoices">
        <div class="section-header">
            <h3>Recent Invoices</h3>
            <a href="InvoiceServlet" class="view-all">View All <i class="fas fa-arrow-right"></i></a>
        </div>

        <div class="table-wrapper">
            <table class="modern-table">
                <thead>
                <tr>
                    <th>Invoice #</th>
                    <th>Customer</th>
                    <th>Date</th>
                    <th>Due Date</th>
                    <th>Amount</th>
                    <th>Status</th>
                    <th>Actions</th>
                </tr>
                </thead>
                <tbody>
                <%
                    int recentLimit = Math.min(5, invoices.size());
                    for (int i = 0; i < recentLimit; i++) {
                        Invoice inv = invoices.get(i);
                        String statusClass = inv.getStatus().toLowerCase();
                        boolean isOverdue = "PENDING".equals(inv.getStatus()) &&
                                inv.getDueDate() != null &&
                                sdf.format(inv.getDueDate()).compareTo(todayStr) < 0;
                        if (isOverdue) statusClass = "overdue";
                %>
                <tr class="invoice-row">
                    <td class="invoice-number">#<%= String.format("%06d", inv.getId()) %></td>
                    <td>
                        <div class="customer-info">
                            <strong><%= inv.getCustomerName() %></strong>
                            <small><%= inv.getCustomerEmail() != null ? inv.getCustomerEmail() : "" %></small>
                        </div>
                    </td>
                    <td><%= new SimpleDateFormat("dd MMM yyyy").format(inv.getInvoiceDate()) %></td>
                    <td><%= inv.getDueDate() != null ? new SimpleDateFormat("dd MMM yyyy").format(inv.getDueDate()) : "-" %></td>
                    <td class="amount">Rs.<%= String.format("%,.2f", inv.getTotalAmount()) %></td>
                    <td>
                                <span class="status-badge status-<%= statusClass %>">
                                    <%= isOverdue ? "OVERDUE" : inv.getStatus() %>
                                </span>
                    </td>
                    <td class="actions">
                        <a href="view-invoice.jsp?id=<%= inv.getId() %>" class="action-btn" title="View">
                            <i class="fas fa-eye"></i>
                        </a>
                        <a href="InvoiceServlet?action=edit&id=<%= inv.getId() %>" class="action-btn" title="Edit">
                            <i class="fas fa-edit"></i>
                        </a>
                        <button onclick="deleteInvoice(<%= inv.getId() %>)" class="action-btn" title="Delete">
                            <i class="fas fa-trash"></i>
                        </button>
                    </td>
                </tr>
                <% } %>

                <% if (invoices.isEmpty()) { %>
                <tr>
                    <td colspan="7" class="empty-state">
                        <i class="fas fa-file-invoice fa-3x"></i>
                        <h3>No invoices yet</h3>
                        <p>Create your first invoice to get started</p>
                        <a href="create-invoice.jsp" class="btn btn-primary">Create Invoice</a>
                    </td>
                </tr>
                <% } %>
                </tbody>
            </table>
        </div>
    </div>
</main>

<!-- Delete Modal -->
<div id="deleteModal" class="modal">
    <div class="modal-content">
        <div class="modal-header">
            <h2>Delete Invoice</h2>
            <button class="modal-close">&times;</button>
        </div>
        <div class="modal-body">
            <i class="fas fa-exclamation-triangle modal-icon"></i>
            <p>Are you sure you want to delete this invoice? This action cannot be undone.</p>
        </div>
        <div class="modal-footer">
            <button class="btn btn-secondary" onclick="closeModal()">Cancel</button>
            <a href="#" id="confirmDelete" class="btn btn-danger">Delete</a>
        </div>
    </div>
</div>

<!-- Toast Container -->
<div id="toastContainer" class="toast-container"></div>

<script>
    // Pass data to JavaScript
    const paidCount = <%= paidCount %>;
    const pendingCount = <%= pendingCount %>;
    const overdueCount = <%= overdueCount %>;

    // Initialize status chart when page loads
    document.addEventListener('DOMContentLoaded', function() {
        initStatusChart();

        // Set up delete modal listeners
        setupDeleteModal();
    });

    function initStatusChart() {
        const ctx = document.getElementById('statusChart').getContext('2d');
        new Chart(ctx, {
            type: 'doughnut',
            data: {
                labels: ['Paid', 'Pending', 'Overdue'],
                datasets: [{
                    data: [paidCount, pendingCount, overdueCount],
                    backgroundColor: [
                        '#10b981',
                        '#f59e0b',
                        '#ef4444'
                    ],
                    borderWidth: 0,
                    hoverOffset: 4
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: true,
                aspectRatio: 1,
                plugins: {
                    legend: {
                        position: 'bottom',
                        labels: {
                            color: getComputedStyle(document.body).getPropertyValue('--text-primary'),
                            font: {
                                size: 14,
                                weight: '600'
                            },
                            padding: 20
                        }
                    },
                    tooltip: {
                        callbacks: {
                            label: function(context) {
                                const label = context.label || '';
                                const value = context.raw || 0;
                                const total = context.dataset.data.reduce((a, b) => a + b, 0);
                                const percentage = total > 0 ? Math.round((value / total) * 100) : 0;
                                return `${label}: ${value} (${percentage}%)`;
                            }
                        }
                    }
                },
                cutout: '70%',
                animation: {
                    animateScale: true,
                    animateRotate: true
                },
                layout: {
                    padding: {
                        top: 20,
                        bottom: 20
                    }
                }
            }
        });
    }

    // Theme Toggle
    const themeToggle = document.getElementById('themeToggle');
    const savedTheme = localStorage.getItem('theme');

    if (savedTheme === 'dark') {
        document.body.setAttribute('data-theme', 'dark');
    }

    themeToggle.addEventListener('click', () => {
        if (document.body.hasAttribute('data-theme')) {
            document.body.removeAttribute('data-theme');
            localStorage.setItem('theme', 'light');
        } else {
            document.body.setAttribute('data-theme', 'dark');
            localStorage.setItem('theme', 'dark');
        }
        // Refresh chart with new theme
        location.reload();
    });

    // Animated counters
    function animateValue(element, start, end, duration, prefix = '', suffix = '') {
        const range = end - start;
        const increment = range / (duration / 10);
        let current = start;

        const timer = setInterval(() => {
            current += increment;
            if (current >= end) {
                element.textContent = prefix + end + suffix;
                clearInterval(timer);
            } else {
                element.textContent = prefix + Math.floor(current) + suffix;
            }
        }, 10);
    }

    // Animate stats
    document.querySelectorAll('.stat-value').forEach(stat => {
        const text = stat.textContent;
        const value = parseFloat(text.replace(/[$,]/g, ''));
        const hasDollar = text.includes('$');

        if (!isNaN(value) && value > 0) {
            const originalText = stat.textContent;
            stat.textContent = hasDollar ? '$0' : '0';
            animateValue(stat, 0, value, 1000, hasDollar ? '$' : '');
        }
    });

    // ===== FIXED DELETE MODAL FUNCTIONALITY =====
    const modal = document.getElementById('deleteModal');
    const modalClose = document.querySelector('.modal-close');
    let deleteId = null;

    function setupDeleteModal() {
        // Modal close button
        if (modalClose) {
            modalClose.addEventListener('click', closeModal);
        }

        // Close modal when clicking outside
        window.addEventListener('click', function(event) {
            if (event.target === modal) {
                closeModal();
            }
        });

        // Confirm delete button
        const confirmDeleteBtn = document.getElementById('confirmDelete');
        if (confirmDeleteBtn) {
            confirmDeleteBtn.addEventListener('click', function(e) {
                e.preventDefault();
                console.log('Confirm delete clicked, deleteId:', deleteId);
                if (deleteId) {
                    window.location.href = 'InvoiceServlet?action=delete&id=' + deleteId;
                } else {
                    showToast('No invoice selected', 'error');
                    closeModal();
                }
            });
        }
    }

    // Make deleteInvoice function globally available
    window.deleteInvoice = function(id) {
        console.log('Delete clicked for ID:', id);
        deleteId = id;
        if (modal) {
            modal.classList.add('show');
        }
    };

    window.closeModal = function() {
        if (modal) {
            modal.classList.remove('show');
        }
        deleteId = null;
    };

    // ===== SIMPLE DIRECT DELETE FUNCTION (USE THIS IF MODAL STILL DOESN'T WORK) =====
    window.directDelete = function(id) {
        if (confirm('Are you sure you want to delete invoice #' + String(id).padStart(6, '0') + '?')) {
            window.location.href = 'InvoiceServlet?action=delete&id=' + id;
        }
    };

    // Toast notification function
    function showToast(message, type = 'success') {
        const container = document.getElementById('toastContainer');
        const toast = document.createElement('div');
        toast.className = `toast toast-${type}`;

        let icon = 'check-circle';
        if (type === 'error') icon = 'exclamation-circle';
        if (type === 'warning') icon = 'exclamation-triangle';

        toast.innerHTML = `
            <i class="fas fa-${icon}"></i>
            <span>${message}</span>
        `;

        container.appendChild(toast);

        setTimeout(() => {
            toast.classList.add('show');
        }, 10);

        setTimeout(() => {
            toast.classList.remove('show');
            setTimeout(() => {
                toast.remove();
            }, 300);
        }, 3000);
    }

    // Check for URL parameters (success/error messages)
    const urlParams = new URLSearchParams(window.location.search);
    const success = urlParams.get('success');
    const error = urlParams.get('error');

    if (success) {
        showToast(success, 'success');
    }
    if (error) {
        showToast(error, 'error');
    }

    // Add toast styles if not present
    if (!document.getElementById('toast-styles')) {
        const style = document.createElement('style');
        style.id = 'toast-styles';
        style.textContent = `
            .toast {
                position: fixed;
                bottom: 20px;
                right: 20px;
                padding: 15px 25px;
                border-radius: 12px;
                background: var(--bg-secondary);
                color: var(--text-primary);
                box-shadow: var(--card-shadow);
                display: flex;
                align-items: center;
                gap: 10px;
                transform: translateX(120%);
                transition: transform 0.3s ease;
                z-index: 3000;
                border-left: 4px solid;
            }

            .toast.show {
                transform: translateX(0);
            }

            .toast-success {
                border-left-color: #10b981;
            }

            .toast-error {
                border-left-color: #ef4444;
            }

            .toast-warning {
                border-left-color: #f59e0b;
            }
        `;
        document.head.appendChild(style);
    }
</script>
</body>
</html>