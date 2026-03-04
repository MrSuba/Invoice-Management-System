<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="entity.Invoice, entity.InvoiceItem, dao.InvoiceDAO, dao.InvoiceDAOImpl, java.text.SimpleDateFormat, java.util.*" %>
<%
    // Get invoice ID from request
    String idParam = request.getParameter("id");
    if (idParam == null || idParam.isEmpty()) {
        response.sendRedirect("InvoiceServlet");
        return;
    }

    int invoiceId = Integer.parseInt(idParam);
    InvoiceDAO invoiceDAO = new InvoiceDAOImpl();
    Invoice invoice = invoiceDAO.findById(invoiceId);

    if (invoice == null) {
        response.sendRedirect("InvoiceServlet?error=Invoice not found");
        return;
    }

    SimpleDateFormat sdf = new SimpleDateFormat("dd MMMM yyyy");
    SimpleDateFormat sdfInput = new SimpleDateFormat("yyyy-MM-dd");
    String invoiceDateStr = sdf.format(invoice.getInvoiceDate());
    String dueDateStr = invoice.getDueDate() != null ? sdf.format(invoice.getDueDate()) : "Not set";

    // Calculate if overdue
    Date today = new Date();
    boolean isOverdue = "PENDING".equals(invoice.getStatus()) &&
            invoice.getDueDate() != null &&
            invoice.getDueDate().before(today);
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>View Invoice #<%= String.format("%06d", invoice.getId()) %> - Invoicy</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/modern-invoicy.css">
    <link rel="shortcut icon" href="images/logo.png" type="">

    <style>
        /* Invoice View Specific Styles */
        .invoice-view-container {
            max-width: 1000px;
            margin: 0 auto;
        }

        .invoice-card {
            background: var(--bg-secondary);
            border-radius: 30px;
            padding: 40px;
            box-shadow: var(--card-shadow);
            margin-top: 30px;
            position: relative;
            overflow: hidden;
        }

        /* Watermark */
        .invoice-card::before {
            content: "INVOICY";
            position: absolute;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%) rotate(-15deg);
            font-size: 8rem;
            font-weight: 800;
            color: var(--border-color);
            opacity: 0.1;
            pointer-events: none;
            white-space: nowrap;
            z-index: 0;
        }

        .invoice-header {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            margin-bottom: 40px;
            position: relative;
            z-index: 1;
        }

        .invoice-title {
            flex: 1;
        }

        .invoice-title h1 {
            font-size: 2.5rem;
            font-weight: 800;
            background: linear-gradient(145deg, #4158D0, #C850C0);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            margin-bottom: 10px;
        }

        .invoice-title p {
            color: var(--text-secondary);
            font-size: 1rem;
        }

        .invoice-badge {
            padding: 12px 30px;
            border-radius: 50px;
            font-size: 1.1rem;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 1px;
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.1);
        }

        .badge-paid {
            background: linear-gradient(145deg, #11998e, #38ef7d);
            color: white;
        }

        .badge-pending {
            background: linear-gradient(145deg, #f59e0b, #fbbf24);
            color: white;
        }

        .badge-overdue {
            background: linear-gradient(145deg, #ef4444, #f87171);
            color: white;
            animation: pulse 2s infinite;
        }

        .badge-cancelled {
            background: linear-gradient(145deg, #6b7280, #9ca3af);
            color: white;
        }

        @keyframes pulse {
            0%, 100% { opacity: 1; }
            50% { opacity: 0.8; }
        }

        .invoice-meta {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 25px;
            margin-bottom: 40px;
            position: relative;
            z-index: 1;
        }

        .meta-box {
            background: var(--bg-primary);
            border-radius: 20px;
            padding: 20px;
            border: 1px solid var(--border-color);
        }

        .meta-label {
            display: flex;
            align-items: center;
            gap: 8px;
            color: var(--text-secondary);
            font-size: 0.9rem;
            margin-bottom: 10px;
        }

        .meta-label i {
            color: #4158D0;
            font-size: 1rem;
        }

        .meta-value {
            font-size: 1.2rem;
            font-weight: 600;
            color: var(--text-primary);
        }

        .meta-value.large {
            font-size: 1.5rem;
        }

        .company-details {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 40px;
            margin-bottom: 40px;
            padding: 30px;
            background: linear-gradient(145deg, rgba(65, 88, 208, 0.05), rgba(200, 80, 192, 0.05));
            border-radius: 20px;
            position: relative;
            z-index: 1;
        }

        .company-box h3 {
            font-size: 1.1rem;
            font-weight: 600;
            color: var(--text-secondary);
            margin-bottom: 15px;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .company-box h3 i {
            color: #4158D0;
        }

        .company-box p {
            color: var(--text-primary);
            margin-bottom: 5px;
            font-size: 1rem;
        }

        .company-box strong {
            font-size: 1.2rem;
            color: #4158D0;
        }

        .items-table-container {
            margin: 40px 0;
            position: relative;
            z-index: 1;
            overflow-x: auto;
        }

        .invoice-items-table {
            width: 100%;
            border-collapse: collapse;
            background: var(--bg-primary);
            border-radius: 20px;
            overflow: hidden;
            box-shadow: 0 5px 15px rgba(0, 0, 0, 0.05);
        }

        .invoice-items-table thead {
            background: linear-gradient(145deg, #4158D0, #C850C0);
        }

        .invoice-items-table th {
            padding: 18px 15px;
            text-align: left;
            color: white;
            font-weight: 600;
            font-size: 0.95rem;
        }

        .invoice-items-table td {
            padding: 15px;
            border-bottom: 1px solid var(--border-color);
            color: var(--text-primary);
        }

        .invoice-items-table tbody tr:hover {
            background: var(--bg-secondary);
        }

        .invoice-items-table tfoot {
            background: var(--bg-secondary);
        }

        .invoice-items-table tfoot td {
            padding: 15px;
            font-weight: 600;
        }

        .text-right {
            text-align: right;
        }

        .total-row {
            background: linear-gradient(145deg, rgba(65, 88, 208, 0.1), rgba(200, 80, 192, 0.1));
        }

        .total-row td {
            font-size: 1.2rem;
            font-weight: 700;
        }

        .grand-total {
            font-size: 1.5rem;
            color: #4158D0;
        }

        .notes-section {
            margin: 30px 0;
            padding: 20px;
            background: var(--bg-primary);
            border-radius: 16px;
            border-left: 4px solid #4158D0;
            position: relative;
            z-index: 1;
        }

        .notes-section h4 {
            display: flex;
            align-items: center;
            gap: 8px;
            color: var(--text-secondary);
            margin-bottom: 10px;
            font-size: 1rem;
        }

        .notes-section p {
            color: var(--text-primary);
            font-size: 1rem;
            line-height: 1.6;
        }

        .action-buttons {
            display: flex;
            justify-content: flex-end;
            gap: 15px;
            margin-top: 30px;
            position: relative;
            z-index: 1;
        }

        .btn {
            padding: 14px 28px;
            border: none;
            border-radius: 16px;
            font-size: 1rem;
            font-weight: 600;
            cursor: pointer;
            transition: all 0.3s;
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            font-family: 'Inter', sans-serif;
        }

        .btn-primary {
            background: linear-gradient(145deg, #4158D0, #C850C0);
            color: white;
            box-shadow: 0 10px 20px -5px rgba(65, 88, 208, 0.4);
        }

        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 15px 30px -5px rgba(65, 88, 208, 0.6);
        }

        .btn-secondary {
            background: var(--bg-primary);
            color: var(--text-primary);
            border: 2px solid var(--border-color);
        }

        .btn-secondary:hover {
            background: var(--border-color);
        }

        .btn-success {
            background: linear-gradient(145deg, #11998e, #38ef7d);
            color: white;
        }

        .btn-warning {
            background: linear-gradient(145deg, #f59e0b, #fbbf24);
            color: white;
        }

        .print-only {
            display: none;
        }

        /* Enhanced Print Styles */
        @media print {
            /* Hide all navigation and buttons */
            .no-print,
            .sidebar,
            .theme-toggle,
            .header,
            .action-buttons,
            .btn {
                display: none !important;
            }

            /* Show print-only elements */
            .print-only {
                display: block !important;
            }

            /* Reset card styling for print */
            .invoice-card {
                box-shadow: none !important;
                padding: 0.5in !important;
                background: white !important;
                border-radius: 0 !important;
                margin: 0 !important;
            }

            /* Hide watermark in print */
            .invoice-card::before {
                display: none !important;
            }

            /* Ensure text is black for print */
            body {
                background: white !important;
                color: black !important;
            }

            /* Keep gradients but make them solid for print */
            .invoice-title h1 {
                color: #4158D0 !important;
                -webkit-text-fill-color: #4158D0 !important;
                background: none !important;
            }

            /* Table styling for print */
            .invoice-items-table {
                box-shadow: none !important;
                border: 1px solid #ddd !important;
            }

            .invoice-items-table thead {
                background: #f0f0f0 !important;
                color: black !important;
            }

            .invoice-items-table th {
                color: black !important;
                background: #f0f0f0 !important;
            }

            .invoice-items-table td {
                border-bottom: 1px solid #eee !important;
            }

            .total-row {
                background: #f9f9f9 !important;
            }

            .grand-total {
                color: #4158D0 !important;
            }

            /* Status badge for print */
            .invoice-badge {
                background: #f0f0f0 !important;
                color: black !important;
                box-shadow: none !important;
                border: 1px solid #ddd !important;
                animation: none !important;
            }

            /* Company details section for print */
            .company-details {
                background: #f9f9f9 !important;
                border: 1px solid #eee !important;
            }

            /* Meta boxes for print */
            .meta-box {
                background: #f9f9f9 !important;
                border: 1px solid #eee !important;
            }

            /* Page setup */
            @page {
                size: A4;
                margin: 0.5in;
            }

            /* Ensure tables don't break across pages */
            table {
                page-break-inside: avoid;
            }

            /* Keep headers with their content */
            thead {
                display: table-header-group;
            }

            /* Footer text for print */
            .print-footer {
                text-align: center;
                margin-top: 30px;
                font-size: 10px;
                color: #666;
                border-top: 1px solid #ddd;
                padding-top: 15px;
            }
        }

        @media (max-width: 768px) {
            .invoice-card {
                padding: 20px;
            }

            .invoice-header {
                flex-direction: column;
                gap: 20px;
            }

            .invoice-meta {
                grid-template-columns: 1fr;
            }

            .company-details {
                grid-template-columns: 1fr;
                gap: 20px;
            }

            .action-buttons {
                flex-direction: column;
            }

            .action-buttons .btn {
                width: 100%;
                justify-content: center;
            }
        }
    </style>
</head>
<body>
<!-- Theme Toggle - No Print -->
<div class="theme-toggle no-print" id="themeToggle">
    <i class="fas fa-moon"></i>
    <i class="fas fa-sun"></i>
</div>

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
    <div class="invoice-view-container">
        <!-- Header - No Print -->
        <header class="header no-print">
            <div class="header-title">
                <h1>Invoice Details</h1>
                <p>View and manage invoice #<%= String.format("%06d", invoice.getId()) %></p>
            </div>
            <div class="header-actions">
                <a href="InvoiceServlet" class="btn btn-secondary">
                    <i class="fas fa-arrow-left"></i> Back to List
                </a>
            </div>
        </header>

        <!-- Invoice Card -->
        <div class="invoice-card">
            <!-- Print Header -->
            <div class="print-only">
                <div style="text-align: center; margin-bottom: 30px;">
                    <h1 style="font-size: 2.5rem; color: #4158D0; margin-bottom: 5px;">INVOICY</h1>
                    <hr style="border: 1px solid #4158D0; width: 100px; margin: 0 auto 20px;">
                </div>
            </div>

            <!-- Invoice Header -->
            <div class="invoice-header">
                <div class="invoice-title">
                    <h1>INVOICE</h1>
                    <p>#<%= String.format("%06d", invoice.getId()) %></p>
                </div>
                <div class="invoice-badge
                        <%= isOverdue ? "badge-overdue" :
                           "PAID".equals(invoice.getStatus()) ? "badge-paid" :
                           "PENDING".equals(invoice.getStatus()) ? "badge-pending" : "badge-cancelled" %>">
                    <%= isOverdue ? "OVERDUE" : invoice.getStatus() %>
                </div>
            </div>

            <!-- Invoice Meta Information -->
            <div class="invoice-meta">
                <div class="meta-box">
                    <div class="meta-label">
                        <i class="fas fa-calendar"></i>
                        <span>Invoice Date</span>
                    </div>
                    <div class="meta-value"><%= invoiceDateStr %></div>
                </div>

                <div class="meta-box">
                    <div class="meta-label">
                        <i class="fas fa-calendar-alt"></i>
                        <span>Due Date</span>
                    </div>
                    <div class="meta-value"><%= dueDateStr %></div>
                </div>

                <div class="meta-box">
                    <div class="meta-label">
                        <i class="fas fa-tag"></i>
                        <span>Amount</span>
                    </div>
                    <div class="meta-value large">Rs.<%= String.format("%,.2f", invoice.getTotalAmount()) %></div>
                </div>
            </div>

            <!-- Company & Customer Details -->
            <div class="company-details">
                <div class="company-box">
                    <h3><i class="fas fa-building"></i> From</h3>
                    <p><strong>Invoicy</strong></p>
                    <p>Dasun Subawickrama</p>
                    <p>invoicy@gmail.com</p>
                    <p>0760378032</p>
                </div>

                <div class="company-box">
                    <h3><i class="fas fa-user"></i> Bill To</h3>
                    <p><strong><%= invoice.getCustomerName() %></strong></p>
                    <% if (invoice.getCustomerEmail() != null && !invoice.getCustomerEmail().isEmpty()) { %>
                    <p><i class="fas fa-envelope"></i> <%= invoice.getCustomerEmail() %></p>
                    <% } %>
                    <% if (invoice.getCustomerPhone() != null && !invoice.getCustomerPhone().isEmpty()) { %>
                    <p><i class="fas fa-phone"></i> <%= invoice.getCustomerPhone() %></p>
                    <% } %>
                </div>
            </div>

            <!-- Invoice Items Table -->
            <div class="items-table-container">
                <table class="invoice-items-table">
                    <thead>
                    <tr>
                        <th>Description</th>
                        <th class="text-right">Quantity</th>
                        <th class="text-right">Unit Price</th>
                        <th class="text-right">Line Total</th>
                    </tr>
                    </thead>
                    <tbody>
                    <%
                        double subtotal = 0;
                        for (InvoiceItem item : invoice.getItems()) {
                            double lineTotal = item.getQuantity() * item.getUnitPrice();
                            subtotal += lineTotal;
                    %>
                    <tr>
                        <td><%= item.getDescription() %></td>
                        <td class="text-right"><%= item.getQuantity() %></td>
                        <td class="text-right">Rs.<%= String.format("%,.2f", item.getUnitPrice()) %></td>
                        <td class="text-right">Rs.<%= String.format("%,.2f", lineTotal) %></td>
                    </tr>
                    <% } %>
                    </tbody>
                    <tfoot>
                    <tr>
                        <td colspan="3" class="text-right"><strong>Subtotal:</strong></td>
                        <td class="text-right">Rs.<%= String.format("%,.2f", subtotal) %></td>
                    </tr>

                    <tr class="total-row">
                        <td colspan="3" class="text-right"><strong>Total:</strong></td>
                        <td class="text-right grand-total">Rs.<%= String.format("%,.2f", invoice.getTotalAmount()) %></td>
                    </tr>
                    </tfoot>
                </table>
            </div>





            <!-- Action Buttons - No Print -->
            <div class="action-buttons no-print">
                <button onclick="window.print()" class="btn btn-secondary">
                    <i class="fas fa-print"></i> Print Invoice
                </button>
                <a href="InvoiceServlet?action=edit&id=<%= invoice.getId() %>" class="btn btn-primary">
                    <i class="fas fa-edit"></i> Edit Invoice
                </a>


            </div>
        </div>
    </div>
</main>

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

    // Mark as paid function
    function markAsPaid(invoiceId) {
        if (confirm('Mark this invoice as PAID?')) {
            // You'll need to implement this in your servlet
            window.location.href = `InvoiceServlet?action=markPaid&id=${invoiceId}`;
        }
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