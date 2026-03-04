package dao;

import entity.User;
import java.util.List;

public interface UserDAO {
    User save(User user);
    User findByEmail(String email);
    User findById(int id);
    List<User> findAll();
    User update(User user);
    boolean delete(int id);
    User authenticate(String email, String password);
    boolean emailExists(String email);
}