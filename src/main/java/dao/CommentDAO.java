package dao;

import java.sql.*;
import java.util.*;
import model.Comment;

public class CommentDAO {

    public static void addComment(int ticketId, int userId, String message) {
        try {
            Connection c = DBconnection.getConnection();
            String sql = "INSERT INTO comments(ticket_id,user_id,message) VALUES (?,?,?)";
            PreparedStatement ps = c.prepareStatement(sql);
            ps.setInt(1, ticketId);
            ps.setInt(2, userId);
            ps.setString(3, message);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // ← NEW: Get all comments for a ticket with user info
    public static List<Comment> getCommentsByTicket(int ticketId) {
        List<Comment> list = new ArrayList<>();
        try {
            Connection c = DBconnection.getConnection();
            String sql = "SELECT cm.*, u.name as user_name, u.role as user_role " +
                        "FROM comments cm " +
                        "JOIN users u ON cm.user_id = u.id " +
                        "WHERE cm.ticket_id=? " +
                        "ORDER BY cm.created_at ASC";
            PreparedStatement ps = c.prepareStatement(sql);
            ps.setInt(1, ticketId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                Comment cm = new Comment();
                cm.setId(rs.getInt("id"));
                cm.setTicketId(rs.getInt("ticket_id"));
                cm.setUserId(rs.getInt("user_id"));
                cm.setUserName(rs.getString("user_name"));
                cm.setUserRole(rs.getString("user_role"));
                cm.setMessage(rs.getString("message"));
                cm.setCreatedAt(rs.getTimestamp("created_at"));
                list.add(cm);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }
}