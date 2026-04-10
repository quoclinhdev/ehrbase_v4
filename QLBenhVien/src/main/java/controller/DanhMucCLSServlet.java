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

@WebServlet("/DanhMucCLSServlet")
public class DanhMucCLSServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    public static class DichVuCLS {
        private int maDichVu;
        private String tenDichVu;
        private String loaiDichVu;
        private double giaDichVu;

        public DichVuCLS(int maDichVu, String tenDichVu, String loaiDichVu, double giaDichVu) {
            this.maDichVu = maDichVu;
            this.tenDichVu = tenDichVu;
            this.loaiDichVu = loaiDichVu;
            this.giaDichVu = giaDichVu;
        }

        public int getMaDichVu() { return maDichVu; }
        public String getTenDichVu() { return tenDichVu; }
        public String getLoaiDichVu() { return loaiDichVu; }
        public double getGiaDichVu() { return giaDichVu; }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null) action = "list";

        try {
            switch (action) {
                case "list":
                    listDichVu(request, response);
                    break;
                case "edit":
                    showEditForm(request, response);
                    break;
                case "delete":
                    deleteDichVu(request, response);
                    break;
                default:
                    listDichVu(request, response);
                    break;
            }
        } catch (SQLException ex) {
            // Log lỗi (ví dụ: ex.printStackTrace())
            request.setAttribute("error", "Lỗi cơ sở dữ liệu: " + ex.getMessage());
            // Vì listDichVu đã an toàn, ta có thể gọi lại để hiển thị danh sách (nếu DB còn sống)
            // hoặc chuyển trang báo lỗi
            listDichVu(request, response); 
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        try {
            if ("insert".equals(action)) {
                insertDichVu(request, response);
            } else if ("update".equals(action)) {
                updateDichVu(request, response);
            } else {
                request.setAttribute("error", "Action không hợp lệ");
                listDichVu(request, response);
            }
        } catch (SQLException ex) {
            ex.printStackTrace(); // In lỗi ra console server để debug
            request.setAttribute("error", "Lỗi SQL khi lưu dữ liệu: " + ex.getMessage());
            listDichVu(request, response); // Bây giờ gọi dòng này là AN TOÀN
        } catch (NumberFormatException ex) {
            request.setAttribute("error", "Giá dịch vụ phải là số hợp lệ!");
            listDichVu(request, response);
        } catch (Exception ex) {
            request.setAttribute("error", "Lỗi không xác định: " + ex.getMessage());
            listDichVu(request, response);
        }
    }

    // --- SỬA QUAN TRỌNG TẠI ĐÂY: Bỏ 'throws SQLException' và thêm try-catch ---
    private void listDichVu(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<DichVuCLS> list = new ArrayList<>();
        String sql = "SELECT ma_dich_vu, ten_dich_vu, loai_dich_vu, gia_dich_vu FROM danh_muc_cls ORDER BY ten_dich_vu";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            
            while (rs.next()) {
                list.add(new DichVuCLS(
                        rs.getInt("ma_dich_vu"),
                        rs.getString("ten_dich_vu"),
                        rs.getString("loai_dich_vu"),
                        rs.getDouble("gia_dich_vu")
                ));
            }
        } catch (SQLException e) {
            e.printStackTrace(); // Ghi log lỗi
            request.setAttribute("error", "Không thể tải danh sách dịch vụ: " + e.getMessage());
        }

        request.setAttribute("danhSachCLS", list);
        request.getRequestDispatcher("quanly_danhmuc_cls.jsp").forward(request, response);
    }

    // Các hàm insert/update/delete/showEdit giữ nguyên 'throws SQLException'
    // vì chúng được gọi trong khối try của doGet/doPost chính
    
    private void showEditForm(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        String idStr = request.getParameter("maDichVu");
        if(idStr == null || idStr.isEmpty()) {
             response.sendRedirect("DanhMucCLSServlet");
             return;
        }
        int maDichVu = Integer.parseInt(idStr);
        DichVuCLS dichVu = null;

        String sql = "SELECT * FROM danh_muc_cls WHERE ma_dich_vu = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maDichVu);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    dichVu = new DichVuCLS(
                            rs.getInt("ma_dich_vu"),
                            rs.getString("ten_dich_vu"),
                            rs.getString("loai_dich_vu"),
                            rs.getDouble("gia_dich_vu")
                    );
                }
            }
        }

        request.setAttribute("dichVu", dichVu);
        request.getRequestDispatcher("sua_danhmuc_cls.jsp").forward(request, response);
    }

    private void insertDichVu(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException, ServletException {
        String tenDichVu = request.getParameter("tenDichVu");
        String loaiDichVu = request.getParameter("loaiDichVu");
        String giaStr = request.getParameter("giaDichVu");

        if (tenDichVu == null || tenDichVu.trim().isEmpty()) {
            throw new ServletException("Tên dịch vụ không được để trống!");
        }

        double giaDichVu = Double.parseDouble(giaStr.trim());

        String sql = "INSERT INTO danh_muc_cls (ten_dich_vu, loai_dich_vu, gia_dich_vu) VALUES (?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, tenDichVu.trim());
            ps.setString(2, loaiDichVu);
            ps.setDouble(3, giaDichVu);
            ps.executeUpdate();

            request.getSession().setAttribute("success", "Thêm dịch vụ thành công!");
            response.sendRedirect("DanhMucCLSServlet?action=list");
        }
    }

    private void updateDichVu(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException, ServletException {
        String maStr = request.getParameter("maDichVu");
        String tenDichVu = request.getParameter("tenDichVu");
        String loaiDichVu = request.getParameter("loaiDichVu");
        String giaStr = request.getParameter("giaDichVu");

        int maDichVu = Integer.parseInt(maStr);
        double giaDichVu = Double.parseDouble(giaStr.trim());

        String sql = "UPDATE danh_muc_cls SET ten_dich_vu = ?, loai_dich_vu = ?, gia_dich_vu = ? WHERE ma_dich_vu = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, tenDichVu.trim());
            ps.setString(2, loaiDichVu);
            ps.setDouble(3, giaDichVu);
            ps.setInt(4, maDichVu);
            ps.executeUpdate();

            request.getSession().setAttribute("success", "Cập nhật dịch vụ thành công!");
            response.sendRedirect("DanhMucCLSServlet?action=list");
        }
    }

    private void deleteDichVu(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        String idStr = request.getParameter("maDichVu");
        if(idStr != null && !idStr.isEmpty()) {
            int maDichVu = Integer.parseInt(idStr);
            String sql = "DELETE FROM danh_muc_cls WHERE ma_dich_vu = ?";
            try (Connection conn = DBConnection.getConnection();
                 PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, maDichVu);
                ps.executeUpdate();
            }
            request.getSession().setAttribute("success", "Xóa dịch vụ thành công!");
        }
        response.sendRedirect("DanhMucCLSServlet?action=list");
    }
}