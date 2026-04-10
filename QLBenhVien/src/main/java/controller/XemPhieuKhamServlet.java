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

@WebServlet("/XemPhieuKhamServlet")
public class XemPhieuKhamServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // DTO cho phiếu khám chi tiết
    public static class PhieuKhamDetail {
        private int maPhieuKham;
        private String hoTenBN;
        private String ngaySinh;
        private String gioiTinh;
        private String chanDoanSoBo;
        private String chanDoanICD10;
        private String ketLuan;
        private String ngayKham;
        private String bacSi;
        private List<ChiTietCLS> chiTietCLS = new ArrayList<>();
        private List<ChiTietThuoc> chiTietThuoc = new ArrayList<>();

        // getters
        public int getMaPhieuKham() { return maPhieuKham; }
        public String getHoTenBN() { return hoTenBN; }
        public String getNgaySinh() { return ngaySinh; }
        public String getGioiTinh() { return gioiTinh; }
        public String getChanDoanSoBo() { return chanDoanSoBo; }
        public String getChanDoanICD10() { return chanDoanICD10; }
        public String getKetLuan() { return ketLuan; }
        public String getNgayKham() { return ngayKham; }
        public String getBacSi() { return bacSi; }
        public List<ChiTietCLS> getChiTietCLS() { return chiTietCLS; }
        public List<ChiTietThuoc> getChiTietThuoc() { return chiTietThuoc; }
    }

    public static class ChiTietCLS {
        private String tenDichVu;

        public ChiTietCLS(String tenDichVu) {
            this.tenDichVu = tenDichVu;
        }

        public String getTenDichVu() { return tenDichVu; }
    }

    public static class ChiTietThuoc {
        private String tenThuoc;
        private int soLuong;
        private String lieuDung;

        public ChiTietThuoc(String tenThuoc, int soLuong, String lieuDung) {
            this.tenThuoc = tenThuoc;
            this.soLuong = soLuong;
            this.lieuDung = lieuDung;
        }

        public String getTenThuoc() { return tenThuoc; }
        public int getSoLuong() { return soLuong; }
        public String getLieuDung() { return lieuDung; }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String maPhieuKhamStr = request.getParameter("maPhieuKham");
        if (maPhieuKhamStr == null || maPhieuKhamStr.trim().isEmpty()) {
            request.setAttribute("error", "Không có mã phiếu khám!");
            request.getRequestDispatcher("error.jsp").forward(request, response);
            return;
        }

        try {
            int maPhieuKham = Integer.parseInt(maPhieuKhamStr);
            PhieuKhamDetail detail = loadPhieuKhamDetail(maPhieuKham);
            if (detail != null) {
                request.setAttribute("phieuKham", detail);
            } else {
                request.setAttribute("error", "Không tìm thấy phiếu khám!");
            }
        } catch (NumberFormatException e) {
            request.setAttribute("error", "Mã phiếu khám không hợp lệ!");
        } catch (SQLException e) {
            request.setAttribute("error", "Lỗi tải dữ liệu: " + e.getMessage());
            e.printStackTrace();
        }

        request.getRequestDispatcher("xem_phieu_kham.jsp").forward(request, response);
    }

    private PhieuKhamDetail loadPhieuKhamDetail(int maPhieuKham) throws SQLException {
        PhieuKhamDetail detail = null;
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();

            // Load thông tin phiếu khám + BN + BS
            String sqlPhieu = """
                SELECT pk.*, bn.ho_ten, bn.ngay_sinh::text, bn.gioi_tinh,
                       nv.ho_ten AS ten_bac_si, pk.ngay_kham::text
                FROM phieu_kham pk
                JOIN tiep_nhan tn ON pk.ma_tiep_nhan = tn.ma_tiep_nhan
                JOIN benh_nhan bn ON tn.ma_benh_nhan = bn.ma_benh_nhan
                JOIN nhan_vien nv ON pk.ma_bac_si = nv.ma_nhan_vien
                WHERE pk.ma_phieu_kham = ?
                """;
            ps = conn.prepareStatement(sqlPhieu);
            ps.setInt(1, maPhieuKham);
            rs = ps.executeQuery();
            if (rs.next()) {
                detail = new PhieuKhamDetail();
                detail.maPhieuKham = maPhieuKham;
                detail.hoTenBN = rs.getString("ho_ten");
                detail.ngaySinh = rs.getString("ngay_sinh");
                detail.gioiTinh = rs.getString("gioi_tinh");
                detail.chanDoanSoBo = rs.getString("chan_doan_so_bo");
                detail.chanDoanICD10 = rs.getString("chan_doan_icd10");
                detail.ketLuan = rs.getString("ket_luan");
                detail.ngayKham = rs.getString("ngay_kham");
                detail.bacSi = rs.getString("ten_bac_si");
            }
            rs.close();
            ps.close();

            if (detail == null) return null;

            // Load chỉ định CLS (bỏ ghi_chu)
            String sqlCLS = """
                SELECT dm.ten_dich_vu
                FROM chi_tiet_yeu_cau_cls ct
                JOIN danh_muc_cls dm ON ct.ma_dich_vu = dm.ma_dich_vu
                JOIN yeu_cau_cls yc ON ct.ma_yeu_cau = yc.ma_yeu_cau
                WHERE yc.ma_phieu_kham = ?
                """;
            ps = conn.prepareStatement(sqlCLS);
            ps.setInt(1, maPhieuKham);
            rs = ps.executeQuery();
            while (rs.next()) {
                detail.chiTietCLS.add(new ChiTietCLS(rs.getString("ten_dich_vu")));
            }
            rs.close();
            ps.close();

            // Load đơn thuốc (bỏ ghi_chu)
            String sqlThuoc = """
                SELECT dm.ten_thuoc, ct.so_luong, ct.lieu_dung
                FROM chi_tiet_toa_thuoc ct
                JOIN thuoc dm ON ct.ma_thuoc = dm.ma_thuoc
                JOIN toa_thuoc tt ON ct.ma_toa = tt.ma_toa
                WHERE tt.ma_phieu_kham = ?
                """;
            ps = conn.prepareStatement(sqlThuoc);
            ps.setInt(1, maPhieuKham);
            rs = ps.executeQuery();
            while (rs.next()) {
                detail.chiTietThuoc.add(new ChiTietThuoc(
                        rs.getString("ten_thuoc"),
                        rs.getInt("so_luong"),
                        rs.getString("lieu_dung")
                ));
            }
        } finally {
            if (rs != null) try { rs.close(); } catch (Exception ignored) {}
            if (ps != null) try { ps.close(); } catch (Exception ignored) {}
            if (conn != null) try { conn.close(); } catch (Exception ignored) {}
        }

        return detail;
    }
}