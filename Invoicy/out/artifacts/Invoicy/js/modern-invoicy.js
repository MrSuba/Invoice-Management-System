// modern-invoicy.js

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
            lineTotalSpan.textContent = 'Rs.' + lineTotal.toFixed(2);
        }
    });

    // Update total amount with animation
    const totalElement = document.getElementById('totalAmount');
    if (totalElement) {
        totalElement.textContent = 'Rs.' + total.toFixed(2);

        // Add pulse animation
        totalElement.style.animation = 'pulse 0.3s ease';
        setTimeout(() => {
            totalElement.style.animation = '';
        }, 300);
    }
}

// Add new item row
function addItemRow() {
    const container = document.getElementById('itemsContainer');
    const template = document.getElementById('itemTemplate');
    const clone = template.content.cloneNode(true);

    container.appendChild(clone);

    // Make the first item's remove button visible if this is the second item
    const rows = document.querySelectorAll('.item-row');
    if (rows.length > 1) {
        const firstRowRemoveBtn = rows[0].querySelector('.remove-btn');
        if (firstRowRemoveBtn) {
            firstRowRemoveBtn.style.visibility = 'visible';
        }
    }

    // Scroll to new item
    const newRow = container.lastElementChild;
    newRow.scrollIntoView({ behavior: 'smooth', block: 'center' });

    showToast('New item added', 'success');
}

// Remove item row
function removeItemRow(button) {
    const row = button.closest('.item-row');
    const container = document.getElementById('itemsContainer');

    if (container.children.length > 1) {
        // Animate removal
        row.style.animation = 'fadeOut 0.3s ease';
        setTimeout(() => {
            row.remove();
            calculateTotal();

            // If only one item left, hide its remove button
            const remainingRows = document.querySelectorAll('.item-row');
            if (remainingRows.length === 1) {
                const removeBtn = remainingRows[0].querySelector('.remove-btn');
                if (removeBtn) {
                    removeBtn.style.visibility = 'hidden';
                }
            }

            showToast('Item removed', 'warning');
        }, 280);
    } else {
        showToast('You need at least one item', 'error');
    }
}

// Form validation
function validateInvoiceForm() {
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

// Theme Toggle
document.addEventListener('DOMContentLoaded', function() {
    const themeToggle = document.getElementById('themeToggle');
    if (themeToggle) {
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
    }

    // Initialize calculations on pages with items
    if (document.getElementById('itemsContainer')) {
        calculateTotal();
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
});

// Add CSS animations if not already present
if (!document.getElementById('animation-styles')) {
    const style = document.createElement('style');
    style.id = 'animation-styles';
    style.textContent = `
        @keyframes fadeOut {
            from { opacity: 1; transform: translateX(0); }
            to { opacity: 0; transform: translateX(20px); }
        }
        
        @keyframes pulse {
            0% { transform: scale(1); }
            50% { transform: scale(1.05); }
            100% { transform: scale(1); }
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