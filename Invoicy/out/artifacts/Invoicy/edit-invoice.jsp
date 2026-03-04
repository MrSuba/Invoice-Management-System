<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="entity.Invoice, entity.InvoiceItem, java.text.SimpleDateFormat, java.util.*" %>
<%
    Invoice invoice = (Invoice) request.getAttribute("invoice");
    if (invoice == null) {
        response.sendRedirect("InvoiceServlet");
        return;
    }
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
    String invoiceDateStr = sdf.format(invoice.getInvoiceDate());
    String dueDateStr = invoice.getDueDate() != null ? sdf.format(invoice.getDueDate()) : "";
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Invoice #<%= String.format("%06d", invoice.getId()) %> - Invoicy</title>
    <!-- Font Awesome for icons -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <!-- Modern Invoicy CSS -->
    <link rel="stylesheet" href="css/modern-invoicy.css">
    <link rel="shortcut icon" href="images/logo.png" type="">

    <style>
        /* Additional styles specific to edit page */
        .edit-container {
            max-width: 1000px;
            margin: 0 auto;
        }

        .form-card {
            background: var(--bg-secondary);
            border-radius: 30px;
            padding: 40px;
            box-shadow: var(--card-shadow);
            margin-top: 30px;
        }

        .form-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 40px;
        }

        .form-header h1 {
            font-size: 2rem;
            font-weight: 700;
            background: linear-gradient(145deg, #4158D0, #C850C0);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            display: flex;
            align-items: center;
            gap: 15px;
        }

        .form-header h1 i {
            background: linear-gradient(145deg, #4158D0, #C850C0);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            font-size: 2rem;
        }

        .section-title {
            font-size: 1.2rem;
            font-weight: 600;
            margin-bottom: 25px;
            display: flex;
            align-items: center;
            gap: 10px;
            color: var(--text-primary);
        }

        .section-title i {
            color: #4158D0;
            font-size: 1.3rem;
        }

        .form-grid {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 25px;
            margin-bottom: 30px;
        }

        .form-group {
            margin-bottom: 20px;
        }

        .form-group label {
            display: block;
            margin-bottom: 8px;
            font-weight: 500;
            color: var(--text-secondary);
            font-size: 0.95rem;
        }

        .form-group input,
        .form-group select {
            width: 100%;
            padding: 14px 18px;
            border: 2px solid var(--border-color);
            border-radius: 16px;
            font-size: 1rem;
            background: var(--bg-primary);
            color: var(--text-primary);
            transition: all 0.3s;
            font-family: 'Inter', sans-serif;
        }

        .form-group input:focus,
        .form-group select:focus {
            outline: none;
            border-color: #4158D0;
            box-shadow: 0 0 0 4px rgba(65, 88, 208, 0.1);
        }

        .form-group input[readonly] {
            background: var(--bg-secondary);
            opacity: 0.7;
            cursor: not-allowed;
        }

        .items-section {
            background: var(--bg-primary);
            border-radius: 20px;
            padding: 25px;
            margin: 30px 0;
        }

        .item-row {
            display: grid;
            grid-template-columns: 3fr 1fr 1fr 1fr auto;
            gap: 15px;
            align-items: center;
            margin-bottom: 15px;
            padding: 15px;
            background: var(--bg-secondary);
            border-radius: 16px;
            animation: slideIn 0.3s ease;
            border: 1px solid var(--border-color);
        }

        .item-row input {
            padding: 12px;
            border: 1px solid var(--border-color);
            border-radius: 12px;
            background: var(--bg-primary);
            color: var(--text-primary);
            font-family: 'Inter', sans-serif;
        }

        .item-row input:focus {
            outline: none;
            border-color: #4158D0;
        }

        .line-total {
            font-weight: 600;
            color: #10b981;
            text-align: right;
            padding: 0 10px;
        }

        .remove-btn {
            width: 45px;
            height: 45px;
            border: none;
            border-radius: 12px;
            background: linear-gradient(145deg, #ff0844, #ffb199);
            color: white;
            cursor: pointer;
            transition: all 0.3s;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.1rem;
        }

        .remove-btn:hover {
            transform: scale(1.1);
            box-shadow: 0 5px 15px rgba(255, 8, 68, 0.3);
        }

        .add-btn {
            background: linear-gradient(145deg, #11998e, #38ef7d);
            color: white;
            border: none;
            padding: 15px 30px;
            border-radius: 16px;
            font-size: 1rem;
            font-weight: 600;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 10px;
            margin-top: 15px;
            transition: all 0.3s;
            font-family: 'Inter', sans-serif;
        }

        .add-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px -5px rgba(17, 153, 142, 0.4);
        }

        .total-section {
            background: linear-gradient(145deg, #4158D0, #C850C0);
            color: white;
            padding: 25px 30px;
            border-radius: 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin: 30px 0;
            font-size: 1.2rem;
            box-shadow: 0 10px 20px -5px rgba(65, 88, 208, 0.3);
        }

        .total-section span {
            font-weight: 500;
            opacity: 0.9;
        }

        .total-section strong {
            font-size: 2rem;
            font-weight: 700;
        }

        .form-actions {
            display: flex;
            justify-content: flex-end;
            gap: 15px;
            margin-top: 30px;
        }

        .btn {
            padding: 14px 30px;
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

        .status-badge {
            display: inline-block;
            padding: 8px 16px;
            border-radius: 30px;
            font-size: 0.9rem;
            font-weight: 600;
            margin-left: 15px;
        }

        .status-pending {
            background: rgba(245, 158, 11, 0.1);
            color: #f59e0b;
        }

        .status-paid {
            background: rgba(16, 185, 129, 0.1);
            color: #10b981;
        }

        .status-cancelled {
            background: rgba(239, 68, 68, 0.1);
            color: #ef4444;
        }

        @media (max-width: 768px) {
            .form-card {
                padding: 20px;
            }

            .form-grid {
                grid-template-columns: 1fr;
            }

            .item-row {
                grid-template-columns: 1fr;
            }

            .item-row input {
                width: 100%;
            }

            .remove-btn {
                width: 100%;
            }

            .total-section {
                flex-direction: column;
                gap: 15px;
                text-align: center;
            }

            .form-actions {
                flex-direction: column;
            }

            .form-actions .btn {
                width: 100%;
                justify-content: center;
            }
        }

        @keyframes slideIn {
            from {
                opacity: 0;
                transform: translateY(20px);
            }
            to {
                opacity: 1;
                transform: translateY(0);
            }
        }

        @keyframes fadeOut {
            from {
                opacity: 1;
                transform: translateX(0);
            }
            to {
                opacity: 0;
                transform: translateX(20px);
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
    <div class="edit-container">
        <!-- Header -->
        <header class="header">
            <div class="header-title">
                <h1>Edit Invoice #<%= String.format("%06d", invoice.getId()) %></h1>
                <p>Update invoice details and items</p>
            </div>
            <div class="header-actions">
                <a href="InvoiceServlet" class="btn btn-secondary">
                    <i class="fas fa-arrow-left"></i> Back to List
                </a>
            </div>
        </header>

        <!-- Edit Form Card -->
        <div class="form-card">
            <form action="InvoiceServlet" method="post" onsubmit="return validateForm()">
                <input type="hidden" name="action" value="update">
                <input type="hidden" name="id" value="<%= invoice.getId() %>">

                <!-- Customer Information -->
                <h2 class="section-title">
                    <i class="fas fa-user"></i>
                    Customer Information
                </h2>

                <div class="form-grid">
                    <div class="form-group">
                        <label><i class="fas fa-user-tag"></i> Customer Name *</label>
                        <input type="text" name="customerName"
                               value="<%= invoice.getCustomerName() %>"
                               placeholder="Enter customer name" required>
                    </div>

                    <div class="form-group">
                        <label><i class="fas fa-envelope"></i> Email Address</label>
                        <input type="email" name="customerEmail"
                               value="<%= invoice.getCustomerEmail() != null ? invoice.getCustomerEmail() : "" %>"
                               placeholder="customer@example.com">
                    </div>

                    <div class="form-group">
                        <label><i class="fas fa-phone"></i> Phone Number</label>
                        <input type="text" name="customerPhone"
                               value="<%= invoice.getCustomerPhone() != null ? invoice.getCustomerPhone() : "" %>"
                               placeholder="+94 77 123 4567">
                    </div>

                    <div class="form-group">
                        <label><i class="fas fa-tag"></i> Status</label>
                        <select name="status">
                            <option value="PENDING" <%= "PENDING".equals(invoice.getStatus()) ? "selected" : "" %>>PENDING</option>
                            <option value="PAID" <%= "PAID".equals(invoice.getStatus()) ? "selected" : "" %>>PAID</option>
                            <option value="CANCELLED" <%= "CANCELLED".equals(invoice.getStatus()) ? "selected" : "" %>>CANCELLED</option>
                        </select>
                    </div>
                </div>

                <!-- Invoice Items -->
                <h2 class="section-title">
                    <i class="fas fa-boxes"></i>
                    Invoice Items
                </h2>

                <div class="items-section">
                    <div id="itemsContainer">
                        <%
                            int itemIndex = 0;
                            for (InvoiceItem item : invoice.getItems()) {
                        %>
                        <div class="item-row" id="itemRow<%= itemIndex %>">
                            <input type="text" name="description[]" class="item-desc"
                                   value="<%= item.getDescription() %>"
                                   placeholder="Item description" required>
                            <input type="number" name="quantity[]" class="item-qty"
                                   value="<%= item.getQuantity() %>"
                                   placeholder="Qty" min="1" required
                                   onchange="calculateTotal()">
                            <input type="number" name="price[]" class="item-price"
                                   value="<%= item.getUnitPrice() %>"
                                   placeholder="Price" min="0" step="0.01" required
                                   onchange="calculateTotal()">
                            <span class="line-total">$<%= String.format("%.2f", item.getLineTotal()) %></span>
                            <input type="hidden" name="itemId[]" value="<%= item.getId() %>">
                            <button type="button" class="remove-btn" onclick="removeItem(this)"
                                    <%= invoice.getItems().size() == 1 ? "disabled style='opacity:0.5; cursor:not-allowed;'" : "" %>>
                                <i class="fas fa-trash"></i>
                            </button>
                        </div>
                        <%
                                itemIndex++;
                            }
                        %>
                    </div>

                    <button type="button" onclick="addItem()" class="add-btn">
                        <i class="fas fa-plus"></i>
                        Add New Item
                    </button>
                </div>

                <!-- Total Amount -->
                <div class="total-section">
                    <span><i class="fas fa-calculator"></i> Total Amount:</span>
                    <strong id="totalAmount">$<%= String.format("%.2f", invoice.getTotalAmount()) %></strong>
                </div>

                <!-- Form Actions -->
                <div class="form-actions">
                    <a href="InvoiceServlet" class="btn btn-secondary">
                        <i class="fas fa-times"></i> Cancel
                    </a>
                    <button type="submit" class="btn btn-primary">
                        <i class="fas fa-save"></i> Update Invoice
                    </button>
                </div>
            </form>
        </div>
    </div>
</main>

<!-- Toast Container for Notifications -->
<div id="toastContainer" class="toast-container"></div>

<!-- Item Template for JavaScript -->
<template id="itemTemplate">
    <div class="item-row">
        <input type="text" name="description[]" class="item-desc"
               placeholder="Item description" required>
        <input type="number" name="quantity[]" class="item-qty"
               placeholder="Qty" min="1" value="1" required
               onchange="calculateTotal()">
        <input type="number" name="price[]" class="item-price"
               placeholder="Price" min="0" step="0.01" value="0" required
               onchange="calculateTotal()">
        <span class="line-total">$0.00</span>
        <input type="hidden" name="itemId[]" value="-1">
        <button type="button" class="remove-btn" onclick="removeItem(this)">
            <i class="fas fa-trash"></i>
        </button>
    </div>
</template>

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

    // Calculate total function
    function calculateTotal() {
        let total = 0;
        const rows = document.querySelectorAll('.item-row');

        rows.forEach(row => {
            const qty = parseFloat(row.querySelector('.item-qty').value) || 0;
            const price = parseFloat(row.querySelector('.item-price').value) || 0;
            const lineTotal = qty * price;
            total += lineTotal;

            // Update line total display
            const lineTotalSpan = row.querySelector('.line-total');
            if (lineTotalSpan) {
                lineTotalSpan.textContent = '$' + lineTotal.toFixed(2);
            }
        });

        // Update total amount with animation
        const totalElement = document.getElementById('totalAmount');
        if (totalElement) {
            totalElement.textContent = '$' + total.toFixed(2);
            totalElement.style.animation = 'pulse 0.3s ease';
            setTimeout(() => {
                totalElement.style.animation = '';
            }, 300);
        }
    }

    // Add new item row
    function addItem() {
        const container = document.getElementById('itemsContainer');
        const template = document.getElementById('itemTemplate');
        const clone = template.content.cloneNode(true);

        container.appendChild(clone);

        // Scroll to new item
        const newRow = container.lastElementChild;
        newRow.scrollIntoView({ behavior: 'smooth', block: 'center' });

        showToast('New item added', 'success');
    }

    // Remove item row
    function removeItem(button) {
        const row = button.closest('.item-row');
        const container = document.getElementById('itemsContainer');

        if (container.children.length > 1) {
            // Animate removal
            row.style.animation = 'fadeOut 0.3s ease';
            setTimeout(() => {
                row.remove();
                calculateTotal();
                showToast('Item removed', 'warning');
            }, 280);
        } else {
            showToast('You need at least one item', 'error');
        }
    }

    // Form validation
    function validateForm() {
        const customerName = document.querySelector('input[name="customerName"]').value;
        if (!customerName.trim()) {
            showToast('Customer name is required', 'error');
            return false;
        }

        const rows = document.querySelectorAll('.item-row');
        let hasValidItem = false;

        rows.forEach(row => {
            const desc = row.querySelector('.item-desc').value;
            const qty = parseFloat(row.querySelector('.item-qty').value);
            const price = parseFloat(row.querySelector('.item-price').value);

            if (desc.trim() && qty > 0 && price > 0) {
                hasValidItem = true;
            }
        });

        if (!hasValidItem) {
            showToast('Please add at least one valid item', 'error');
            return false;
        }

        return true;
    }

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

    // Check for URL parameters
    const urlParams = new URLSearchParams(window.location.search);
    const error = urlParams.get('error');

    if (error) {
        showToast(error, 'error');
    }

    // Add CSS animation for pulse
    const style = document.createElement('style');
    style.textContent = `
            @keyframes pulse {
                0% { transform: scale(1); }
                50% { transform: scale(1.05); }
                100% { transform: scale(1); }
            }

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
</script>
</body>
</html>