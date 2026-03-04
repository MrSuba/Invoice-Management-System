package servlet;

import dao.InvoiceDAO;
import dao.InvoiceDAOImpl;
import entity.Invoice;
import entity.InvoiceItem;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.List;

@WebServlet("/InvoiceServlet")
public class InvoiceServlet extends HttpServlet {
    private InvoiceDAO invoiceDAO = new InvoiceDAOImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");

        if (action == null) {
            listInvoices(request, response);
        } else if ("delete".equals(action)) {
            deleteInvoice(request, response);
        } else if ("edit".equals(action)) {
            showEditForm(request, response);
        } else {
            listInvoices(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");

        if ("save".equals(action)) {
            saveInvoice(request, response);
        } else if ("update".equals(action)) {
            updateInvoice(request, response);
        } else if ("search".equals(action)) {
            searchInvoices(request, response);
        } else {
            listInvoices(request, response);
        }
    }

    private void listInvoices(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Invoice> invoices = invoiceDAO.findAll();
        request.setAttribute("invoices", invoices);
        request.getRequestDispatcher("index.jsp").forward(request, response);
    }

    private void searchInvoices(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String keyword = request.getParameter("keyword");
        List<Invoice> invoices = invoiceDAO.search(keyword);
        request.setAttribute("invoices", invoices);
        request.setAttribute("searchKeyword", keyword);
        request.getRequestDispatcher("index.jsp").forward(request, response);
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        Invoice invoice = invoiceDAO.findById(id);
        request.setAttribute("invoice", invoice);
        request.getRequestDispatcher("edit-invoice.jsp").forward(request, response);
    }

    private void saveInvoice(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String customerName = request.getParameter("customerName");
        String customerEmail = request.getParameter("customerEmail");
        String customerPhone = request.getParameter("customerPhone");
        String invoiceDateStr = request.getParameter("invoiceDate");
        String dueDateStr = request.getParameter("dueDate");

        if (customerName == null || customerName.trim().isEmpty()) {
            response.sendRedirect("create-invoice.jsp?error=Customer name is required");
            return;
        }

        Invoice invoice = new Invoice();
        invoice.setCustomerName(customerName);
        invoice.setCustomerEmail(customerEmail);
        invoice.setCustomerPhone(customerPhone);

        try {
            if (invoiceDateStr != null && !invoiceDateStr.isEmpty()) {
                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
                invoice.setInvoiceDate(sdf.parse(invoiceDateStr));
            }
            if (dueDateStr != null && !dueDateStr.isEmpty()) {
                SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
                invoice.setDueDate(sdf.parse(dueDateStr));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        String[] descriptions = request.getParameterValues("description[]");
        String[] quantities = request.getParameterValues("quantity[]");
        String[] prices = request.getParameterValues("price[]");

        if (descriptions != null) {
            for (int i = 0; i < descriptions.length; i++) {
                if (descriptions[i] != null && !descriptions[i].trim().isEmpty()) {
                    try {
                        int qty = Integer.parseInt(quantities[i]);
                        double price = Double.parseDouble(prices[i]);
                        if (qty > 0 && price > 0) {
                            InvoiceItem item = new InvoiceItem(descriptions[i], qty, price);
                            invoice.addItem(item);
                        }
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                }
            }
        }

        Invoice saved = invoiceDAO.saveOrUpdate(invoice);
        if (saved != null) {
            response.sendRedirect("InvoiceServlet?success=Invoice created successfully");
        } else {
            response.sendRedirect("create-invoice.jsp?error=Failed to save invoice");
        }
    }

    private void updateInvoice(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        String customerName = request.getParameter("customerName");
        String customerEmail = request.getParameter("customerEmail");
        String customerPhone = request.getParameter("customerPhone");
        String status = request.getParameter("status");

        String[] descriptions = request.getParameterValues("description[]");
        String[] quantities = request.getParameterValues("quantity[]");
        String[] prices = request.getParameterValues("price[]");

        Invoice invoice = invoiceDAO.findById(id);
        if (invoice != null) {
            invoice.setCustomerName(customerName);
            invoice.setCustomerEmail(customerEmail);
            invoice.setCustomerPhone(customerPhone);
            invoice.setStatus(status);

            invoice.getItems().clear();

            if (descriptions != null) {
                for (int i = 0; i < descriptions.length; i++) {
                    if (descriptions[i] != null && !descriptions[i].trim().isEmpty()) {
                        int qty = Integer.parseInt(quantities[i]);
                        double price = Double.parseDouble(prices[i]);
                        InvoiceItem item = new InvoiceItem(descriptions[i], qty, price);
                        invoice.addItem(item);
                    }
                }
            }

            invoiceDAO.saveOrUpdate(invoice);
            response.sendRedirect("InvoiceServlet?success=Invoice updated successfully");
        } else {
            response.sendRedirect("InvoiceServlet?error=Invoice not found");
        }
    }

    private void deleteInvoice(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        boolean deleted = invoiceDAO.delete(id);
        if (deleted) {
            response.sendRedirect("InvoiceServlet?success=Invoice deleted successfully");
        } else {
            response.sendRedirect("InvoiceServlet?error=Failed to delete invoice");
        }
    }

}