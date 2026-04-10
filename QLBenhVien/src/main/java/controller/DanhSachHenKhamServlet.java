package controller;

import jakarta.servlet.RequestDispatcher;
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
import java.util.ArrayList;
import java.util.List;

@WebServlet("/DanhSachHenKhamServlet")
public class DanhSachHenKhamServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    public static class HenKhamDTO {
        private int maCuocHen;
        private int maBenhNhan;
        private String hoTen;
        private String ngaySinh;
        private String gioiTinh;
        private String ngayHen;
        private String thoiGianHen;
        private String tenKhoa;
        private String tenBacSi;
        private String mucDichKham;
        private String trangThai;
        private String nhomBenhNhan;
        private String hinhThuc;

        public HenKhamDTO(int maCuocHen, int maBenhNhan, String hoTen, String ngaySinh, String gioiTinh,
                          String ngayHen, String thoiGianHen, String tenKhoa, String tenBacSi,
                          String mucDichKham, String trangThai, String nhomBenhNhan, String hinhThuc) {
            this.maCuocHen = maCuocHen;
            this.maBenhNhan = maBenhNhan;
            this.hoTen = hoTen;
            this.ngaySinh = ngaySinh;
            this.gioiTinh = gioiTinh;
            this.ngayHen = ngayHen;
            this.thoiGianHen = thoiGianHen;
            this.tenKhoa = tenKhoa;
            this.tenBacSi = tenBacSi;
            this.mucDichKham = mucDichKham;
            this.trangThai = trangThai;
            this.nhomBenhNhan = nhomBenhNhan;
            this.hinhThuc = hinhThuc;
        }

        // GETTER ĐẦY ĐỦ
        public int getMaCuocHen() { return maCuocHen; }
        public int getMaBenhNhan() { return maBenhNhan; }
        public String getHoTen() { return hoTen; }
        public String getNgaySinh() { return ngaySinh; }
        public String getGioiTinh() { return gioiTinh; }
        public String getNgayHen() { return ngayHen; }
        public String getThoiGianHen() { return thoiGianHen; }
        public String getTenKhoa() { return tenKhoa; }
        public String getTenBacSi() { return tenBacSi; }
        public String getMucDichKham() { return mucDichKham; }
        public String getTrangThai() { return trangThai; }
        public String getNhomBenhNhan() { return nhomBenhNhan; }
        public String getHinhThuc() { return hinhThuc; }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        loadDanhSachHenKham(request);
        RequestDispatcher rd = request.getRequestDispatcher("ds_hen_kham.jsp");
        rd.forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doGet(request, response); // Xử lý lọc bằng GET
    }

    private void loadDanhSachHenKham(HttpServletRequest request) {
        List<HenKhamDTO> danhSach = new ArrayList<>();

        String tuNgay = request.getParameter("tuNgay");
        String denNgay = request.getParameter("denNgay");
        String keyword = request.getParameter("keyword");
        String maKhoa = request.getParameter("maKhoa");
        String trangThai = request.getParameter("trangThai");

        StringBuilder sql = new StringBuilder();
        sql.append("SELECT hk.ma_cuoc_hen, hk.ma_benh_nhan, bn.ho_ten, bn.ngay_sinh::text, bn.gioi_tinh, ")
           .append("hk.ngay_hen::text, hk.thoi_gian_hen::text, kp.ten_khoa, nv.ho_ten AS ten_bs, ")
           .append("hk.muc_dich_kham, hk.trang_thai, hk.nhom_benh_nhan, hk.hinh_thuc ")
           .append("FROM ext.hen_kham hk ")
           .append("JOIN ext.benh_nhan bn ON hk.ma_benh_nhan = bn.ma_benh_nhan ")
           .append("LEFT JOIN ext.khoa_phong kp ON hk.ma_khoa = kp.ma_khoa ")
           .append("LEFT JOIN ext.nhan_vien nv ON hk.ma_bac_si = nv.ma_nhan_vien ")
           .append("WHERE 1=1 ");

        List<Object> params = new ArrayList<>();

        if (tuNgay != null && !tuNgay.isEmpty()) {
            sql.append("AND hk.ngay_hen >= ?::date ");
            params.add(tuNgay);
        }
        if (denNgay != null && !denNgay.isEmpty()) {
            sql.append("AND hk.ngay_hen <= ?::date ");
            params.add(denNgay);
        }
        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("AND (bn.ho_ten ILIKE ? OR hk.ma_cuoc_hen::text ILIKE ?) ");
            String like = "%" + keyword.trim() + "%";
            params.add(like);
            params.add(like);
        }
        if (maKhoa != null && !maKhoa.isEmpty()) {
            sql.append("AND hk.ma_khoa = ? ");
            params.add(Integer.parseInt(maKhoa));
        }
        if (trangThai != null && !trangThai.isEmpty()) {
            sql.append("AND hk.trang_thai ILIKE ? ");
            params.add(trangThai);
        }

        sql.append("ORDER BY hk.ngay_hen DESC, hk.thoi_gian_hen ASC");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    HenKhamDTO hk = new HenKhamDTO(
                        rs.getInt("ma_cuoc_hen"),
                        rs.getInt("ma_benh_nhan"),
                        rs.getString("ho_ten"),
                        rs.getString("ngay_sinh"),
                        rs.getString("gioi_tinh"),
                        rs.getString("ngay_hen"),
                        rs.getString("thoi_gian_hen"),
                        rs.getString("ten_khoa"),
                        rs.getString("ten_bs"),
                        rs.getString("muc_dich_kham"),
                        rs.getString("trang_thai"),
                        rs.getString("nhom_benh_nhan"),
                        rs.getString("hinh_thuc")
                    );
                    danhSach.add(hk);
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        request.setAttribute("danhSachHen", danhSach);
        request.setAttribute("tuNgay", tuNgay);
        request.setAttribute("denNgay", denNgay);
        request.setAttribute("keyword", keyword);
    }
}