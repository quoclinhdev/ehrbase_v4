package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import util.DBConnection;

import java.io.IOException;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/tai-khoan")
public class TaiKhoanServlet extends HttpServlet {

    private boolean kiemTraSession(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return false;
        }
        return true;
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!kiemTraSession(request, response)) return;

        String action = request.getParameter("action");
        if (action == null) action = "list";

        switch (action) {
            case "list"          -> danhSachTaiKhoan(request, response);
            case "edit"          -> showFormSua(request, response);
            case "delete"        -> xoaTaiKhoan(request, response);
            case "toggleStatus"  -> doiTrangThai(request, response);  // ✅ đã hỗ trợ
            case "resetPassword" -> resetMatKhau(request, response);
            default              -> danhSachTaiKhoan(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!kiemTraSession(request, response)) return;
        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");
        if (action == null) action = "";

        switch (action) {
            case "insert"     -> themTaiKhoan(request, response);
            case "update"     -> suaTaiKhoan(request, response);
            case "doiMatKhau" -> doiMatKhau(request, response);
            default           -> danhSachTaiKhoan(request, response);
        }
    }

    // ── Helpers ────────────────────────────────────────────────

    private List<Object[]> layNhanVienChuaCoTK(Connection conn) throws SQLException {
        List<Object[]> list = new ArrayList<>();
        String sql = """
            SELECT nv.ma_nhan_vien, nv.ho_ten, kp.ten_khoa
            FROM ext.nhan_vien nv
            LEFT JOIN ext.khoa_phong kp ON nv.ma_khoa = kp.ma_khoa
            WHERE nv.ma_nhan_vien NOT IN (
                SELECT user_id FROM ext.users_ehr WHERE user_id IS NOT NULL
            )
            ORDER BY nv.ho_ten
            """;
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new Object[]{
                    rs.getInt("ma_nhan_vien"),
                    rs.getString("ho_ten"),
                    rs.getString("ten_khoa")
                });
            }
        }
        return list;
    }

    private List<Object[]> layNhomQuyen(Connection conn) throws SQLException {
        List<Object[]> list = new ArrayList<>();
        String sql = "SELECT ma_nhom, ten_nhom FROM ext.nhom_quyen ORDER BY ma_nhom";
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new Object[]{ rs.getInt("ma_nhom"), rs.getString("ten_nhom") });
            }
        }
        return list;
    }

    private List<Object[]> layDanhSachTaiKhoan(Connection conn) throws SQLException {
        List<Object[]> list = new ArrayList<>();
        String sql = """
            SELECT u.user_id, u.username, u.full_name, u.role_id,
                   u.trang_thai, nq.ten_nhom
            FROM ext.users_ehr u
            JOIN ext.nhom_quyen nq ON u.role_id = nq.ma_nhom
            ORDER BY u.user_id DESC
            """;
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new Object[]{
                    rs.getInt("user_id"),       // [0] id
                    rs.getString("username"),    // [1] tên đăng nhập
                    rs.getInt("trang_thai"),     // [2] trạng thái ✅ đọc từ DB
                    rs.getString("full_name"),   // [3] họ tên
                    rs.getInt("user_id"),        // [4] ma_nhan_vien
                    rs.getString("ten_nhom"),    // [5] tên nhóm
                    ""                          // [6] ten_khoa
                });
            }
        }
        return list;
    }

    // ── Danh sách ──────────────────────────────────────────────
    private void danhSachTaiKhoan(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try (Connection conn = DBConnection.getConnection()) {
            request.setAttribute("danhSachTaiKhoan",  layDanhSachTaiKhoan(conn));
            request.setAttribute("danhSachNhanVien",  layNhanVienChuaCoTK(conn));
            request.setAttribute("danhSachNhomQuyen", layNhomQuyen(conn));
        } catch (SQLException e) {
            request.setAttribute("errorMessage", "Lỗi tải danh sách: " + e.getMessage());
        }
        request.getRequestDispatcher("danh_sach_taikhoan.jsp")
               .forward(request, response);
    }

    // ── Hiện form sửa ──────────────────────────────────────────
    private void showFormSua(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        if (idStr == null) {
            response.sendRedirect(request.getContextPath() + "/tai-khoan");
            return;
        }

        try (Connection conn = DBConnection.getConnection()) {
            String sql = """
                SELECT user_id, username, full_name, role_id, trang_thai
                FROM ext.users_ehr
                WHERE user_id = ?
                """;
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, Integer.parseInt(idStr));
                try (ResultSet rs = ps.executeQuery()) {
                    if (rs.next()) {
                        request.setAttribute("idTaiKhoan",    rs.getInt("user_id"));
                        request.setAttribute("tenDangNhap",   rs.getString("username"));
                        request.setAttribute("trangThai",     rs.getInt("trang_thai"));
                        request.setAttribute("maNhom",        rs.getInt("role_id"));
                        request.setAttribute("hoTenNhanVien", rs.getString("full_name"));
                    }
                }
            }
            request.setAttribute("danhSachTaiKhoan",  layDanhSachTaiKhoan(conn));
            request.setAttribute("danhSachNhomQuyen", layNhomQuyen(conn));
            request.setAttribute("danhSachNhanVien",  layNhanVienChuaCoTK(conn));

        } catch (SQLException | NumberFormatException e) {
            request.setAttribute("errorMessage", "Lỗi tải thông tin: " + e.getMessage());
        }

        request.getRequestDispatcher("danh_sach_taikhoan.jsp")
               .forward(request, response);
    }

    // ── Thêm tài khoản ─────────────────────────────────────────
    private void themTaiKhoan(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username  = request.getParameter("tenDangNhap");
        String matKhau   = request.getParameter("matKhau");
        String maNVStr   = request.getParameter("maNhanVien");
        String maNhomStr = request.getParameter("maNhom");

        System.out.println("=== DEBUG themTaiKhoan ===");
        System.out.println("tenDangNhap = [" + username + "]");
        System.out.println("maNhanVien  = [" + maNVStr + "]");
        System.out.println("maNhom      = [" + maNhomStr + "]");

        if (username == null || username.isBlank()) {
            request.setAttribute("errorMessage", "Vui lòng nhập tên đăng nhập.");
            danhSachTaiKhoan(request, response); return;
        }
        if (matKhau == null || matKhau.isBlank()) {
            request.setAttribute("errorMessage", "Vui lòng nhập mật khẩu.");
            danhSachTaiKhoan(request, response); return;
        }
        if (maNVStr == null || maNVStr.isBlank()) {
            request.setAttribute("errorMessage", "Vui lòng chọn nhân viên.");
            danhSachTaiKhoan(request, response); return;
        }
        if (maNhomStr == null || maNhomStr.isBlank()) {
            request.setAttribute("errorMessage", "Vui lòng chọn nhóm quyền.");
            danhSachTaiKhoan(request, response); return;
        }

        // Lấy ho_ten từ nhan_vien
        String fullName = username.trim();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(
                     "SELECT ho_ten FROM ext.nhan_vien WHERE ma_nhan_vien = ?")) {
            ps.setInt(1, Integer.parseInt(maNVStr));
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) fullName = rs.getString("ho_ten");
            }
        } catch (SQLException | NumberFormatException e) {
            System.out.println("Không lấy được ho_ten: " + e.getMessage());
        }

        // INSERT vào users_ehr
        String sql = """
            INSERT INTO ext.users_ehr (username, user_password, full_name, role_id, trang_thai)
            VALUES (?, ?, ?, ?, 1)
            """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, username.trim());
            ps.setString(2, matKhau);
            ps.setString(3, fullName);
            ps.setInt(4, Integer.parseInt(maNhomStr));
            ps.executeUpdate();

            request.setAttribute("successMessage",
                "✅ Tạo tài khoản '" + username.trim() + "' thành công!");

        } catch (SQLException e) {
            System.out.println("SQLState=[" + e.getSQLState() + "] msg=" + e.getMessage());
            if ("23505".equals(e.getSQLState())) {
                request.setAttribute("errorMessage",
                    "Tên đăng nhập '" + username.trim() + "' đã tồn tại.");
            } else if ("23502".equals(e.getSQLState())) {
                request.setAttribute("errorMessage",
                    "Thiếu dữ liệu bắt buộc: " + e.getMessage());
            } else if ("23503".equals(e.getSQLState())) {
                request.setAttribute("errorMessage", "Nhóm quyền không hợp lệ.");
            } else {
                request.setAttribute("errorMessage",
                    "Lỗi [" + e.getSQLState() + "]: " + e.getMessage());
            }
        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "Dữ liệu số không hợp lệ.");
        }

        danhSachTaiKhoan(request, response);
    }

    // ── Sửa nhóm quyền ─────────────────────────────────────────
    private void suaTaiKhoan(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr     = request.getParameter("idTaiKhoan");
        String maNhomStr = request.getParameter("maNhom");

        if (idStr == null || maNhomStr == null) {
            request.setAttribute("errorMessage", "Dữ liệu không hợp lệ.");
            danhSachTaiKhoan(request, response);
            return;
        }

        String sql = "UPDATE ext.users_ehr SET role_id = ? WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, Integer.parseInt(maNhomStr));
            ps.setInt(2, Integer.parseInt(idStr));
            ps.executeUpdate();
            request.setAttribute("successMessage", "Cập nhật nhóm quyền thành công.");
        } catch (SQLException | NumberFormatException e) {
            request.setAttribute("errorMessage", "Lỗi cập nhật: " + e.getMessage());
        }

        danhSachTaiKhoan(request, response);
    }

    // ── Đổi mật khẩu ───────────────────────────────────────────
    private void doiMatKhau(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr      = request.getParameter("idTaiKhoan");
        String matKhauMoi = request.getParameter("matKhauMoi");

        if (idStr == null || matKhauMoi == null || matKhauMoi.isBlank()) {
            request.setAttribute("errorMessage", "Mật khẩu mới không được để trống.");
            danhSachTaiKhoan(request, response);
            return;
        }

        String sql = "UPDATE ext.users_ehr SET user_password = ? WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, matKhauMoi);
            ps.setInt(2, Integer.parseInt(idStr));
            ps.executeUpdate();
            request.setAttribute("successMessage", "Đổi mật khẩu thành công.");
        } catch (SQLException | NumberFormatException e) {
            request.setAttribute("errorMessage", "Lỗi đổi mật khẩu: " + e.getMessage());
        }

        danhSachTaiKhoan(request, response);
    }

    // ── Reset mật khẩu về 123456 ───────────────────────────────
    private void resetMatKhau(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        if (idStr == null) {
            response.sendRedirect(request.getContextPath() + "/tai-khoan");
            return;
        }

        String sql = "UPDATE ext.users_ehr SET user_password = '123456' WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, Integer.parseInt(idStr));
            ps.executeUpdate();
            request.setAttribute("successMessage", "Reset mật khẩu về '123456' thành công.");
        } catch (SQLException | NumberFormatException e) {
            request.setAttribute("errorMessage", "Lỗi reset mật khẩu: " + e.getMessage());
        }

        danhSachTaiKhoan(request, response);
    }

    // ── Kích hoạt / Khóa ✅ ────────────────────────────────────
    private void doiTrangThai(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        if (idStr == null) {
            response.sendRedirect(request.getContextPath() + "/tai-khoan");
            return;
        }

        // Không cho khóa tài khoản đang đăng nhập
        HttpSession session = request.getSession(false);
        if (session != null
                && idStr.equals(String.valueOf(session.getAttribute("userId")))) {
            request.setAttribute("errorMessage", "Không thể khóa tài khoản đang đăng nhập.");
            danhSachTaiKhoan(request, response);
            return;
        }

        String sqlSelect = "SELECT trang_thai FROM ext.users_ehr WHERE user_id = ?";
        String sqlUpdate = "UPDATE ext.users_ehr SET trang_thai = ? WHERE user_id = ?";

        try (Connection conn = DBConnection.getConnection()) {
            int trangThaiMoi;

            // Đọc trạng thái hiện tại
            try (PreparedStatement ps = conn.prepareStatement(sqlSelect)) {
                ps.setInt(1, Integer.parseInt(idStr));
                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) {
                        request.setAttribute("errorMessage", "Không tìm thấy tài khoản.");
                        danhSachTaiKhoan(request, response);
                        return;
                    }
                    trangThaiMoi = rs.getInt("trang_thai") == 1 ? 0 : 1;
                }
            }

            // Cập nhật ngược lại
            try (PreparedStatement ps = conn.prepareStatement(sqlUpdate)) {
                ps.setInt(1, trangThaiMoi);
                ps.setInt(2, Integer.parseInt(idStr));
                ps.executeUpdate();
            }

            request.setAttribute("successMessage",
                trangThaiMoi == 1 ? "✅ Tài khoản đã được kích hoạt." : "🔒 Tài khoản đã bị khóa.");

        } catch (SQLException | NumberFormatException e) {
            request.setAttribute("errorMessage", "Lỗi thay đổi trạng thái: " + e.getMessage());
        }

        danhSachTaiKhoan(request, response);
    }

    // ── Xóa ────────────────────────────────────────────────────
    private void xoaTaiKhoan(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        if (idStr == null) {
            response.sendRedirect(request.getContextPath() + "/tai-khoan");
            return;
        }

        HttpSession session = request.getSession(false);
        if (session != null
                && idStr.equals(String.valueOf(session.getAttribute("userId")))) {
            request.setAttribute("errorMessage", "Không thể xóa tài khoản đang đăng nhập.");
            danhSachTaiKhoan(request, response);
            return;
        }

        String sql = "DELETE FROM ext.users_ehr WHERE user_id = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, Integer.parseInt(idStr));
            ps.executeUpdate();
            request.setAttribute("successMessage", "Xóa tài khoản thành công.");
        } catch (SQLException e) {
            request.setAttribute("errorMessage", "Lỗi xóa tài khoản: " + e.getMessage());
        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "ID không hợp lệ.");
        }

        danhSachTaiKhoan(request, response);
    }
}