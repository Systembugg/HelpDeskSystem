package dao;

import java.sql.*;
import java.util.*;
import model.User;

public class UserDAO {

    public static boolean signup(User user) {
        try {
            Connection c = DBconnection.getConnection();
            String sql = "INSERT INTO users(name,email,password,role) VALUES (?,?,?,?)";
            PreparedStatement ps = c.prepareStatement(sql);
            ps.setString(1, user.getName());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getPassword());
            ps.setString(4, "user");
            ps.executeUpdate();
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public static User login(String email, String password) {
        User user = null;
        try {
            Connection c = DBconnection.getConnection();
            String sql = "SELECT * FROM users WHERE email=? AND password=?";
            PreparedStatement ps = c.prepareStatement(sql);
            ps.setString(1, email.trim());
            ps.setString(2, password.trim());
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                user = new User();
                user.setId(rs.getInt("id"));
                user.setName(rs.getString("name"));
                user.setEmail(rs.getString("email"));
                user.setRole(rs.getString("role").trim()); // ← trim fix
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return user;
    }

    public static List<User> getAllAgents() {
        List<User> list = new ArrayList<>();
        try {
            Connection c = DBconnection.getConnection();
            String sql = "SELECT * FROM users WHERE role='agent'";
            PreparedStatement ps = c.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                User u = new User();
                u.setId(rs.getInt("id"));
                u.setName(rs.getString("name"));
                u.setEmail(rs.getString("email"));
                u.setRole(rs.getString("role").trim());
                list.add(u);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public static List<User> getAllUsers() {
        List<User> list = new ArrayList<>();
        try {
            Connection c = DBconnection.getConnection();
            String sql = "SELECT * FROM users";
            PreparedStatement ps = c.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                User u = new User();
                u.setId(rs.getInt("id"));
                u.setName(rs.getString("name"));
                u.setEmail(rs.getString("email"));
                u.setRole(rs.getString("role").trim());
                list.add(u);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    public static boolean createAgent(User user) {
        try {
            Connection c = DBconnection.getConnection();
            String sql = "INSERT INTO users(name,email,password,role) VALUES (?,?,?,?)";
            PreparedStatement ps = c.prepareStatement(sql);
            ps.setString(1, user.getName());
            ps.setString(2, user.getEmail());
            ps.setString(3, user.getPassword());
            ps.setString(4, "agent");
            int rows = ps.executeUpdate();
            return rows > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    public static void deleteUser(int id) {
        try {
            Connection c = DBconnection.getConnection();
            String sql = "DELETE FROM users WHERE id=?";
            PreparedStatement ps = c.prepareStatement(sql);
            ps.setInt(1, id);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}