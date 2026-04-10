package controller;

import java.io.IOException;
import java.sql.*;
import java.util.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import util.DBConnection;

@WebServlet("/BaoCaoServlet")
public class BaoCaoServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String page = request.getParameter("page");
        if (page == null) page = "baocao";

        // Lấy tham số lọc
        String tuNgay    = request.getParameter("tuNgay");
        String denNgay   = request.getParameter("denNgay");
        String maKhoa    = request.getParameter("maKhoa");
        String maBacSi   = request.getParameter("maBacSi");

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            if (conn == null) {
                request.setAttribute("error", "Không thể kết nối cơ sở dữ liệu!");
                request.getRequestDispatcher("baocao.jsp").forward(request, response);
                return;
            }

            // ── Load danh sách khoa (cho dropdown lọc) ──────────────────────
            loadDanhSachKhoa(request, conn);

            // ── Load danh sách bác sĩ (cho dropdown lọc) ────────────────────
            loadDanhSachBacSi(request, conn);

            // ── 1. Thống kê bệnh nhân ────────────────────────────────────────
            thongKeBenhNhan(request, conn, tuNgay, denNgay, maKhoa, maBacSi);

            // ── 2. Thống kê doanh thu ────────────────────────────────────────
            thongKeDoanhThu(request, conn, tuNgay, denNgay, maKhoa, maBacSi);

            // ── 3. Thống kê thuốc / vật tư ──────────────────────────────────
            thongKeThuoc(request, conn, tuNgay, denNgay);

            // ── 4. Thống kê theo khoa/phòng ──────────────────────────────────
            thongKeTheoKhoa(request, conn, tuNgay, denNgay);

            // Truyền lại tham số lọc để giữ trên form
            request.setAttribute("tuNgay",  tuNgay);
            request.setAttribute("denNgay", denNgay);
            request.setAttribute("maKhoa",  maKhoa);
            request.setAttribute("maBacSi", maBacSi);

            request.getRequestDispatcher("baocao.jsp").forward(request, response);

        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "Lỗi hệ thống: " + e.getMessage());
            request.getRequestDispatcher("baocao.jsp").forward(request, response);
        } finally {
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }
    }

    // ════════════════════════════════════════════════════════════════════════
    // 1. THỐNG KÊ BỆNH NHÂN
    // ════════════════════════════════════════════════════════════════════════
    private void thongKeBenhNhan(HttpServletRequest request, Connection conn,
            String tuNgay, String denNgay, String maKhoa, String maBacSi)
            throws SQLException {

        // Tổng số bệnh nhân tiếp nhận
        StringBuilder sql = new StringBuilder(
            "SELECT COUNT(DISTINCT tn.ma_benh_nhan) AS tong_bn, " +
            "       COUNT(tn.ma_tiep_nhan)           AS tong_luot " +
            "FROM ext.tiep_nhan tn " +
            "JOIN ext.phieu_kham pk ON pk.ma_tiep_nhan = tn.ma_tiep_nhan " +
            "WHERE 1=1 "
        );
        List<Object> params = new ArrayList<>();
        appendFilters(sql, params, tuNgay, denNgay, "tn.ngay_tiep_nhan", maKhoa, "tn.ma_khoa_kham", maBacSi, "pk.ma_bac_si");

        try (PreparedStatement ps = buildPS(conn, sql.toString(), params);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                request.setAttribute("tongBenhNhan", rs.getInt("tong_bn"));
                request.setAttribute("tongLuotKham", rs.getInt("tong_luot"));
            }
        }

        // Danh sách bệnh nhân theo kỳ
        StringBuilder sqlList = new StringBuilder(
            "SELECT bn.ma_benh_nhan, bn.ho_ten, bn.ngay_sinh, bn.gioi_tinh, bn.sdt, " +
            "       tn.ngay_tiep_nhan, tn.ly_do_kham, tn.doi_tuong, " +
            "       kp.ten_khoa, pk.chan_doan_so_bo " +
            "FROM ext.tiep_nhan tn " +
            "JOIN ext.benh_nhan bn ON bn.ma_benh_nhan = tn.ma_benh_nhan " +
            "JOIN ext.khoa_phong kp ON kp.ma_khoa = tn.ma_khoa_kham " +
            "LEFT JOIN ext.phieu_kham pk ON pk.ma_tiep_nhan = tn.ma_tiep_nhan " +
            "WHERE 1=1 "
        );
        List<Object> paramsL = new ArrayList<>();
        appendFilters(sqlList, paramsL, tuNgay, denNgay, "tn.ngay_tiep_nhan", maKhoa, "tn.ma_khoa_kham", maBacSi, "pk.ma_bac_si");
        sqlList.append("ORDER BY tn.ngay_tiep_nhan DESC");

        List<Map<String, Object>> dsBenhNhan = new ArrayList<>();
        try (PreparedStatement ps = buildPS(conn, sqlList.toString(), paramsL);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("maBenhNhan",    rs.getString("ma_benh_nhan"));
                row.put("hoTen",         rs.getString("ho_ten"));
                row.put("ngaySinh",      rs.getString("ngay_sinh"));
                row.put("gioiTinh",      rs.getString("gioi_tinh"));
                row.put("sdt",           rs.getString("sdt"));
                row.put("ngayTiepNhan",  rs.getString("ngay_tiep_nhan"));
                row.put("lyDoKham",      rs.getString("ly_do_kham"));
                row.put("doiTuong",      rs.getString("doi_tuong"));
                row.put("tenKhoa",       rs.getString("ten_khoa"));
                row.put("chanDoan",      rs.getString("chan_doan_so_bo"));
                dsBenhNhan.add(row);
            }
        }
        request.setAttribute("dsBenhNhan", dsBenhNhan);
    }

    // ════════════════════════════════════════════════════════════════════════
    // 2. THỐNG KÊ DOANH THU (dựa vào chi_tiet_toa_thuoc.thanh_tien)
    // ════════════════════════════════════════════════════════════════════════
    private void thongKeDoanhThu(HttpServletRequest request, Connection conn,
            String tuNgay, String denNgay, String maKhoa, String maBacSi)
            throws SQLException {

        // Tổng doanh thu
        StringBuilder sql = new StringBuilder(
            "SELECT COALESCE(SUM(ct.thanh_tien), 0) AS tong_doanh_thu, " +
            "       COUNT(DISTINCT tt.ma_toa)        AS tong_toa " +
            "FROM ext.toa_thuoc tt " +
            "JOIN ext.chi_tiet_toa_thuoc ct ON ct.ma_toa = tt.ma_toa " +
            "JOIN ext.phieu_kham pk ON pk.ma_phieu_kham = tt.ma_phieu_kham " +
            "JOIN ext.tiep_nhan tn  ON tn.ma_tiep_nhan  = pk.ma_tiep_nhan " +
            "WHERE 1=1 "
        );
        List<Object> params = new ArrayList<>();
        appendFilters(sql, params, tuNgay, denNgay, "tt.ngay_ke", maKhoa, "tn.ma_khoa_kham", maBacSi, "tt.bac_si_ke_toa");

        try (PreparedStatement ps = buildPS(conn, sql.toString(), params);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                request.setAttribute("tongDoanhThu", rs.getLong("tong_doanh_thu"));
                request.setAttribute("tongToaThuoc",  rs.getInt("tong_toa"));
            }
        }

        // Doanh thu theo ngày
        StringBuilder sqlNgay = new StringBuilder(
            "SELECT DATE(tt.ngay_ke) AS ngay, " +
            "       COALESCE(SUM(ct.thanh_tien), 0) AS doanh_thu " +
            "FROM ext.toa_thuoc tt " +
            "JOIN ext.chi_tiet_toa_thuoc ct ON ct.ma_toa = tt.ma_toa " +
            "JOIN ext.phieu_kham pk ON pk.ma_phieu_kham = tt.ma_phieu_kham " +
            "JOIN ext.tiep_nhan tn  ON tn.ma_tiep_nhan  = pk.ma_tiep_nhan " +
            "WHERE 1=1 "
        );
        List<Object> paramsN = new ArrayList<>();
        appendFilters(sqlNgay, paramsN, tuNgay, denNgay, "tt.ngay_ke", maKhoa, "tn.ma_khoa_kham", maBacSi, "tt.bac_si_ke_toa");
        sqlNgay.append("GROUP BY DATE(tt.ngay_ke) ORDER BY DATE(tt.ngay_ke)");

        List<Map<String, Object>> doanhThuNgay = new ArrayList<>();
        try (PreparedStatement ps = buildPS(conn, sqlNgay.toString(), paramsN);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("ngay",      rs.getString("ngay"));
                row.put("doanhThu",  rs.getLong("doanh_thu"));
                doanhThuNgay.add(row);
            }
        }
        request.setAttribute("doanhThuNgay", doanhThuNgay);
    }

    // ════════════════════════════════════════════════════════════════════════
    // 3. THỐNG KÊ THUỐC / VẬT TƯ
    // ════════════════════════════════════════════════════════════════════════
    private void thongKeThuoc(HttpServletRequest request, Connection conn,
            String tuNgay, String denNgay) throws SQLException {

        // Top thuốc sử dụng nhiều nhất
        StringBuilder sql = new StringBuilder(
            "SELECT t.ma_thuoc, t.ten_thuoc, t.hoat_chat, t.don_vi_tinh, t.don_gia, " +
            "       t.so_luong_ton, " +
            "       COALESCE(SUM(ct.so_luong), 0) AS tong_su_dung, " +
            "       COALESCE(SUM(ct.thanh_tien), 0) AS tong_tien " +
            "FROM ext.thuoc t " +
            "LEFT JOIN ext.chi_tiet_toa_thuoc ct ON ct.ma_thuoc = t.ma_thuoc " +
            "LEFT JOIN ext.toa_thuoc tt ON tt.ma_toa = ct.ma_toa " +
            "WHERE 1=1 "
        );
        List<Object> params = new ArrayList<>();
        if (tuNgay != null && !tuNgay.isEmpty()) {
            sql.append("AND (tt.ngay_ke IS NULL OR tt.ngay_ke >= ?) ");
            params.add(tuNgay);
        }
        if (denNgay != null && !denNgay.isEmpty()) {
            sql.append("AND (tt.ngay_ke IS NULL OR tt.ngay_ke <= ?) ");
            params.add(denNgay);
        }
        sql.append("GROUP BY t.ma_thuoc, t.ten_thuoc, t.hoat_chat, t.don_vi_tinh, t.don_gia, t.so_luong_ton ");
        sql.append("ORDER BY tong_su_dung DESC");

        List<Map<String, Object>> dsThuoc = new ArrayList<>();
        try (PreparedStatement ps = buildPS(conn, sql.toString(), params);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("maThuoc",      rs.getString("ma_thuoc"));
                row.put("tenThuoc",     rs.getString("ten_thuoc"));
                row.put("hoatChat",     rs.getString("hoat_chat"));
                row.put("donViTinh",    rs.getString("don_vi_tinh"));
                row.put("donGia",       rs.getLong("don_gia"));
                row.put("soLuongTon",   rs.getInt("so_luong_ton"));
                row.put("tongSuDung",   rs.getInt("tong_su_dung"));
                row.put("tongTien",     rs.getLong("tong_tien"));
                dsThuoc.add(row);
            }
        }
        request.setAttribute("dsThuoc", dsThuoc);
    }

    // ════════════════════════════════════════════════════════════════════════
    // 4. THỐNG KÊ THEO KHOA / PHÒNG
    // ════════════════════════════════════════════════════════════════════════
    private void thongKeTheoKhoa(HttpServletRequest request, Connection conn,
            String tuNgay, String denNgay) throws SQLException {

        StringBuilder sql = new StringBuilder(
            "SELECT kp.ma_khoa, kp.ten_khoa, kp.loai_khoa, " +
            "       COUNT(DISTINCT tn.ma_benh_nhan) AS tong_bn, " +
            "       COUNT(tn.ma_tiep_nhan)           AS tong_luot, " +
            "       COALESCE(SUM(ct.thanh_tien), 0)  AS tong_doanh_thu " +
            "FROM ext.khoa_phong kp " +
            "LEFT JOIN ext.tiep_nhan tn ON tn.ma_khoa_kham = kp.ma_khoa " +
            "LEFT JOIN ext.phieu_kham pk ON pk.ma_tiep_nhan = tn.ma_tiep_nhan " +
            "LEFT JOIN ext.toa_thuoc tt ON tt.ma_phieu_kham = pk.ma_phieu_kham " +
            "LEFT JOIN ext.chi_tiet_toa_thuoc ct ON ct.ma_toa = tt.ma_toa " +
            "WHERE 1=1 "
        );
        List<Object> params = new ArrayList<>();
        if (tuNgay != null && !tuNgay.isEmpty()) {
            sql.append("AND (tn.ngay_tiep_nhan IS NULL OR tn.ngay_tiep_nhan >= ?) ");
            params.add(tuNgay);
        }
        if (denNgay != null && !denNgay.isEmpty()) {
            sql.append("AND (tn.ngay_tiep_nhan IS NULL OR tn.ngay_tiep_nhan <= ?) ");
            params.add(denNgay);
        }
        sql.append("GROUP BY kp.ma_khoa, kp.ten_khoa, kp.loai_khoa ");
        sql.append("ORDER BY tong_luot DESC");

        List<Map<String, Object>> dsTheoKhoa = new ArrayList<>();
        try (PreparedStatement ps = buildPS(conn, sql.toString(), params);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, Object> row = new LinkedHashMap<>();
                row.put("maKhoa",       rs.getString("ma_khoa"));
                row.put("tenKhoa",      rs.getString("ten_khoa"));
                row.put("loaiKhoa",     rs.getString("loai_khoa"));
                row.put("tongBN",       rs.getInt("tong_bn"));
                row.put("tongLuot",     rs.getInt("tong_luot"));
                row.put("tongDoanhThu", rs.getLong("tong_doanh_thu"));
                dsTheoKhoa.add(row);
            }
        }
        request.setAttribute("dsTheoKhoa", dsTheoKhoa);
    }

    // ════════════════════════════════════════════════════════════════════════
    // LOAD DROPDOWN KHOA
    // ════════════════════════════════════════════════════════════════════════
    private void loadDanhSachKhoa(HttpServletRequest request, Connection conn)
            throws SQLException {
        String sql = "SELECT ma_khoa, ten_khoa FROM ext.khoa_phong ORDER BY ten_khoa";
        List<Map<String, String>> dsKhoa = new ArrayList<>();
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, String> row = new LinkedHashMap<>();
                row.put("maKhoa",  rs.getString("ma_khoa"));
                row.put("tenKhoa", rs.getString("ten_khoa"));
                dsKhoa.add(row);
            }
        }
        request.setAttribute("dsKhoa", dsKhoa);
    }

    // ════════════════════════════════════════════════════════════════════════
    // LOAD DROPDOWN BÁC SĨ
    // ════════════════════════════════════════════════════════════════════════
    private void loadDanhSachBacSi(HttpServletRequest request, Connection conn)
            throws SQLException {
        String sql = "SELECT ma_nhan_vien, ho_ten FROM ext.nhan_vien " +
                     "WHERE chuc_vu ILIKE '%bác sĩ%' OR chuc_vu ILIKE '%bacsi%' " +
                     "ORDER BY ho_ten";
        List<Map<String, String>> dsBacSi = new ArrayList<>();
        try (PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Map<String, String> row = new LinkedHashMap<>();
                row.put("maBacSi", rs.getString("ma_nhan_vien"));
                row.put("hoTen",   rs.getString("ho_ten"));
                dsBacSi.add(row);
            }
        }
        request.setAttribute("dsBacSi", dsBacSi);
    }

    // ════════════════════════════════════════════════════════════════════════
    // HELPER: Thêm điều kiện lọc ngày, khoa, bác sĩ
    // ════════════════════════════════════════════════════════════════════════
    private void appendFilters(StringBuilder sql, List<Object> params,
            String tuNgay, String denNgay, String colNgay,
            String maKhoa, String colKhoa,
            String maBacSi, String colBacSi) {

        if (tuNgay != null && !tuNgay.isEmpty()) {
            sql.append("AND ").append(colNgay).append(" >= ? ");
            params.add(tuNgay);
        }
        if (denNgay != null && !denNgay.isEmpty()) {
            sql.append("AND ").append(colNgay).append(" <= ? ");
            params.add(denNgay);
        }
        if (maKhoa != null && !maKhoa.isEmpty()) {
            sql.append("AND ").append(colKhoa).append(" = ? ");
            params.add(maKhoa);
        }
        if (maBacSi != null && !maBacSi.isEmpty()) {
            sql.append("AND ").append(colBacSi).append(" = ? ");
            params.add(maBacSi);
        }
    }

    // ════════════════════════════════════════════════════════════════════════
    // HELPER: Build PreparedStatement từ list params
    // ════════════════════════════════════════════════════════════════════════
    private PreparedStatement buildPS(Connection conn, String sql, List<Object> params)
            throws SQLException {
        PreparedStatement ps = conn.prepareStatement(sql);
        for (int i = 0; i < params.size(); i++) {
            ps.setObject(i + 1, params.get(i));
        }
        return ps;
    }
}