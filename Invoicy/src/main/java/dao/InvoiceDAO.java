package dao;

import entity.Invoice;
import java.util.List;

public interface InvoiceDAO {
    Invoice saveOrUpdate(Invoice invoice);
    Invoice findById(int id);
    List<Invoice> findAll();
    List<Invoice> search(String keyword);
    boolean delete(int id);
    long count();
}