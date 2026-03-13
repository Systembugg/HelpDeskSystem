package dao;

import java.sql.*;
import java.util.*;
import model.Ticket;

public class TicketDAO {

    public static boolean createTicket(Ticket t) {
        try {
            Connection c = DBconnection.getConnection();
            String sql = "INSERT INTO tickets(user_id,title,description,category,priority,status) VALUES (?,?,?,?,?,?)";
            PreparedStatement ps = c.prepareStatement(sql);
            ps.setInt(1, t.getUserId());
            ps.setString(2, t.getTitle());
            ps.setString(3, t.getDescription());
            ps.setString(4, t.getCategory());
            ps.setString(5, t.getPriority());
            ps.setString(6, "Open");
            return ps.executeUpdate() > 0;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }

    // User ke apne tickets
    public static List<Ticket> getTickets(int userId) {
        List<Ticket> list = new ArrayList<>();
        try {
            Connection c = DBconnection.getConnection();
            String sql = "SELECT t.*, u.name as agent_name FROM tickets t " +
                        "LEFT JOIN users u ON t.agent_id = u.id " +
                        "WHERE t.user_id=? ORDER BY t.created_at DESC";
            PreparedStatement ps = c.prepareStatement(sql);
            ps.setInt(1, userId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapTicket(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // Admin ke liye sab tickets
    public static List<Ticket> getAllTickets() {
        List<Ticket> list = new ArrayList<>();
        try {
            Connection c = DBconnection.getConnection();
            String sql = "SELECT t.*, u.name as agent_name FROM tickets t " +
                        "LEFT JOIN users u ON t.agent_id = u.id " +
                        "ORDER BY t.created_at DESC";
            PreparedStatement ps = c.prepareStatement(sql);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapTicket(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // Agent ke assigned tickets
    public static List<Ticket> getTicketsByAgent(int agentId) {
        List<Ticket> list = new ArrayList<>();
        try {
            Connection c = DBconnection.getConnection();
            String sql = "SELECT t.*, u.name as agent_name FROM tickets t " +
                        "LEFT JOIN users u ON t.agent_id = u.id " +
                        "WHERE t.agent_id=? ORDER BY t.created_at DESC";
            PreparedStatement ps = c.prepareStatement(sql);
            ps.setInt(1, agentId);
            ResultSet rs = ps.executeQuery();
            while (rs.next()) {
                list.add(mapTicket(rs));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return list;
    }

    // Single ticket by ID
    public static Ticket getTicketById(int id) {
        Ticket t = null;
        try {
            Connection c = DBconnection.getConnection();
            String sql = "SELECT t.*, u.name as agent_name FROM tickets t " +
                        "LEFT JOIN users u ON t.agent_id = u.id " +
                        "WHERE t.id=?";
            PreparedStatement ps = c.prepareStatement(sql);
            ps.setInt(1, id);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                t = mapTicket(rs);
            }
        } catch (Exception e) {
            e.printStackTrace();
        }
        return t;
    }

    public static void deleteTicket(int id) {
        try {
            Connection c = DBconnection.getConnection();
            String sql = "DELETE FROM tickets WHERE id=?";
            PreparedStatement ps = c.prepareStatement(sql);
            ps.setInt(1, id);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public static void updateStatus(int id, String status) {
        try {
            Connection c = DBconnection.getConnection();
            String sql = "UPDATE tickets SET status=? WHERE id=?";
            PreparedStatement ps = c.prepareStatement(sql);
            ps.setString(1, status);
            ps.setInt(2, id);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    public static void assignTicket(int ticketId, int agentId) {
        try {
            Connection c = DBconnection.getConnection();
            String sql = "UPDATE tickets SET agent_id=?, status='In Progress' WHERE id=?";
            PreparedStatement ps = c.prepareStatement(sql);
            ps.setInt(1, agentId);
            ps.setInt(2, ticketId);
            ps.executeUpdate();
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    // Stats for dashboard
    public static int countByStatus(String status) {
        try {
            Connection c = DBconnection.getConnection();
            String sql = "SELECT COUNT(*) FROM tickets WHERE status=?";
            PreparedStatement ps = c.prepareStatement(sql);
            ps.setString(1, status);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) return rs.getInt(1);
        } catch (Exception e) {
            e.printStackTrace();
        }
        return 0;
    }

    // Helper method to map ResultSet to Ticket
    private static Ticket mapTicket(ResultSet rs) throws SQLException {
        Ticket t = new Ticket();
        t.setId(rs.getInt("id"));
        t.setUserId(rs.getInt("user_id"));
        t.setAgentId(rs.getInt("agent_id"));
        t.setAgentName(rs.getString("agent_name"));
        t.setTitle(rs.getString("title"));
        t.setDescription(rs.getString("description"));
        t.setCategory(rs.getString("category"));
        t.setPriority(rs.getString("priority"));
        t.setStatus(rs.getString("status"));
        t.setCreatedAt(rs.getTimestamp("created_at"));
        t.setUpdatedAt(rs.getTimestamp("updated_at"));
        return t;
    }
}