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

@WebServlet("/ChoKhamServlet")
public class ChoKhamServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    public static class BenhNhanChoKhamDTO {
        private int maTiepNhan;
        private int maBenhNhan;
        private String hoTen;
        private String ngaySinh;
        private String gioiTinh;
        private String lyDoKham;
        private String ngayTiepNhan;
        private String thoiGianCho;

        public BenhNhanChoKhamDTO(int maTiepNhan, int maBenhNhan, String hoTen, String ngaySinh,
                                  String gioiTinh, String lyDoKham, String ngayTiepNhan, String thoiGianCho) {
            this.maTiepNhan = maTiepNhan;
            this.maBenhNhan = maBenhNhan;
            this.hoTen = hoTen;
            this.ngaySinh = ngaySinh;
            this.gioiTinh = gioiTinh;
            this.lyDoKham = lyDoKham;
            this.ngayTiepNhan = ngayTiepNhan;
            this.thoiGianCho = thoiGianCho;
        }

        public int getMaTiepNhan() { return maTiepNhan; }
        public int getMaBenhNhan() { return maBenhNhan; }
        public String getHoTen() { return hoTen; }
        public String getNgaySinh() { return ngaySinh; }
        public String getGioiTinh() { return gioiTinh; }
        public String getLyDoKham() { return lyDoKham; }
        public String getNgayTiepNhan() { return ngayTiepNhan; }
        public String getThoiGianCho() { return thoiGianCho; }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // === BỎ QUA KIỂM TRA ĐĂNG NHẬP VÀ QUYỀN ĐỂ TEST NHANH ===
        // Không kiểm tra session, vai trò, maKhoa → cho phép truy cập trực tiếp

        // Để test, mặc định dùng một khoa cố định (ví dụ: khoa 2 - Khoa Khám Bệnh)
        int maKhoaTest = 2; // Thay đổi số này nếu bạn muốn test khoa khác
        String tenKhoa = getTenKhoa(maKhoaTest);
        request.setAttribute("tenKhoa", tenKhoa);

        List<BenhNhanChoKhamDTO> danhSachChoKham = new ArrayList<>();

        String sql = """
            SELECT
                tn.ma_tiep_nhan,
                tn.ma_benh_nhan,
                bn.ho_ten,
                bn.ngay_sinh::text AS ngay_sinh,
                bn.gioi_tinh,
                tn.ly_do_kham,
                tn.ngay_tiep_nhan::text AS ngay_tiep_nhan_str,
                EXTRACT(EPOCH FROM (CURRENT_TIMESTAMP - tn.ngay_tiep_nhan)) / 3600 AS gio_cho
            FROM ext.tiep_nhan tn
            JOIN ext.benh_nhan bn ON tn.ma_benh_nhan = bn.ma_benh_nhan
            WHERE tn.trang_thai = 'DangKham'
              AND tn.ma_khoa_kham = ?
            ORDER BY tn.ngay_tiep_nhan ASC
            """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, maKhoaTest);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    double gioChoTong = rs.getDouble("gio_cho");
                    long hours = (long) gioChoTong;
                    long minutes = Math.round((gioChoTong - hours) * 60);
                    String thoiGianCho = (hours > 0 ? hours + " giờ " : "") + minutes + " phút";

                    danhSachChoKham.add(new BenhNhanChoKhamDTO(
                        rs.getInt("ma_tiep_nhan"),
                        rs.getInt("ma_benh_nhan"),
                        rs.getString("ho_ten"),
                        rs.getString("ngay_sinh"),
                        rs.getString("gioi_tinh"),
                        rs.getString("ly_do_kham"),
                        rs.getString("ngay_tiep_nhan_str"),
                        thoiGianCho
                    ));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "Lỗi khi tải danh sách bệnh nhân chờ khám: " + e.getMessage());
        }

        request.setAttribute("danhSachChoKham", danhSachChoKham);
        request.getRequestDispatcher("cho_kham.jsp").forward(request, response);
    }

    private String getTenKhoa(int maKhoa) {
        String sql = "SELECT ten_khoa FROM ext.khoa_phong WHERE ma_khoa = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maKhoa);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getString("ten_khoa");
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return "Khoa khám bệnh (ma_khoa = " + maKhoa + ")";
    }
}