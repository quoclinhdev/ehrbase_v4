package controller;

import java.io.IOException;
import java.sql.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import util.DBConnection;
import util.PermissionHelper;

@WebServlet("/LoginServlet")
public class LoginServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("login.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("password");

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            if (conn == null) {
                request.setAttribute("error", "Không thể kết nối cơ sở dữ liệu!");
                forward(request, response);
                return;
            }

            String sql = "SELECT u.user_id, u.full_name, u.role_id, u.trang_thai, nq.ten_nhom " +
                         "FROM ext.users_ehr u " +
                         "JOIN ext.nhom_quyen nq ON u.role_id = nq.ma_nhom " +
                         "WHERE u.username      = ? " +
                         "  AND u.user_password = ? ";

            ps = conn.prepareStatement(sql);
            ps.setString(1, username);
            ps.setString(2, password);
            rs = ps.executeQuery();

            if (rs.next()) {

                // ✅ trang_thai = "1" → hoạt động, "0" → bị khóa
                String trangThai = rs.getString("trang_thai");
                if (trangThai == null || !trangThai.equals("1")) {
                    request.setAttribute("error", "Tài khoản đã bị khóa. Vui lòng liên hệ quản trị viên!");
                    forward(request, response);
                    return;
                }

                // ✅ Tài khoản hợp lệ → tạo session
                HttpSession session = request.getSession(true);

                int userId = rs.getInt("user_id");
                int roleId = rs.getInt("role_id");

                session.setAttribute("userId",     userId);
                session.setAttribute("maNhanVien", userId);
                session.setAttribute("hoTen",      rs.getString("full_name"));
                session.setAttribute("vaiTro",     rs.getString("ten_nhom"));
                session.setAttribute("roleId",     roleId);

                // Load danh sách chức năng được phép
                PermissionHelper.loadPermissions(session, userId, conn);

                response.sendRedirect(request.getContextPath() + "/dashboard.jsp");

            } else {
                request.setAttribute("error", "Sai tên đăng nhập hoặc mật khẩu!");
                forward(request, response);
            }

        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "Lỗi hệ thống: " + e.getMessage());
            forward(request, response);

        } finally {
            try { if (rs   != null) rs.close();  } catch (Exception ignored) {}
            try { if (ps   != null) ps.close();  } catch (Exception ignored) {}
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }
    }

    private void forward(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {
        req.getRequestDispatcher("login.jsp").forward(req, res);
    }
}