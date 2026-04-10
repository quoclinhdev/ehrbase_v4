package util;

import jakarta.servlet.http.HttpSession;
import java.sql.*;
import java.util.*;

public class PermissionHelper {

    private static final Set<Integer> ADMIN_ROLE_IDS = new HashSet<>(Arrays.asList(1, 5));

    public static void loadPermissions(HttpSession session, int userId, Connection conn)
            throws SQLException {

        // Lấy role_id lưu vào session
        String sqlRole = "SELECT role_id FROM ext.users_ehr WHERE user_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sqlRole)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    session.setAttribute("roleId", rs.getInt("role_id"));
                }
            }
        }

        // Lấy danh sách chức năng
        String sqlPerm = """
            SELECT pq.ma_chuc_nang
            FROM ext.phan_quyen pq
            JOIN ext.users_ehr u ON pq.ma_nhom = u.role_id
            WHERE u.user_id    = ?
              AND pq.quyen_xem = true
            """;

        Set<String> pages = new HashSet<>();
        try (PreparedStatement ps = conn.prepareStatement(sqlPerm)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next())
                    pages.add(rs.getString("ma_chuc_nang").toUpperCase());
            }
        }
        session.setAttribute("pages", pages);

        System.out.println("[PermissionHelper] userId=" + userId
            + " | roleId=" + session.getAttribute("roleId")
            + " | vaiTro=[" + session.getAttribute("vaiTro") + "]"
            + " | isAdmin=" + isAdmin(session)
            + " | pages=" + pages);
    }

    @SuppressWarnings("unchecked")
    public static boolean canAccess(HttpSession session, String maTrang) {
        if (session == null) return false;
        if (isAdmin(session)) return true;
        Set<String> pages = (Set<String>) session.getAttribute("pages");
        return pages != null && pages.contains(maTrang.toUpperCase());
    }

    /** Kiểm tra theo roleId (integer) — không phụ thuộc tên nhóm */
    public static boolean isAdmin(HttpSession session) {
        if (session == null) return false;
        Object roleId = session.getAttribute("roleId");
        if (roleId == null) return false;
        try {
            return ADMIN_ROLE_IDS.contains(Integer.parseInt(roleId.toString()));
        } catch (NumberFormatException e) {
            return false;
        }
    }
}