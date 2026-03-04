<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Create Invoice - Invoicy</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="css/modern-invoicy.css">
    <link rel="shortcut icon" href="images/logo.png" type="">

    <style>
        .create-container {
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
            background: var(--primary-gradient);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
        }

        .section-title {
            font-size: 1.2rem;
            font-weight: 600;
            margin-bottom: 25px;
            display: flex;
            align-items: center;
            gap: 10px;
        }

        .section-title i {
            color: #4158D0;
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
        }

        .form-group input:focus,
        .form-group select:focus {
            outline: none;
            border-color: #4158D0;
            box-shadow: 0 0 0 4px rgba(65, 88, 208, 0.1);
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
        }

        .item-row input {
            padding: 12px;
            border: 1px solid var(--border-color);
            border-radius: 12px;
            background: var(--bg-primary);
            color: var(--text-primary);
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
        }

        .remove-btn:hover {
            transform: scale(1.1);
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
        }

        .add-btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px -5px rgba(17, 153, 142, 0.4);
        }

        .total-section {
            background: var(--primary-gradient);
            color: white;
            padding: 25px 30px;
            border-radius: 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin: 30px 0;
            font-size: 1.2rem;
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
        }
    </style>
</head>
<body>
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
        <a href="create-invoice.jsp" class="nav-item active">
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

<main class="main-content">
    <div class="create-container">
        <div class="form-card">
            <div class="form-header">
                <h1><i class="fas fa-magic"></i> Create New Invoice</h1>
                <a href="index.jsp" class="btn btn-secondary">
                    <i class="fas fa-arrow-left"></i> Back
                </a>
            </div>

            <form action="InvoiceServlet" method="post" onsubmit="return validateInvoiceForm()">
                <input type="hidden" name="action" value="save">

                <h2 class="section-title">
                    <i class="fas fa-user"></i>
                    Customer Information
                </h2>

                <div class="form-grid">
                    <div class="form-group">
                        <label>Full Name *</label>
                        <input type="text" name="customerName" id="customerName"
                               placeholder="Enter Your Full Name">
                    </div>

                    <div class="form-group">
                        <label>Email Address</label>
                        <input type="email" name="customerEmail"
                               placeholder="Enter Your Email">
                    </div>

                    <div class="form-group">
                        <label>Phone Number</label>
                        <input type="text" name="customerPhone"
                               placeholder="Enter Your Mobile Number">
                    </div>

                    <div class="form-group">
                        <label>Due Date</label>
                        <input type="date" name="dueDate"
                               value="<%= new java.text.SimpleDateFormat("yyyy-MM-dd").format(new java.util.Date()) %>">
                    </div>
                </div>

                <h2 class="section-title">
                    <i class="fas fa-boxes"></i>
                    Invoice Items
                </h2>

                <div class="items-section">
                    <div id="itemsContainer">
                        <div class="item-row">
                            <input type="text" name="description[]" class="item-desc"
                                   placeholder="Item description" required>
                            <input type="number" name="quantity[]" class="item-qty"
                                   placeholder="Qty" min="1" value="1" required
                                   onchange="calculateTotal()">
                            <input type="number" name="price[]" class="item-price"
                                   placeholder="Price" min="0" step="0.01" value="0" required
                                   onchange="calculateTotal()">
                            <span class="line-total">Rs.0.00</span>
                            <button type="button" class="remove-btn" onclick="removeItemRow(this)"
                                    style="visibility: hidden;">
                                <i class="fas fa-trash"></i>
                            </button>
                        </div>
                    </div>

                    <button type="button" onclick="addItemRow()" class="add-btn">
                        <i class="fas fa-plus"></i>
                        Add Item
                    </button>
                </div>

                <div class="total-section">
                    <span>Total Amount:</span>
                    <strong id="totalAmount">Rs.0.00</strong>
                </div>

                <div class="form-actions">
                    <button type="reset" class="btn btn-secondary">
                        <i class="fas fa-undo"></i> Reset
                    </button>
                    <button type="submit" class="btn btn-primary">
                        <i class="fas fa-save"></i> Create Invoice
                    </button>
                </div>
            </form>
        </div>
    </div>
</main>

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
        <span class="line-total">Rs.0.00</span>
        <button type="button" class="remove-btn" onclick="removeItemRow(this)">
            <i class="fas fa-trash"></i>
        </button>
    </div>
</template>

<div id="toastContainer" class="toast-container"></div>

<script src="js/modern-invoicy.js"></script>
</body>
</html>