<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*, entity.Invoice, dao.InvoiceDAO, dao.InvoiceDAOImpl, java.text.SimpleDateFormat" %>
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
    <title>All Invoices - Invoicy</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/modern-invoicy.css">
    <link rel="shortcut icon" href="images/logo.png" type="">

    <style>
        /* Invoices Page Specific Styles */
        .invoices-container {
            max-width: 1400px;
            margin: 0 auto;
        }

        /* Stats Cards */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 25px;
            margin-bottom: 30px;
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

        /* Controls Section */
        .controls-section {
            background: var(--bg-secondary);
            border-radius: 24px;
            padding: 25px;
            margin-bottom: 30px;
            box-shadow: var(--card-shadow);
        }

        .search-filter-row {
            display: flex;
            gap: 20px;
            margin-bottom: 20px;
            flex-wrap: wrap;
        }

        .search-box {
            flex: 2;
            min-width: 300px;
            position: relative;
        }

        .search-box i {
            position: absolute;
            left: 15px;
            top: 50%;
            transform: translateY(-50%);
            color: var(--text-secondary);
            font-size: 1.1rem;
        }

        .search-box input {
            width: 100%;
            padding: 15px 15px 15px 45px;
            border: 2px solid var(--border-color);
            border-radius: 16px;
            font-size: 1rem;
            background: var(--bg-primary);
            color: var(--text-primary);
            transition: all 0.3s;
        }

        .search-box input:focus {
            outline: none;
            border-color: #4158D0;
            box-shadow: 0 0 0 4px rgba(65, 88, 208, 0.1);
        }

        .filter-group {
            flex: 1;
            min-width: 200px;
        }

        .filter-group select {
            width: 100%;
            padding: 15px;
            border: 2px solid var(--border-color);
            border-radius: 16px;
            font-size: 1rem;
            background: var(--bg-primary);
            color: var(--text-primary);
            cursor: pointer;
            transition: all 0.3s;
        }

        .filter-group select:focus {
            outline: none;
            border-color: #4158D0;
            box-shadow: 0 0 0 4px rgba(65, 88, 208, 0.1);
        }

        .sort-group {
            flex: 1;
            min-width: 200px;
        }

        .sort-group select {
            width: 100%;
            padding: 15px;
            border: 2px solid var(--border-color);
            border-radius: 16px;
            font-size: 1rem;
            background: var(--bg-primary);
            color: var(--text-primary);
            cursor: pointer;
            transition: all 0.3s;
        }

        .sort-group select:focus {
            outline: none;
            border-color: #4158D0;
            box-shadow: 0 0 0 4px rgba(65, 88, 208, 0.1);
        }

        .quick-filters {
            display: flex;
            gap: 10px;
            flex-wrap: wrap;
        }

        .quick-filter-btn {
            padding: 10px 20px;
            border: 2px solid var(--border-color);
            border-radius: 30px;
            background: var(--bg-primary);
            color: var(--text-secondary);
            cursor: pointer;
            transition: all 0.3s;
            font-weight: 500;
        }

        .quick-filter-btn:hover {
            border-color: #4158D0;
            color: #4158D0;
        }

        .quick-filter-btn.active {
            background: linear-gradient(145deg, #4158D0, #C850C0);
            color: white;
            border-color: transparent;
        }

        .results-info {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-top: 15px;
            padding-top: 15px;
            border-top: 1px solid var(--border-color);
            color: var(--text-secondary);
        }

        .results-count {
            font-weight: 600;
        }

        .results-count span {
            color: #4158D0;
            font-size: 1.2rem;
            margin-right: 5px;
        }

        .selected-info {
            display: flex;
            align-items: center;
            gap: 15px;
        }

        .bulk-actions {
            display: flex;
            gap: 10px;
        }

        .bulk-action-btn {
            padding: 8px 16px;
            border: none;
            border-radius: 12px;
            background: var(--bg-primary);
            color: var(--text-secondary);
            cursor: pointer;
            transition: all 0.3s;
            display: inline-flex;
            align-items: center;
            gap: 8px;
        }

        .bulk-action-btn:hover {
            background: linear-gradient(145deg, #4158D0, #C850C0);
            color: white;
        }

        /* Table Styles */
        .table-wrapper {
            background: var(--bg-secondary);
            border-radius: 24px;
            padding: 25px;
            box-shadow: var(--card-shadow);
            overflow-x: auto;
        }

        .invoices-table {
            width: 100%;
            border-collapse: collapse;
        }

        .invoices-table th {
            text-align: left;
            padding: 15px 10px;
            color: var(--text-secondary);
            font-weight: 600;
            font-size: 0.9rem;
            border-bottom: 2px solid var(--border-color);
            cursor: pointer;
            transition: color 0.3s;
        }

        .invoices-table th:hover {
            color: #4158D0;
        }

        .invoices-table th i {
            margin-left: 5px;
            font-size: 0.8rem;
        }

        .invoices-table td {
            padding: 15px 10px;
            border-bottom: 1px solid var(--border-color);
            color: var(--text-primary);
        }

        .invoice-row {
            transition: background-color 0.3s;
            cursor: pointer;
        }

        .invoice-row:hover {
            background: var(--bg-primary);
        }

        .invoice-row.selected {
            background: rgba(65, 88, 208, 0.1);
        }

        .checkbox-cell {
            width: 40px;
            text-align: center;
        }

        .checkbox-cell input[type="checkbox"] {
            width: 18px;
            height: 18px;
            cursor: pointer;
            accent-color: #4158D0;
        }

        .invoice-number {
            font-weight: 700;
            color: #4158D0;
        }

        .customer-info {
            display: flex;
            flex-direction: column;
        }

        .customer-info strong {
            color: var(--text-primary);
        }

        .customer-info small {
            color: var(--text-secondary);
            font-size: 0.85rem;
        }

        .amount {
            font-weight: 700;
            color: #10b981;
        }

        .status-badge {
            padding: 6px 12px;
            border-radius: 20px;
            font-size: 0.8rem;
            font-weight: 600;
            display: inline-block;
        }

        .status-paid {
            background: rgba(16, 185, 129, 0.1);
            color: #10b981;
        }

        .status-pending {
            background: rgba(245, 158, 11, 0.1);
            color: #f59e0b;
        }

        .status-overdue {
            background: rgba(239, 68, 68, 0.1);
            color: #ef4444;
            animation: pulse 2s infinite;
        }

        .status-cancelled {
            background: rgba(107, 114, 128, 0.1);
            color: #6b7280;
        }

        @keyframes pulse {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.7; }
        }

        .actions {
            display: flex;
            gap: 8px;
        }

        .action-btn {
            width: 35px;
            height: 35px;
            border: none;
            border-radius: 8px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            text-decoration: none;
            color: white;
            cursor: pointer;
            transition: all 0.3s;
            background: linear-gradient(145deg, #4158D0, #C850C0);
            font-size: 0.9rem;
        }

        .action-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(65, 88, 208, 0.3);
        }

        .action-btn.view {
            background: linear-gradient(145deg, #4facfe, #00f2fe);
        }

        .action-btn.edit {
            background: linear-gradient(145deg, #f093fb, #f5576c);
        }

        .action-btn.delete {
            background: linear-gradient(145deg, #fa709a, #fee140);
        }

        /* Pagination */
        .pagination {
            display: flex;
            justify-content: center;
            align-items: center;
            gap: 10px;
            margin-top: 30px;
        }

        .pagination-btn {
            width: 40px;
            height: 40px;
            border: 2px solid var(--border-color);
            border-radius: 12px;
            background: var(--bg-secondary);
            color: var(--text-primary);
            cursor: pointer;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .pagination-btn:hover:not(:disabled) {
            border-color: #4158D0;
            color: #4158D0;
        }

        .pagination-btn:disabled {
            opacity: 0.5;
            cursor: not-allowed;
        }

        .pagination-numbers {
            display: flex;
            gap: 5px;
        }

        .pagination-number {
            width: 40px;
            height: 40px;
            border: 2px solid var(--border-color);
            border-radius: 12px;
            background: var(--bg-secondary);
            color: var(--text-primary);
            cursor: pointer;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            justify-content: center;
        }

        .pagination-number:hover {
            border-color: #4158D0;
            color: #4158D0;
        }

        .pagination-number.active {
            background: linear-gradient(145deg, #4158D0, #C850C0);
            color: white;
            border-color: transparent;
        }

        /* Empty State */
        .empty-state {
            text-align: center;
            padding: 60px !important;
        }

        .empty-state i {
            color: var(--text-secondary);
            margin-bottom: 20px;
            opacity: 0.5;
        }

        .empty-state h3 {
            color: var(--text-primary);
            margin-bottom: 10px;
        }

        .empty-state p {
            color: var(--text-secondary);
            margin-bottom: 20px;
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

            .search-filter-row {
                flex-direction: column;
            }

            .search-box,
            .filter-group,
            .sort-group {
                width: 100%;
            }

            .quick-filters {
                justify-content: center;
            }

            .results-info {
                flex-direction: column;
                gap: 15px;
                text-align: center;
            }

            .selected-info {
                flex-direction: column;
            }

            .actions {
                flex-wrap: wrap;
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
        <a href="index.jsp" class="nav-item">
            <i class="fas fa-home"></i>
            <span>Dashboard</span>
        </a>
        <a href="create-invoice.jsp" class="nav-item">
            <i class="fas fa-plus-circle"></i>
            <span>New Invoice</span>
        </a>
        <a href="invoices.jsp" class="nav-item active">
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
    <div class="invoices-container">
        <!-- Header -->
        <header class="header">
            <div class="header-title">
                <h1>All Invoices</h1>
                <p>Manage and track all your invoices in one place</p>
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
            <div class="stat-card">
                <div class="stat-icon" style="background: linear-gradient(145deg, #4158D0, #C850C0);">
                    <i class="fas fa-file-invoice"></i>
                </div>
                <div class="stat-info">
                    <span class="stat-label">Total Invoices</span>
                    <span class="stat-value"><%= totalInvoices %></span>

                </div>
            </div>

            <div class="stat-card">

                <div class="stat-info">
                    <span class="stat-label">Total Revenue</span>
                    <span class="stat-value">Rs.<%= String.format("%,.2f", totalRevenue) %></span>

                </div>
            </div>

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

        <!-- Controls Section -->
        <div class="controls-section">
            <div class="search-filter-row">
                <div class="search-box">
                    <i class="fas fa-search"></i>
                    <input type="text" id="searchInput" placeholder="Search by invoice number, customer name, email...">
                </div>

                <div class="filter-group">
                    <select id="statusFilter">
                        <option value="all">All Status</option>
                        <option value="PAID">Paid</option>
                        <option value="PENDING">Pending</option>
                        <option value="OVERDUE">Overdue</option>
                        <option value="CANCELLED">Cancelled</option>
                    </select>
                </div>

                <div class="sort-group">
                    <select id="sortBy">
                        <option value="date_desc">Newest First</option>
                        <option value="date_asc">Oldest First</option>
                        <option value="amount_desc">Highest Amount</option>
                        <option value="amount_asc">Lowest Amount</option>
                        <option value="customer_asc">Customer A-Z</option>
                        <option value="customer_desc">Customer Z-A</option>
                    </select>
                </div>
            </div>



            <div class="results-info">
                <div class="results-count">
                    <span id="totalResults"><%= totalInvoices %></span> invoices found
                </div>
                <div class="selected-info">
                    <span id="selectedCount">0</span> selected
                    <div class="bulk-actions">

                    </div>
                </div>
            </div>
        </div>

        <!-- Invoices Table -->
        <div class="table-wrapper">
            <table class="invoices-table">
                <thead>
                <tr>
                    <th class="checkbox-cell">
                        <input type="checkbox" id="selectAll" onclick="toggleAll()">
                    </th>
                    <th onclick="sortTable('id')">Invoice # <i class="fas fa-sort"></i></th>
                    <th onclick="sortTable('customer')">Customer <i class="fas fa-sort"></i></th>
                    <th onclick="sortTable('email')">Email <i class="fas fa-sort"></i></th>
                    <th onclick="sortTable('date')">Date <i class="fas fa-sort"></i></th>
                    <th onclick="sortTable('dueDate')">Due Date <i class="fas fa-sort"></i></th>
                    <th onclick="sortTable('amount')">Amount <i class="fas fa-sort"></i></th>
                    <th onclick="sortTable('status')">Status <i class="fas fa-sort"></i></th>
                    <th>Actions</th>
                </tr>
                </thead>
                <tbody id="invoiceTableBody">
                <% if (invoices.isEmpty()) { %>
                <tr>
                    <td colspan="9" class="empty-state">
                        <i class="fas fa-file-invoice fa-4x"></i>
                        <h3>No Invoices Found</h3>
                        <p>Get started by creating your first invoice</p>
                        <a href="create-invoice.jsp" class="btn btn-primary">Create Invoice</a>
                    </td>
                </tr>
                <% } else {
                    for (Invoice inv : invoices) {
                        String statusClass = inv.getStatus().toLowerCase();
                        boolean isOverdue = "PENDING".equals(inv.getStatus()) &&
                                inv.getDueDate() != null &&
                                sdf.format(inv.getDueDate()).compareTo(todayStr) < 0;
                        if (isOverdue) statusClass = "overdue";
                %>
                <tr class="invoice-row" data-id="<%= inv.getId() %>">
                    <td class="checkbox-cell">
                        <input type="checkbox" class="invoice-checkbox" value="<%= inv.getId() %>" onclick="updateSelected()">
                    </td>
                    <td class="invoice-number">#<%= String.format("%06d", inv.getId()) %></td>
                    <td>
                        <div class="customer-info">
                            <strong><%= inv.getCustomerName() %></strong>
                        </div>
                    </td>
                    <td><%= inv.getCustomerEmail() != null ? inv.getCustomerEmail() : "-" %></td>
                    <td><%= new SimpleDateFormat("dd MMM yyyy").format(inv.getInvoiceDate()) %></td>
                    <td><%= inv.getDueDate() != null ? new SimpleDateFormat("dd MMM yyyy").format(inv.getDueDate()) : "-" %></td>
                    <td class="amount">Rs.<%= String.format("%,.2f", inv.getTotalAmount()) %></td>
                    <td>
                            <span class="status-badge status-<%= statusClass %>">
                                <%= isOverdue ? "OVERDUE" : inv.getStatus() %>
                            </span>
                    </td>
                    <td class="actions">
                        <a href="view-invoice.jsp?id=<%= inv.getId() %>" class="action-btn view" title="View">
                            <i class="fas fa-eye"></i>
                        </a>
                        <a href="InvoiceServlet?action=edit&id=<%= inv.getId() %>" class="action-btn edit" title="Edit">
                            <i class="fas fa-edit"></i>
                        </a>
                        <button onclick="deleteSingle(<%= inv.getId() %>)" class="action-btn delete" title="Delete">
                            <i class="fas fa-trash"></i>
                        </button>
                    </td>
                </tr>
                <% } } %>
                </tbody>
            </table>
        </div>

        <!-- Pagination -->
        <div class="pagination">
            <button class="pagination-btn" id="prevPage" disabled>
                <i class="fas fa-chevron-left"></i>
            </button>
            <div class="pagination-numbers" id="paginationNumbers">
                <button class="pagination-number active">1</button>
                <button class="pagination-number">2</button>
                <button class="pagination-number">3</button>
            </div>
            <button class="pagination-btn" id="nextPage">
                <i class="fas fa-chevron-right"></i>
            </button>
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
            <p id="deleteMessage">Are you sure you want to delete this invoice? This action cannot be undone.</p>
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
    });

    // Search Functionality
    const searchInput = document.getElementById('searchInput');
    const tableRows = document.querySelectorAll('#invoiceTableBody tr:not(.empty-state)');
    const totalResultsSpan = document.getElementById('totalResults');

    if (searchInput) {
        searchInput.addEventListener('input', function() {
            const searchTerm = this.value.toLowerCase();
            let visibleCount = 0;

            tableRows.forEach(row => {
                const text = row.textContent.toLowerCase();
                if (text.includes(searchTerm)) {
                    row.style.display = '';
                    visibleCount++;
                } else {
                    row.style.display = 'none';
                }
            });

            totalResultsSpan.textContent = visibleCount;
        });
    }

    // Status Filter
    const statusFilter = document.getElementById('statusFilter');
    if (statusFilter) {
        statusFilter.addEventListener('change', function() {
            const filterValue = this.value;
            let visibleCount = 0;

            tableRows.forEach(row => {
                if (filterValue === 'all') {
                    row.style.display = '';
                    visibleCount++;
                } else {
                    const statusCell = row.querySelector('.status-badge');
                    if (statusCell && statusCell.textContent.trim() === filterValue) {
                        row.style.display = '';
                        visibleCount++;
                    } else {
                        row.style.display = 'none';
                    }
                }
            });

            totalResultsSpan.textContent = visibleCount;
        });
    }

    // Quick Filters
    const quickFilterBtns = document.querySelectorAll('.quick-filter-btn');
    quickFilterBtns.forEach(btn => {
        btn.addEventListener('click', function() {
            quickFilterBtns.forEach(b => b.classList.remove('active'));
            this.classList.add('active');
            showToast('Filter applied: ' + this.textContent, 'success');
        });
    });

    // Select All Functionality
    const selectAllCheckbox = document.getElementById('selectAll');
    const invoiceCheckboxes = document.querySelectorAll('.invoice-checkbox');
    const selectedCountSpan = document.getElementById('selectedCount');

    function toggleAll() {
        invoiceCheckboxes.forEach(checkbox => {
            checkbox.checked = selectAllCheckbox.checked;
        });
        updateSelected();
    }

    function updateSelected() {
        const selected = document.querySelectorAll('.invoice-checkbox:checked').length;
        if (selectedCountSpan) {
            selectedCountSpan.textContent = selected;
        }

        document.querySelectorAll('.invoice-row').forEach(row => {
            const checkbox = row.querySelector('.invoice-checkbox');
            if (checkbox && checkbox.checked) {
                row.classList.add('selected');
            } else {
                row.classList.remove('selected');
            }
        });
    }

    if (invoiceCheckboxes.length > 0) {
        invoiceCheckboxes.forEach(checkbox => {
            checkbox.addEventListener('change', updateSelected);
        });
    }

    if (selectAllCheckbox) {
        selectAllCheckbox.addEventListener('change', toggleAll);
    }

    // Bulk Actions
    function bulkDelete() {
        const selected = document.querySelectorAll('.invoice-checkbox:checked');
        if (selected.length === 0) {
            showToast('No invoices selected', 'error');
            return;
        }

        const ids = Array.from(selected).map(cb => cb.value);
        if (confirm(`Delete ${ids.length} selected invoices?`)) {
            window.location.href = 'InvoiceServlet?action=bulkDelete&ids=' + ids.join(',');
        }
    }

    function bulkMarkPaid() {
        const selected = document.querySelectorAll('.invoice-checkbox:checked');
        if (selected.length === 0) {
            showToast('No invoices selected', 'error');
            return;
        }

        const ids = Array.from(selected).map(cb => cb.value);
        window.location.href = 'InvoiceServlet?action=bulkMarkPaid&ids=' + ids.join(',');
    }

    // ===== FIXED DELETE FUNCTIONALITY =====
    let deleteId = null;

    // Function to open delete modal
    window.deleteSingle = function(id) {
        console.log('Delete clicked for ID:', id); // Debug log
        deleteId = id;
        const messageEl = document.getElementById('deleteMessage');
        if (messageEl) {
            messageEl.textContent = 'Are you sure you want to delete invoice #' +
                String(id).padStart(6, '0') + '? This action cannot be undone.';
        }
        const modal = document.getElementById('deleteModal');
        if (modal) {
            modal.classList.add('show');
        }
    };

    // Function to close modal
    window.closeModal = function() {
        const modal = document.getElementById('deleteModal');
        if (modal) {
            modal.classList.remove('show');
        }
        deleteId = null;
    };

    // Set up confirm delete button
    document.addEventListener('DOMContentLoaded', function() {
        console.log('DOM loaded - setting up delete handlers');

        const confirmBtn = document.getElementById('confirmDelete');
        if (confirmBtn) {
            confirmBtn.addEventListener('click', function(e) {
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

        // Modal close button
        const modalClose = document.querySelector('.modal-close');
        if (modalClose) {
            modalClose.addEventListener('click', closeModal);
        }

        // Close modal when clicking outside
        window.addEventListener('click', function(e) {
            const modal = document.getElementById('deleteModal');
            if (e.target === modal) {
                closeModal();
            }
        });
    });

    // Simple direct delete for testing
    window.testDelete = function(id) {
        console.log('Test delete for ID:', id);
        if (confirm('TEST: Delete invoice #' + String(id).padStart(6, '0') + '?')) {
            window.location.href = 'InvoiceServlet?action=delete&id=' + id;
        }
    };

    // Sort Table
    function sortTable(column) {
        showToast('Sorting by ' + column, 'success');
    }

    // Toast notification function
    function showToast(message, type = 'success') {
        const container = document.getElementById('toastContainer');
        if (!container) return;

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

    // Check for URL parameters
    const urlParams = new URLSearchParams(window.location.search);
    const error = urlParams.get('error');
    const success = urlParams.get('success');

    if (error) {
        showToast(error, 'error');
    }
    if (success) {
        showToast(success, 'success');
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