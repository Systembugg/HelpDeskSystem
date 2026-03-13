package dao;

import java.sql.*;
import java.util.*;
import model.Category;

public class CategoryDAO {

    public static void addCategory(String name) {
        try {
            Connection c = DBconnection.getConnection();
            String sql = "INSERT INTO categories(name) VALUES (?)";
            PreparedStatement ps = c.prepareStatement(sql);
            ps.setString(1, name);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // ← NEW: Get all categories for dropdown
    public static List<Category> getAllCategories() {
        List<Category> list = new ArrayList<>();
        try {
            Connection c = DBconnection.getConnection();
            String sql = "SELECT * FROM categories";
            PreparedStatement ps = c.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Category cat = new Category();
                cat.setId(rs.getInt("id"));
                cat.setName(rs.getString("name"));
                list.add(cat);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // ← NEW: Delete category
    public static void deleteCategory(int id) {
        try {
            Connection c = DBconnection.getConnection();
            String sql = "DELETE FROM categories WHERE id=?";
            PreparedStatement ps = c.prepareStatement(sql);
            ps.setInt(1, id);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}