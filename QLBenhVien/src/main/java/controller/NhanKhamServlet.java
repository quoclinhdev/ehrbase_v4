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

@WebServlet("/NhanKhamServlet")
public class NhanKhamServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    public static class KhoaDTO {
        private int maKhoa;
        private String tenKhoa;
        public KhoaDTO(int maKhoa, String tenKhoa) { this.maKhoa = maKhoa; this.tenKhoa = tenKhoa; }
        public int getMaKhoa() { return maKhoa; }
        public String getTenKhoa() { return tenKhoa; }
    }

    // GET: Load thông tin bệnh nhân + danh sách khoa
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String maBNStr = request.getParameter("maBN");
        if (maBNStr == null || maBNStr.trim().isEmpty()) {
            request.getSession().setAttribute("error", "Không có mã bệnh nhân!");
            response.sendRedirect("BenhNhanServlet");
            return;
        }

        int maBN = Integer.parseInt(maBNStr.trim());

        loadThongTinBenhNhan(request, maBN);
        loadDanhSachKhoa(request);

        String maHen = request.getParameter("maHen");
        if (maHen != null && !maHen.trim().isEmpty()) {
            request.setAttribute("maHen", maHen);
        }

        request.getRequestDispatcher("nhan_kham.jsp").forward(request, response);
    }

    // POST: Lưu tiếp nhận
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        if ("nhan".equals(request.getParameter("action"))) {
            luuTiepNhan(request, response);
        }
    }

    private void loadThongTinBenhNhan(HttpServletRequest request, int maBN) {
        String sql = "SELECT ho_ten, ngay_sinh::text AS ngay_sinh_str, gioi_tinh " +
                     "FROM ext.benh_nhan WHERE ma_benh_nhan = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maBN);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    request.setAttribute("maBenhNhan", maBN);
                    request.setAttribute("hoTen", rs.getString("ho_ten"));
                    request.setAttribute("ngaySinh", rs.getString("ngay_sinh_str"));
                    request.setAttribute("gioiTinh", rs.getString("gioi_tinh"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    private void loadDanhSachKhoa(HttpServletRequest request) {
        List<KhoaDTO> list = new ArrayList<>();
        String sql = "SELECT ma_khoa, ten_khoa FROM ext.khoa_phong ORDER BY ten_khoa";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new KhoaDTO(rs.getInt("ma_khoa"), rs.getString("ten_khoa")));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        request.setAttribute("danhSachKhoa", list);
    }

    // === LƯU TIẾP NHẬN – CHỈ DÙNG CÁC CỘT CÓ TRONG BẢNG tiep_nhan ===
    private void luuTiepNhan(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String maBenhNhanStr = request.getParameter("maBenhNhan");
        if (maBenhNhanStr == null || maBenhNhanStr.trim().isEmpty()) {
            request.getSession().setAttribute("error", "Không có mã bệnh nhân!");
            response.sendRedirect("BenhNhanServlet");
            return;
        }

        int maBenhNhan = Integer.parseInt(maBenhNhanStr);

        String sql = "INSERT INTO ext.tiep_nhan (" +
                     "ma_benh_nhan, ngay_tiep_nhan, ly_do_kham, doi_tuong, " +
                     "so_the_bhyt, cong_ty_bhyt, ma_khoa_kham, trang_thai) " +
                     "VALUES (?, CURRENT_DATE, ?, ?, ?, ?, ?, 'DangKham')";

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, maBenhNhan);
                ps.setString(2, request.getParameter("lyDoKham"));
                ps.setString(3, request.getParameter("doiTuong"));
                ps.setString(4, request.getParameter("soTheBHYT"));
                ps.setString(5, request.getParameter("congTyBHYT"));

                String maKhoa = request.getParameter("maKhoaKham");
                if (maKhoa != null && !maKhoa.isEmpty()) {
                    ps.setInt(6, Integer.parseInt(maKhoa));
                } else {
                    ps.setNull(6, java.sql.Types.INTEGER);
                }

                int rows = ps.executeUpdate();

                if (rows > 0) {
                    // Cập nhật trạng thái hẹn nếu có
                    String maHenStr = request.getParameter("maHen");
                    if (maHenStr != null && !maHenStr.trim().isEmpty()) {
                        capNhatTrangThaiHen(conn, Integer.parseInt(maHenStr));
                    }

                    request.getSession().setAttribute("success", "Nhận khám thành công! Bệnh nhân đã được chuyển vào khoa.");
                } else {
                    request.getSession().setAttribute("error", "Không thể lưu thông tin tiếp nhận.");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.getSession().setAttribute("error", "Lỗi khi lưu: " + e.getMessage());
        } finally {
            if (conn != null) try { conn.close(); } catch (SQLException ignored) {}
        }

        response.sendRedirect("BenhNhanServlet?action=chitiet&maBN=" + maBenhNhan);
    }

    private void capNhatTrangThaiHen(Connection conn, int maCuocHen) throws SQLException {
        String sql = "UPDATE ext.hen_kham SET trang_thai = 'DaNhan' WHERE ma_cuoc_hen = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maCuocHen);
            ps.executeUpdate();
        }
    }
}