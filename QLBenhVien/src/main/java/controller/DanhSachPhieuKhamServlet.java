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

@WebServlet("/DanhSachPhieuKhamServlet")
public class DanhSachPhieuKhamServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    public static class PhieuKhamListItem {
        private int maPhieuKham;
        private String hoTenBN;
        private String maBN;
        private String ngayKham;
        private String bacSi;
        private String chanDoanSoBo;
        private String trangThai;

        public PhieuKhamListItem(int maPhieuKham, String hoTenBN, String maBN, String ngayKham,
                                 String bacSi, String chanDoanSoBo, String trangThai) {
            this.maPhieuKham = maPhieuKham;
            this.hoTenBN = hoTenBN;
            this.maBN = maBN;
            this.ngayKham = ngayKham;
            this.bacSi = bacSi;
            this.chanDoanSoBo = chanDoanSoBo;
            this.trangThai = trangThai;
        }

        public int getMaPhieuKham() { return maPhieuKham; }
        public String getHoTenBN() { return hoTenBN; }
        public String getMaBN() { return maBN; }
        public String getNgayKham() { return ngayKham; }
        public String getBacSi() { return bacSi; }
        public String getChanDoanSoBo() { return chanDoanSoBo; }
        public String getTrangThai() { return trangThai; }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<PhieuKhamListItem> list = new ArrayList<>();

        String ngayKham = request.getParameter("ngayKham"); // lọc theo ngày (tùy chọn)
        String maBacSiStr = request.getParameter("maBacSi");

        StringBuilder sql = new StringBuilder("""
            SELECT pk.ma_phieu_kham, bn.ho_ten, bn.ma_benh_nhan::text AS ma_bn,
                   pk.ngay_kham::text AS ngay_kham, nv.ho_ten AS ten_bac_si,
                   pk.chan_doan_so_bo, tn.trang_thai AS trang_thai
            FROM phieu_kham pk
            JOIN tiep_nhan tn ON pk.ma_tiep_nhan = tn.ma_tiep_nhan
            JOIN benh_nhan bn ON tn.ma_benh_nhan = bn.ma_benh_nhan
            JOIN nhan_vien nv ON pk.ma_bac_si = nv.ma_nhan_vien
            WHERE 1=1
            """);

        List<Object> params = new ArrayList<>();

        if (ngayKham != null && !ngayKham.trim().isEmpty()) {
            sql.append(" AND pk.ngay_kham::date = ?");
            params.add(ngayKham);
        }

        if (maBacSiStr != null && !maBacSiStr.trim().isEmpty()) {
            sql.append(" AND pk.ma_bac_si = ?");
            params.add(Integer.parseInt(maBacSiStr));
        }

        sql.append(" ORDER BY pk.ngay_kham DESC LIMIT 50");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new PhieuKhamListItem(
                            rs.getInt("ma_phieu_kham"),
                            rs.getString("ho_ten"),
                            rs.getString("ma_bn"),
                            rs.getString("ngay_kham"),
                            rs.getString("ten_bac_si"),
                            rs.getString("chan_doan_so_bo"),
                            rs.getString("trang_thai")
                    ));
                }
            }
        } catch (SQLException e) {
            request.setAttribute("error", "Lỗi tải danh sách phiếu khám: " + e.getMessage());
            e.printStackTrace();
        }

        request.setAttribute("danhSachPhieu", list);
        request.getRequestDispatcher("danhsach_phieu_kham.jsp").forward(request, response);
    }
}