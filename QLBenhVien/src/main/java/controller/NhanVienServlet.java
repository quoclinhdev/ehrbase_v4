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

@WebServlet("/nhan-vien")
public class NhanVienServlet extends HttpServlet {

    private boolean kiemTraSession(HttpServletRequest request, HttpServletResponse response) throws IOException {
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
            case "list"    -> danhSachNhanVien(request, response);
            case "edit"    -> showFormSua(request, response);
            case "delete"  -> xoaNhanVien(request, response);
            case "timkiem" -> timKiemNhanVien(request, response);
            default        -> danhSachNhanVien(request, response);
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
            case "insert" -> themNhanVien(request, response);
            case "update" -> suaNhanVien(request, response);
            default       -> danhSachNhanVien(request, response);
        }
    }

    // ── Helper: fill dropdown khoa ─────────────────────────────
    private List<Object[]> layDanhSachKhoa(Connection conn) throws SQLException {
        List<Object[]> list = new ArrayList<>();
        String sql = "SELECT ma_khoa, ten_khoa FROM ext.khoa_phong ORDER BY ten_khoa";
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new Object[]{ rs.getInt("ma_khoa"), rs.getString("ten_khoa") });
            }
        }
        return list;
    }

    // ── Danh sách ──────────────────────────────────────────────
    private void danhSachNhanVien(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String sql = """
            SELECT nv.ma_nhan_vien, nv.ho_ten, nv.ngay_sinh, nv.gioi_tinh,
                   nv.sdt, nv.chuc_vu, kp.ten_khoa, nv.ma_khoa
            FROM ext.nhan_vien nv
            LEFT JOIN ext.khoa_phong kp ON nv.ma_khoa = kp.ma_khoa
            ORDER BY nv.ma_nhan_vien DESC
            """;

        List<Object[]> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(new Object[]{
                    rs.getInt("ma_nhan_vien"),
                    rs.getString("ho_ten"),
                    rs.getDate("ngay_sinh"),
                    rs.getString("gioi_tinh"),
                    rs.getString("sdt"),
                    rs.getString("chuc_vu"),
                    rs.getString("ten_khoa"),
                    rs.getObject("ma_khoa")
                });
            }
            request.setAttribute("danhSachKhoa", layDanhSachKhoa(conn));

        } catch (SQLException e) {
            request.setAttribute("errorMessage", "Lỗi tải danh sách nhân viên: " + e.getMessage());
        }

        request.setAttribute("danhSachNhanVien", list);
        request.getRequestDispatcher("danh_sach_nhanvien.jsp")
               .forward(request, response);
    }

    // ── Tìm kiếm ───────────────────────────────────────────────
    private void timKiemNhanVien(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String keyword   = request.getParameter("keyword");
        String maKhoaStr = request.getParameter("maKhoa");

        StringBuilder sql = new StringBuilder("""
            SELECT nv.ma_nhan_vien, nv.ho_ten, nv.ngay_sinh, nv.gioi_tinh,
                   nv.sdt, nv.chuc_vu, kp.ten_khoa, nv.ma_khoa
            FROM ext.nhan_vien nv
            LEFT JOIN ext.khoa_phong kp ON nv.ma_khoa = kp.ma_khoa
            WHERE 1=1
            """);
        List<Object> params = new ArrayList<>();

        if (keyword != null && !keyword.isBlank()) {
            sql.append(" AND (nv.ho_ten ILIKE ? OR nv.sdt ILIKE ?)");
            params.add("%" + keyword.trim() + "%");
            params.add("%" + keyword.trim() + "%");
        }
        if (maKhoaStr != null && !maKhoaStr.isBlank()) {
            sql.append(" AND nv.ma_khoa = ?");
            params.add(Integer.parseInt(maKhoaStr));
        }
        sql.append(" ORDER BY nv.ho_ten LIMIT 50");

        List<Object[]> list = new ArrayList<>();
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) ps.setObject(i + 1, params.get(i));

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new Object[]{
                        rs.getInt("ma_nhan_vien"),
                        rs.getString("ho_ten"),
                        rs.getDate("ngay_sinh"),
                        rs.getString("gioi_tinh"),
                        rs.getString("sdt"),
                        rs.getString("chuc_vu"),
                        rs.getString("ten_khoa"),
                        rs.getObject("ma_khoa")
                    });
                }
            }
            request.setAttribute("danhSachKhoa", layDanhSachKhoa(conn));

        } catch (SQLException | NumberFormatException e) {
            request.setAttribute("errorMessage", "Lỗi tìm kiếm: " + e.getMessage());
        }

        request.setAttribute("danhSachNhanVien", list);
        request.setAttribute("keyword", keyword);
        request.setAttribute("maKhoaFilter", maKhoaStr);
        request.getRequestDispatcher("danh_sach_nhanvien.jsp")
               .forward(request, response);
    }

    // ── Hiện form sửa ──────────────────────────────────────────
    private void showFormSua(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String maNVStr = request.getParameter("maNV");
        if (maNVStr == null) {
            response.sendRedirect(request.getContextPath() + "/nhan-vien");
            return;
        }

        String sql = """
            SELECT ma_nhan_vien, ho_ten, ngay_sinh, gioi_tinh, sdt, ma_khoa, chuc_vu
            FROM ext.nhan_vien WHERE ma_nhan_vien = ?
            """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, Integer.parseInt(maNVStr));
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    request.setAttribute("maNV",     rs.getInt("ma_nhan_vien"));
                    request.setAttribute("hoTen",    rs.getString("ho_ten"));
                    request.setAttribute("ngaySinh", rs.getDate("ngay_sinh"));
                    request.setAttribute("gioiTinh", rs.getString("gioi_tinh"));
                    request.setAttribute("sdt",      rs.getString("sdt"));
                    request.setAttribute("maKhoa",   rs.getObject("ma_khoa"));
                    request.setAttribute("chucVu",   rs.getString("chuc_vu"));
                }
            }
            request.setAttribute("danhSachKhoa", layDanhSachKhoa(conn));

        } catch (SQLException | NumberFormatException e) {
            request.setAttribute("errorMessage", "Lỗi tải thông tin nhân viên: " + e.getMessage());
        }

        // Load danh sách để hiển thị bảng bên phải
        List<Object[]> list = new ArrayList<>();
        String sqlList = """
            SELECT nv.ma_nhan_vien, nv.ho_ten, nv.ngay_sinh, nv.gioi_tinh,
                   nv.sdt, nv.chuc_vu, kp.ten_khoa, nv.ma_khoa
            FROM ext.nhan_vien nv
            LEFT JOIN ext.khoa_phong kp ON nv.ma_khoa = kp.ma_khoa
            ORDER BY nv.ma_nhan_vien DESC
            """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sqlList);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new Object[]{
                    rs.getInt("ma_nhan_vien"), rs.getString("ho_ten"),
                    rs.getDate("ngay_sinh"),   rs.getString("gioi_tinh"),
                    rs.getString("sdt"),       rs.getString("chuc_vu"),
                    rs.getString("ten_khoa"),  rs.getObject("ma_khoa")
                });
            }
        } catch (SQLException e) { /* đã có danh sách khoa rồi, bỏ qua */ }

        request.setAttribute("danhSachNhanVien", list);
        request.getRequestDispatcher("danh_sach_nhanvien.jsp")
               .forward(request, response);
    }

    // ── Thêm ───────────────────────────────────────────────────
    private void themNhanVien(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String hoTen     = request.getParameter("hoTen");
        String ngaySinh  = request.getParameter("ngaySinh");
        String gioiTinh  = request.getParameter("gioiTinh");
        String sdt       = request.getParameter("sdt");
        String maKhoaStr = request.getParameter("maKhoa");
        String chucVu    = request.getParameter("chucVu");

        if (hoTen == null || hoTen.isBlank()) {
            request.setAttribute("errorMessage", "Họ tên không được để trống.");
            danhSachNhanVien(request, response);
            return;
        }

        String sql = """
            INSERT INTO ext.nhan_vien (ho_ten, ngay_sinh, gioi_tinh, sdt, ma_khoa, chuc_vu)
            VALUES (?, ?, ?, ?, ?, ?)
            """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, hoTen.trim());
            ps.setDate(2, (ngaySinh != null && !ngaySinh.isBlank()) ? Date.valueOf(ngaySinh) : null);
            ps.setString(3, gioiTinh);
            ps.setString(4, sdt);
            ps.setObject(5, (maKhoaStr != null && !maKhoaStr.isBlank()) ? Integer.parseInt(maKhoaStr) : null);
            ps.setString(6, chucVu);
            ps.executeUpdate();
            request.setAttribute("successMessage", "Thêm nhân viên thành công.");

        } catch (SQLException | NumberFormatException e) {
            request.setAttribute("errorMessage", "Lỗi thêm nhân viên: " + e.getMessage());
        }

        danhSachNhanVien(request, response);
    }

    // ── Sửa ────────────────────────────────────────────────────
    private void suaNhanVien(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String maNVStr   = request.getParameter("maNV");
        String hoTen     = request.getParameter("hoTen");
        String ngaySinh  = request.getParameter("ngaySinh");
        String gioiTinh  = request.getParameter("gioiTinh");
        String sdt       = request.getParameter("sdt");
        String maKhoaStr = request.getParameter("maKhoa");
        String chucVu    = request.getParameter("chucVu");

        if (maNVStr == null || hoTen == null || hoTen.isBlank()) {
            request.setAttribute("errorMessage", "Dữ liệu không hợp lệ.");
            danhSachNhanVien(request, response);
            return;
        }

        String sql = """
            UPDATE ext.nhan_vien
            SET ho_ten = ?, ngay_sinh = ?, gioi_tinh = ?, sdt = ?, ma_khoa = ?, chuc_vu = ?
            WHERE ma_nhan_vien = ?
            """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, hoTen.trim());
            ps.setDate(2, (ngaySinh != null && !ngaySinh.isBlank()) ? Date.valueOf(ngaySinh) : null);
            ps.setString(3, gioiTinh);
            ps.setString(4, sdt);
            ps.setObject(5, (maKhoaStr != null && !maKhoaStr.isBlank()) ? Integer.parseInt(maKhoaStr) : null);
            ps.setString(6, chucVu);
            ps.setInt(7, Integer.parseInt(maNVStr));
            ps.executeUpdate();
            request.setAttribute("successMessage", "Cập nhật nhân viên thành công.");

        } catch (SQLException | NumberFormatException e) {
            request.setAttribute("errorMessage", "Lỗi cập nhật nhân viên: " + e.getMessage());
        }

        danhSachNhanVien(request, response);
    }

    // ── Xóa ────────────────────────────────────────────────────
    private void xoaNhanVien(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String maNVStr = request.getParameter("maNV");
        if (maNVStr == null) {
            response.sendRedirect(request.getContextPath() + "/nhan-vien");
            return;
        }

        String sql = "DELETE FROM ext.nhan_vien WHERE ma_nhan_vien = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, Integer.parseInt(maNVStr));
            ps.executeUpdate();
            request.setAttribute("successMessage", "Xóa nhân viên thành công.");

        } catch (SQLException e) {
            if (e.getSQLState() != null && e.getSQLState().startsWith("23")) {
                request.setAttribute("errorMessage",
                    "Không thể xóa: Nhân viên này đang có tài khoản hoặc dữ liệu liên quan.");
            } else {
                request.setAttribute("errorMessage", "Lỗi xóa nhân viên: " + e.getMessage());
            }
        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "Mã nhân viên không hợp lệ.");
        }

        danhSachNhanVien(request, response);
    }
}