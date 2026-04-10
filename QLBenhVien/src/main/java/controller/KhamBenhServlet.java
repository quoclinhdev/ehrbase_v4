package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import util.DBConnection;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/KhamBenhServlet")
public class KhamBenhServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // DTO thông tin bệnh nhân
    public static class BenhNhanInfo {
        private int maBenhNhan;
        private String hoTen;
        private String ngaySinh;
        private String gioiTinh;
        private String lyDoKham;
        private String ngayTiepNhan;

        public BenhNhanInfo(int maBenhNhan, String hoTen, String ngaySinh, String gioiTinh,
                            String lyDoKham, String ngayTiepNhan) {
            this.maBenhNhan = maBenhNhan;
            this.hoTen = hoTen;
            this.ngaySinh = ngaySinh;
            this.gioiTinh = gioiTinh;
            this.lyDoKham = lyDoKham;
            this.ngayTiepNhan = ngayTiepNhan;
        }

        public int getMaBenhNhan() { return maBenhNhan; }
        public String getHoTen() { return hoTen; }
        public String getNgaySinh() { return ngaySinh; }
        public String getGioiTinh() { return gioiTinh; }
        public String getLyDoKham() { return lyDoKham; }
        public String getNgayTiepNhan() { return ngayTiepNhan; }
    }

    // DTO cho dịch vụ CLS
    public static class DichVuCLS {
        private int maDichVu;
        private String tenDichVu;

        public DichVuCLS(int maDichVu, String tenDichVu) {
            this.maDichVu = maDichVu;
            this.tenDichVu = tenDichVu;
        }

        public int getMaDichVu() { return maDichVu; }
        public String getTenDichVu() { return tenDichVu; }
    }

    // DTO cho Thuốc
    public static class Thuoc {
        private int maThuoc;
        private String tenThuoc;

        public Thuoc(int maThuoc, String tenThuoc) {
            this.maThuoc = maThuoc;
            this.tenThuoc = tenThuoc;
        }

        public int getMaThuoc() { return maThuoc; }
        public String getTenThuoc() { return tenThuoc; }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);

        String action = request.getParameter("action");
        String maTiepNhanStr = request.getParameter("maTiepNhan");
        String maBNStr = request.getParameter("maBN");

        System.out.println("DEBUG GET - Action: " + action + ", maTiepNhan: " + maTiepNhanStr + ", maBN: " + maBNStr);

        if ("goi".equals(action) && maTiepNhanStr != null && maBNStr != null) {
            try {
                int maTiepNhan = Integer.parseInt(maTiepNhanStr);
                int maBN = Integer.parseInt(maBNStr);

                BenhNhanInfo info = loadBenhNhanInfo(maTiepNhan, maBN);
                if (info != null) {
                    request.setAttribute("benhNhan", info);
                    request.setAttribute("maTiepNhan", maTiepNhan);
                } else {
                    request.setAttribute("error", "Không tìm thấy thông tin bệnh nhân!");
                }

                // Load danh sách CLS
                List<DichVuCLS> danhSachCLS = loadDanhSachCLS();
                request.setAttribute("danhSachCLS", danhSachCLS);

                // Load danh sách Thuốc
                List<Thuoc> danhSachThuoc = loadDanhSachThuoc();
                request.setAttribute("danhSachThuoc", danhSachThuoc);

            } catch (NumberFormatException e) {
                request.setAttribute("error", "Thông tin tiếp nhận không hợp lệ!");
            } catch (SQLException e) {
                request.setAttribute("error", "Lỗi tải dữ liệu: " + e.getMessage());
                e.printStackTrace();
            }
        }

        request.getRequestDispatcher("kham_benh.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        String action = request.getParameter("action");

        if ("luu".equals(action)) {
            Connection conn = null;
            try {
                conn = DBConnection.getConnection();
                conn.setAutoCommit(false);

                int maTiepNhan = Integer.parseInt(request.getParameter("maTiepNhan"));
                int maBacSi = (session != null && session.getAttribute("maNhanVien") != null)
                              ? (Integer) session.getAttribute("maNhanVien") : 1; // fallback nếu test

                // 1. Lưu phiếu khám
                String chanDoanSoBo = request.getParameter("chanDoanSoBo");
                String chanDoanICD10 = request.getParameter("chanDoanICD10");
                String trieuChung = request.getParameter("trieuChung");
                String quaTrinhBenhLy = request.getParameter("quaTrinhBenhLy");
                String huongDieuTri = request.getParameter("huongDieuTri");
                String ketLuan = request.getParameter("ketLuan");

                int maPhieuKham = luuPhieuKham(conn, maTiepNhan, maBacSi, chanDoanSoBo, chanDoanICD10,
                                               trieuChung, quaTrinhBenhLy, huongDieuTri, ketLuan);

                // 2. Lưu dấu hiệu sinh tồn
                String machStr = request.getParameter("mach");
                String huyetAp = request.getParameter("huyetAp");
                String nhietDoStr = request.getParameter("nhietDo");
                String nhipThoStr = request.getParameter("nhipTho");
                String canNangStr = request.getParameter("canNang");
                String chieuCaoStr = request.getParameter("chieuCao");
                luuChiSoSinhTon(conn, maPhieuKham, machStr, huyetAp, nhietDoStr, nhipThoStr, canNangStr, chieuCaoStr);

                // 3. Lưu chỉ định CLS
                String[] maDichVuCLS = request.getParameterValues("maDichVuCLS");
                if (maDichVuCLS != null && maDichVuCLS.length > 0) {
                    int maYeuCau = taoYeuCauCLS(conn, maPhieuKham);
                    for (String maDichVuStr : maDichVuCLS) {
                        if (maDichVuStr != null && !maDichVuStr.trim().isEmpty()) {
                            themChiTietYeuCauCLS(conn, maYeuCau, Integer.parseInt(maDichVuStr.trim()));
                        }
                    }
                }

                // 4. Lưu đơn thuốc
                String[] maThuoc = request.getParameterValues("maThuoc");
                String[] soLuong = request.getParameterValues("soLuong");
                String[] lieuDung = request.getParameterValues("lieuDung");
                String[] ghiChuThuoc = request.getParameterValues("ghiChuThuoc");
                if (maThuoc != null && maThuoc.length > 0) {
                    int maToa = taoToaThuoc(conn, maPhieuKham, maBacSi);
                    for (int i = 0; i < maThuoc.length; i++) {
                        if (maThuoc[i] != null && !maThuoc[i].trim().isEmpty()) {
                            themChiTietToa(conn, maToa, Integer.parseInt(maThuoc[i].trim()),
                                           Integer.parseInt(soLuong[i].trim()), lieuDung[i], ghiChuThuoc[i]);
                        }
                    }
                }

                // 5. Cập nhật trạng thái tiếp nhận
                capNhatTrangThai(conn, maTiepNhan, "DaKham");

                conn.commit();
                if (session != null) {
                    session.setAttribute("success", "Lưu phiếu khám thành công!");
                }
                response.sendRedirect("ChoKhamServlet");
            } catch (Exception e) {
                e.printStackTrace();
                if (conn != null) {
                    try { conn.rollback(); } catch (SQLException ex) { ex.printStackTrace(); }
                }
                request.setAttribute("error", "Lỗi khi lưu phiếu khám: " + e.getMessage());
                request.getRequestDispatcher("kham_benh.jsp").forward(request, response);
            } finally {
                if (conn != null) {
                    try { conn.setAutoCommit(true); conn.close(); } catch (SQLException ex) { ex.printStackTrace(); }
                }
            }
        }
    }

    // Load thông tin bệnh nhân
    private BenhNhanInfo loadBenhNhanInfo(int maTiepNhan, int maBN) throws SQLException {
        String sql = """
            SELECT bn.ho_ten, bn.ngay_sinh::text AS ngay_sinh, bn.gioi_tinh,
                   tn.ly_do_kham, tn.ngay_tiep_nhan::text AS ngay_tiep_nhan
            FROM tiep_nhan tn
            JOIN benh_nhan bn ON tn.ma_benh_nhan = bn.ma_benh_nhan
            WHERE tn.ma_tiep_nhan = ? AND tn.ma_benh_nhan = ?
            """;
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maTiepNhan);
            ps.setInt(2, maBN);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new BenhNhanInfo(maBN, rs.getString("ho_ten"),
                            rs.getString("ngay_sinh"), rs.getString("gioi_tinh"),
                            rs.getString("ly_do_kham"), rs.getString("ngay_tiep_nhan"));
                }
            }
        }
        return null;
    }

    // Load danh sách CLS
    private List<DichVuCLS> loadDanhSachCLS() throws SQLException {
        List<DichVuCLS> list = new ArrayList<>();
        String sql = "SELECT ma_dich_vu, ten_dich_vu FROM danh_muc_cls ORDER BY ten_dich_vu";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new DichVuCLS(rs.getInt("ma_dich_vu"), rs.getString("ten_dich_vu")));
            }
        }
        return list;
    }

    // Load danh sách Thuốc
    private List<Thuoc> loadDanhSachThuoc() throws SQLException {
        List<Thuoc> list = new ArrayList<>();
        String sql = "SELECT ma_thuoc, ten_thuoc FROM thuoc ORDER BY ten_thuoc";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new Thuoc(rs.getInt("ma_thuoc"), rs.getString("ten_thuoc")));
            }
        }
        return list;
    }

    // Lưu phiếu khám
    private int luuPhieuKham(Connection conn, int maTiepNhan, int maBacSi, String chanDoanSoBo, String chanDoanICD10,
                             String trieuChung, String quaTrinhBenhLy, String huongDieuTri, String ketLuan) throws SQLException {
        String sql = """
            INSERT INTO phieu_kham (ma_tiep_nhan, ma_bac_si, chan_doan_so_bo, chan_doan_icd10, trieu_chung,
                                    qua_trinh_benh_ly, huong_dieu_tri, ket_luan)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?) RETURNING ma_phieu_kham
            """;
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maTiepNhan);
            ps.setInt(2, maBacSi);
            ps.setString(3, chanDoanSoBo);
            ps.setString(4, chanDoanICD10);
            ps.setString(5, trieuChung);
            ps.setString(6, quaTrinhBenhLy);
            ps.setString(7, huongDieuTri);
            ps.setString(8, ketLuan);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt("ma_phieu_kham");
            }
        }
        throw new SQLException("Không thể tạo phiếu khám");
    }

    // Lưu dấu hiệu sinh tồn
    private void luuChiSoSinhTon(Connection conn, int maPhieuKham, String machStr, String huyetAp, String nhietDoStr,
                                 String nhipThoStr, String canNangStr, String chieuCaoStr) throws SQLException {
        String sql = """
            INSERT INTO chi_so_sinh_ton (ma_phieu_kham, mach, huyet_ap, nhiet_do, nhip_tho, can_nang, chieu_cao)
            VALUES (?, ?, ?, ?, ?, ?, ?)
            """;
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maPhieuKham);

            Integer mach = parseIntOrNull(machStr);
            ps.setObject(2, mach);

            ps.setString(3, huyetAp);

            Float nhietDo = parseFloatOrNull(nhietDoStr);
            ps.setObject(4, nhietDo);

            Integer nhipTho = parseIntOrNull(nhipThoStr);
            ps.setObject(5, nhipTho);

            Double canNang = parseDoubleOrNull(canNangStr);
            ps.setObject(6, canNang);

            Double chieuCao = parseDoubleOrNull(chieuCaoStr);
            ps.setObject(7, chieuCao);

            ps.executeUpdate();
        }
    }

    private Integer parseIntOrNull(String str) {
        if (str == null || str.trim().isEmpty()) return null;
        try { return Integer.parseInt(str.trim()); } catch (NumberFormatException e) { return null; }
    }

    private Float parseFloatOrNull(String str) {
        if (str == null || str.trim().isEmpty()) return null;
        try { return Float.parseFloat(str.trim()); } catch (NumberFormatException e) { return null; }
    }

    private Double parseDoubleOrNull(String str) {
        if (str == null || str.trim().isEmpty()) return null;
        try { return Double.parseDouble(str.trim()); } catch (NumberFormatException e) { return null; }
    }

    private int taoYeuCauCLS(Connection conn, int maPhieuKham) throws SQLException {
        String sql = "INSERT INTO yeu_cau_cls (ma_phieu_kham) VALUES (?) RETURNING ma_yeu_cau";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maPhieuKham);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt("ma_yeu_cau");
            }
        }
        throw new SQLException("Không thể tạo yêu cầu CLS");
    }

    private void themChiTietYeuCauCLS(Connection conn, int maYeuCau, int maDichVu) throws SQLException {
        String sql = "INSERT INTO chi_tiet_yeu_cau_cls (ma_yeu_cau, ma_dich_vu) VALUES (?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maYeuCau);
            ps.setInt(2, maDichVu);
            ps.executeUpdate();
        }
    }

    private int taoToaThuoc(Connection conn, int maPhieuKham, int maBacSi) throws SQLException {
        String sql = "INSERT INTO toa_thuoc (ma_phieu_kham, bac_si_ke_toa) VALUES (?, ?) RETURNING ma_toa";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maPhieuKham);
            ps.setInt(2, maBacSi);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt("ma_toa");
            }
        }
        throw new SQLException("Không thể tạo toa thuốc");
    }

    private void themChiTietToa(Connection conn, int maToa, int maThuoc, int soLuong, String lieuDung, String ghiChu) throws SQLException {
        String sql = "INSERT INTO chi_tiet_toa_thuoc (ma_toa, ma_thuoc, so_luong, lieu_dung, ghi_chu) VALUES (?, ?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maToa);
            ps.setInt(2, maThuoc);
            ps.setInt(3, soLuong);
            ps.setString(4, lieuDung);
            ps.setString(5, ghiChu);
            ps.executeUpdate();
        }
    }

    private void capNhatTrangThai(Connection conn, int maTiepNhan, String trangThai) throws SQLException {
        String sql = "UPDATE tiep_nhan SET trang_thai = ? WHERE ma_tiep_nhan = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, trangThai);
            ps.setInt(2, maTiepNhan);
            ps.executeUpdate();
        }
    }
}