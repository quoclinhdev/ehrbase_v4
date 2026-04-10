package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import util.DBConnection;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/DanhMucThuocServlet")
public class DanhMucThuocServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // --- Inner Class: Thuoc ---
    public static class Thuoc {
        private int maThuoc;
        private String tenThuoc;
        private String hoatChat;
        private String donViTinh;
        private double donGia;
        private int soLuongTon;

        public Thuoc(int maThuoc, String tenThuoc, String hoatChat, String donViTinh, double donGia, int soLuongTon) {
            this.maThuoc = maThuoc;
            this.tenThuoc = tenThuoc;
            this.hoatChat = hoatChat;
            this.donViTinh = donViTinh;
            this.donGia = donGia;
            this.soLuongTon = soLuongTon;
        }

        // Getters
        public int getMaThuoc() { return maThuoc; }
        public String getTenThuoc() { return tenThuoc; }
        public String getHoatChat() { return hoatChat; }
        public String getDonViTinh() { return donViTinh; }
        public double getDonGia() { return donGia; }
        public int getSoLuongTon() { return soLuongTon; }
    }

    // --- doGet: Xử lý hiển thị, xóa, form sửa ---
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null) action = "list";

        try {
            switch (action) {
                case "list":
                    listThuoc(request, response);
                    break;
                case "edit":
                    showEditForm(request, response);
                    break;
                case "delete":
                    deleteThuoc(request, response);
                    break;
                default:
                    listThuoc(request, response);
                    break;
            }
        } catch (SQLException ex) {
            throw new ServletException("Lỗi cơ sở dữ liệu khi xử lý GET: " + ex.getMessage(), ex);
        }
    }

    // --- doPost: Xử lý thêm mới, cập nhật ---
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        try {
            if ("insert".equals(action)) {
                insertThuoc(request, response);
            } else if ("update".equals(action)) {
                updateThuoc(request, response);
            } else {
                // Action không hợp lệ
                request.setAttribute("error", "Action không hợp lệ");
                listThuoc(request, response);
            }
        } catch (Exception ex) {
            // Bắt tất cả lỗi (SQLException, NumberFormatException, v.v.)
            String errorMessage = "Lỗi hệ thống: " + ex.getMessage();
            
            if (ex instanceof SQLException) {
                errorMessage = "Lỗi SQL: " + ex.getMessage();
            } else if (ex instanceof NumberFormatException) {
                errorMessage = "Dữ liệu nhập vào không đúng định dạng số!";
            }

            request.setAttribute("error", errorMessage);
            
            // --- FIX QUAN TRỌNG Ở ĐÂY ---
            // Gọi listThuoc để tải lại danh sách kèm thông báo lỗi.
            // Phải bọc trong try-catch vì listThuoc ném SQLException.
            try {
                listThuoc(request, response);
            } catch (SQLException e) {
                // Nếu load danh sách cũng lỗi thì bó tay, ném ra ServletException
                throw new ServletException("Lỗi nghiêm trọng: Không thể tải danh sách thuốc sau khi thao tác thất bại.", e);
            }
        }
    }

    // --- Các hàm xử lý DB ---

    private void listThuoc(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        List<Thuoc> list = new ArrayList<>();
        String sql = "SELECT ma_thuoc, ten_thuoc, hoat_chat, don_vi_tinh, don_gia, so_luong_ton " +
                     "FROM thuoc ORDER BY ten_thuoc";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new Thuoc(
                        rs.getInt("ma_thuoc"),
                        rs.getString("ten_thuoc"),
                        rs.getString("hoat_chat"),
                        rs.getString("don_vi_tinh"),
                        rs.getDouble("don_gia"),
                        rs.getInt("so_luong_ton")
                ));
            }
        }

        request.setAttribute("danhSachThuoc", list);
        request.getRequestDispatcher("quanly_danhmuc_thuoc.jsp").forward(request, response);
    }

    private void showEditForm(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        // Cần kiểm tra null hoặc empty cho parameter để tránh lỗi NumberFormat
        String idStr = request.getParameter("maThuoc");
        if(idStr == null || idStr.isEmpty()) {
             response.sendRedirect("DanhMucThuocServlet?action=list");
             return;
        }
        
        int maThuoc = Integer.parseInt(idStr);
        Thuoc thuoc = null;

        String sql = "SELECT * FROM thuoc WHERE ma_thuoc = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maThuoc);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    thuoc = new Thuoc(
                            rs.getInt("ma_thuoc"),
                            rs.getString("ten_thuoc"),
                            rs.getString("hoat_chat"),
                            rs.getString("don_vi_tinh"),
                            rs.getDouble("don_gia"),
                            rs.getInt("so_luong_ton")
                    );
                }
            }
        }

        request.setAttribute("thuoc", thuoc);
        request.getRequestDispatcher("sua_danhmuc_thuoc.jsp").forward(request, response);
    }

    private void insertThuoc(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        String tenThuoc = request.getParameter("tenThuoc").trim();
        String hoatChat = request.getParameter("hoatChat");
        String donViTinh = request.getParameter("donViTinh");
        
        // Có thể ném NumberFormatException tại đây, doPost sẽ bắt
        double donGia = Double.parseDouble(request.getParameter("donGia"));
        int soLuongTon = Integer.parseInt(request.getParameter("soLuongTon"));

        if (tenThuoc.isEmpty()) {
            // Ném ngoại lệ để doPost bắt và hiển thị lỗi
            throw new SQLException("Tên thuốc không được để trống!");
        }

        String sql = "INSERT INTO thuoc (ten_thuoc, hoat_chat, don_vi_tinh, don_gia, so_luong_ton) VALUES (?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, tenThuoc);
            ps.setString(2, hoatChat);
            ps.setString(3, donViTinh);
            ps.setDouble(4, donGia);
            ps.setInt(5, soLuongTon);
            ps.executeUpdate();
        }

        request.getSession().setAttribute("success", "Thêm thuốc thành công!");
        response.sendRedirect("DanhMucThuocServlet?action=list");
    }

    private void updateThuoc(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        int maThuoc = Integer.parseInt(request.getParameter("maThuoc"));
        String tenThuoc = request.getParameter("tenThuoc").trim();
        String hoatChat = request.getParameter("hoatChat");
        String donViTinh = request.getParameter("donViTinh");
        double donGia = Double.parseDouble(request.getParameter("donGia"));
        int soLuongTon = Integer.parseInt(request.getParameter("soLuongTon"));

        String sql = "UPDATE thuoc SET ten_thuoc = ?, hoat_chat = ?, don_vi_tinh = ?, don_gia = ?, so_luong_ton = ? WHERE ma_thuoc = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, tenThuoc);
            ps.setString(2, hoatChat);
            ps.setString(3, donViTinh);
            ps.setDouble(4, donGia);
            ps.setInt(5, soLuongTon);
            ps.setInt(6, maThuoc);
            ps.executeUpdate();
        }

        request.getSession().setAttribute("success", "Cập nhật thuốc thành công!");
        response.sendRedirect("DanhMucThuocServlet?action=list");
    }

    private void deleteThuoc(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        String idStr = request.getParameter("maThuoc");
        if(idStr != null && !idStr.isEmpty()) {
            int maThuoc = Integer.parseInt(idStr);
            String sql = "DELETE FROM thuoc WHERE ma_thuoc = ?";
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, maThuoc);
                ps.executeUpdate();
            }
            request.getSession().setAttribute("success", "Xóa thuốc thành công!");
        }
        
        response.sendRedirect("DanhMucThuocServlet?action=list");
    }
}