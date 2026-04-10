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

@WebServlet("/khoa-phong")
public class KhoaPhongServlet extends HttpServlet {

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
            case "list"   -> danhSachKhoa(request, response);
            case "edit"   -> showFormSua(request, response);
            case "delete" -> xoaKhoa(request, response);
            default       -> danhSachKhoa(request, response);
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
            case "insert" -> themKhoa(request, response);
            case "update" -> suaKhoa(request, response);
            default       -> danhSachKhoa(request, response);
        }
    }

    private void danhSachKhoa(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Object[]> list = new ArrayList<>();
        String sql = "SELECT ma_khoa, ten_khoa, loai_khoa FROM ext.khoa_phong ORDER BY ma_khoa";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                list.add(new Object[]{
                    rs.getInt("ma_khoa"),
                    rs.getString("ten_khoa"),
                    rs.getString("loai_khoa")
                });
            }
        } catch (SQLException e) {
            request.setAttribute("errorMessage", "Lỗi tải danh sách khoa: " + e.getMessage());
        }

        request.setAttribute("danhSachKhoa", list);
        request.getRequestDispatcher("danh_sach_khoa.jsp")
               .forward(request, response);
    }

    private void showFormSua(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String maKhoaStr = request.getParameter("maKhoa");
        if (maKhoaStr == null) {
            response.sendRedirect(request.getContextPath() + "/khoa-phong");
            return;
        }

        String sql = "SELECT ma_khoa, ten_khoa, loai_khoa FROM ext.khoa_phong WHERE ma_khoa = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, Integer.parseInt(maKhoaStr));
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    request.setAttribute("maKhoa",   rs.getInt("ma_khoa"));
                    request.setAttribute("tenKhoa",  rs.getString("ten_khoa"));
                    request.setAttribute("loaiKhoa", rs.getString("loai_khoa"));
                }
            }
        } catch (SQLException | NumberFormatException e) {
            request.setAttribute("errorMessage", "Lỗi tải thông tin khoa: " + e.getMessage());
        }

        danhSachKhoa(request, response);
    }

    private void themKhoa(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String tenKhoa  = request.getParameter("tenKhoa");
        String loaiKhoa = request.getParameter("loaiKhoa");

        if (tenKhoa == null || tenKhoa.isBlank()) {
            request.setAttribute("errorMessage", "Tên khoa không được để trống.");
            danhSachKhoa(request, response);
            return;
        }

        String sql = "INSERT INTO ext.khoa_phong (ten_khoa, loai_khoa) VALUES (?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, tenKhoa.trim());
            ps.setString(2, loaiKhoa != null ? loaiKhoa.trim() : null);
            ps.executeUpdate();
            request.setAttribute("successMessage", "Thêm khoa phòng thành công.");

        } catch (SQLException e) {
            request.setAttribute("errorMessage", "Lỗi thêm khoa: " + e.getMessage());
        }

        danhSachKhoa(request, response);
    }

    private void suaKhoa(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String maKhoaStr = request.getParameter("maKhoa");
        String tenKhoa   = request.getParameter("tenKhoa");
        String loaiKhoa  = request.getParameter("loaiKhoa");

        if (maKhoaStr == null || tenKhoa == null || tenKhoa.isBlank()) {
            request.setAttribute("errorMessage", "Dữ liệu không hợp lệ.");
            danhSachKhoa(request, response);
            return;
        }

        String sql = "UPDATE ext.khoa_phong SET ten_khoa = ?, loai_khoa = ? WHERE ma_khoa = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, tenKhoa.trim());
            ps.setString(2, loaiKhoa != null ? loaiKhoa.trim() : null);
            ps.setInt(3, Integer.parseInt(maKhoaStr));
            ps.executeUpdate();
            request.setAttribute("successMessage", "Cập nhật khoa phòng thành công.");

        } catch (SQLException | NumberFormatException e) {
            request.setAttribute("errorMessage", "Lỗi cập nhật khoa: " + e.getMessage());
        }

        danhSachKhoa(request, response);
    }

    private void xoaKhoa(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String maKhoaStr = request.getParameter("maKhoa");
        if (maKhoaStr == null) {
            response.sendRedirect(request.getContextPath() + "/khoa-phong");
            return;
        }

        String sql = "DELETE FROM ext.khoa_phong WHERE ma_khoa = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, Integer.parseInt(maKhoaStr));
            ps.executeUpdate();
            request.setAttribute("successMessage", "Xóa khoa phòng thành công.");

        } catch (SQLException e) {
            if (e.getSQLState() != null && e.getSQLState().startsWith("23")) {
                request.setAttribute("errorMessage",
                    "Không thể xóa: Khoa này đang có nhân viên hoặc dữ liệu liên quan.");
            } else {
                request.setAttribute("errorMessage", "Lỗi xóa khoa: " + e.getMessage());
            }
        } catch (NumberFormatException e) {
            request.setAttribute("errorMessage", "Mã khoa không hợp lệ.");
        }

        danhSachKhoa(request, response);
    }
}