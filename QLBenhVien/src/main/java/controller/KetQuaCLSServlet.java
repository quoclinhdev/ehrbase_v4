package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import util.DBConnection;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * KetQuaCLSServlet – Quản lý kết quả cận lâm sàng (CLS)
 *
 * LUỒNG NGHIỆP VỤ:
 *   Bác sĩ (KhamBenhServlet) chỉ định CLS
 *     → INSERT ext.yeu_cau_cls + ext.chi_tiet_yeu_cau_cls
 *     → Kỹ thuật viên vào servlet này để nhập kết quả
 *     → INSERT ext.ket_qua_cls (1 bản ghi / chi_tiet_yeu_cau)
 *     → Bác sĩ xem kết quả qua action=xem hoặc trong XemPhieuKhamServlet
 *
 * URL MAPPING:
 *   GET  /KetQuaCLSServlet                         → danh sách yêu cầu CLS chờ thực hiện
 *   GET  /KetQuaCLSServlet?action=nhap&id={maCT}   → form nhập kết quả cho 1 dịch vụ
 *   GET  /KetQuaCLSServlet?action=xem&id={maCT}    → xem kết quả đã có
 *   GET  /KetQuaCLSServlet?action=anh&id={maKQ}    → trả về ảnh (stream image/jpeg)
 *   POST /KetQuaCLSServlet?action=luu              → lưu kết quả (kỹ thuật viên)
 *   POST /KetQuaCLSServlet?action=duyet            → bác sĩ ký duyệt kết quả
 */
@WebServlet("/KetQuaCLSServlet")
@MultipartConfig(maxFileSize = 16_000_000) // 16MB cho ảnh X-quang, siêu âm
public class KetQuaCLSServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // ===================== DTOs =====================

    /** Một dịch vụ CLS đã được chỉ định, kèm trạng thái thực hiện */
    public static class ChiTietYeuCauDTO {
        public int maChiTietYeuCau;
        public int maYeuCau;
        public int maPhieuKham;
        public String tenDichVu;
        public String loaiDichVu;
        public String hoTenBN;
        public int maBenhNhan;
        public String ngayYeuCau;
        public String trangThaiYeuCau;  // cho_thuc_hien / dang_thuc_hien / hoan_thanh
        public boolean daCoKetQua;      // true nếu đã có bản ghi trong ket_qua_cls

        // Getters cho JSP (EL expression)
        public int getMaChiTietYeuCau()  { return maChiTietYeuCau; }
        public int getMaYeuCau()          { return maYeuCau; }
        public int getMaPhieuKham()       { return maPhieuKham; }
        public String getTenDichVu()      { return tenDichVu; }
        public String getLoaiDichVu()     { return loaiDichVu; }
        public String getHoTenBN()        { return hoTenBN; }
        public int getMaBenhNhan()        { return maBenhNhan; }
        public String getNgayYeuCau()     { return ngayYeuCau; }
        public String getTrangThaiYeuCau(){ return trangThaiYeuCau; }
        public boolean isDaCoKetQua()     { return daCoKetQua; }
    }

    /** Kết quả CLS đã nhập */
    public static class KetQuaCLSDTO {
        public int maKetQua;
        public int maChiTietYeuCau;
        public String ngayThucHien;
        public String tenKyThuatVien;
        public String tenBacSiDoc;
        public String ketQuaMoTa;
        public String ketLuan;
        public boolean coAnh;           // true nếu có ảnh lưu trên server

        public int getMaKetQua()            { return maKetQua; }
        public int getMaChiTietYeuCau()     { return maChiTietYeuCau; }
        public String getNgayThucHien()     { return ngayThucHien; }
        public String getTenKyThuatVien()   { return tenKyThuatVien; }
        public String getTenBacSiDoc()      { return tenBacSiDoc; }
        public String getKetQuaMoTa()       { return ketQuaMoTa; }
        public String getKetLuan()          { return ketLuan; }
        public boolean isCoAnh()            { return coAnh; }
    }

    // ===================== ROUTING =====================

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // Kiểm tra đăng nhập
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) action = "list";

        try {
            switch (action) {
                case "nhap":
                    showFormNhap(request, response);
                    break;
                case "xem":
                    xemKetQua(request, response);
                    break;
                case "anh":
                    serveAnh(request, response);
                    break;
                default:
                    danhSachYeuCau(request, response);
                    break;
            }
        } catch (SQLException e) {
            e.printStackTrace();
            request.setAttribute("error", "Lỗi cơ sở dữ liệu: " + e.getMessage());
            request.getRequestDispatcher("ket_qua_cls.jsp").forward(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // Kiểm tra đăng nhập
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String action = request.getParameter("action");
        if (action == null) action = "";

        try {
            switch (action) {
                case "luu":
                    luuKetQua(request, response);
                    break;
                case "duyet":
                    duyetKetQua(request, response);
                    break;
                default:
                    response.sendRedirect("KetQuaCLSServlet");
            }
        } catch (SQLException e) {
            e.printStackTrace();
            request.getSession().setAttribute("error", "Lỗi khi lưu kết quả: " + e.getMessage());
            response.sendRedirect("KetQuaCLSServlet");
        }
    }

    // ===================== GET HANDLERS =====================

    /**
     * Danh sách tất cả yêu cầu CLS – có thể lọc theo trạng thái và ngày
     * Kỹ thuật viên thấy "chờ thực hiện", bác sĩ thấy "đã có kết quả"
     */
    private void danhSachYeuCau(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {

        String trangThai = request.getParameter("trangThai"); // cho_thuc_hien / hoan_thanh / all
        String tuNgay    = request.getParameter("tuNgay");
        String denNgay   = request.getParameter("denNgay");

        if (trangThai == null || trangThai.isEmpty()) trangThai = "cho_thuc_hien";

        List<ChiTietYeuCauDTO> list = new ArrayList<>();

        StringBuilder sql = new StringBuilder("""
            SELECT
                ct.ma_chi_tiet_yeu_cau,
                ct.ma_yeu_cau,
                yc.ma_phieu_kham,
                dm.ten_dich_vu,
                dm.loai_dich_vu,
                bn.ho_ten   AS ho_ten_bn,
                bn.ma_benh_nhan,
                yc.ngay_yeu_cau::text  AS ngay_yeu_cau,
                yc.trang_thai          AS trang_thai_yc,
                (SELECT COUNT(*) FROM ext.ket_qua_cls kq
                 WHERE kq.ma_chi_tiet_yeu_cau = ct.ma_chi_tiet_yeu_cau) AS so_ket_qua
            FROM ext.chi_tiet_yeu_cau_cls ct
            JOIN ext.yeu_cau_cls yc          ON ct.ma_yeu_cau = yc.ma_yeu_cau
            JOIN ext.danh_muc_cls dm          ON ct.ma_dich_vu = dm.ma_dich_vu
            JOIN ext.phieu_kham pk            ON yc.ma_phieu_kham = pk.ma_phieu_kham
            JOIN ext.tiep_nhan tn             ON pk.ma_tiep_nhan = tn.ma_tiep_nhan
            JOIN ext.benh_nhan bn             ON tn.ma_benh_nhan = bn.ma_benh_nhan
            WHERE 1=1
            """);

        List<Object> params = new ArrayList<>();

        // Lọc trạng thái
        if (!"all".equals(trangThai)) {
            sql.append("  AND yc.trang_thai = ? ");
            params.add(trangThai);
        }

        // Lọc ngày yêu cầu
        if (tuNgay != null && !tuNgay.isEmpty()) {
            sql.append("  AND yc.ngay_yeu_cau >= ?::date ");
            params.add(tuNgay);
        }
        if (denNgay != null && !denNgay.isEmpty()) {
            sql.append("  AND yc.ngay_yeu_cau <= ?::date + interval '1 day' ");
            params.add(denNgay);
        }

        sql.append("ORDER BY yc.ngay_yeu_cau DESC, ct.ma_chi_tiet_yeu_cau ASC");

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql.toString())) {

            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ChiTietYeuCauDTO dto = new ChiTietYeuCauDTO();
                    dto.maChiTietYeuCau = rs.getInt("ma_chi_tiet_yeu_cau");
                    dto.maYeuCau        = rs.getInt("ma_yeu_cau");
                    dto.maPhieuKham     = rs.getInt("ma_phieu_kham");
                    dto.tenDichVu       = rs.getString("ten_dich_vu");
                    dto.loaiDichVu      = rs.getString("loai_dich_vu");
                    dto.hoTenBN         = rs.getString("ho_ten_bn");
                    dto.maBenhNhan      = rs.getInt("ma_benh_nhan");
                    dto.ngayYeuCau      = rs.getString("ngay_yeu_cau");
                    dto.trangThaiYeuCau = rs.getString("trang_thai_yc");
                    dto.daCoKetQua      = rs.getInt("so_ket_qua") > 0;
                    list.add(dto);
                }
            }
        }

        request.setAttribute("danhSachYeuCau", list);
        request.setAttribute("trangThai", trangThai);
        request.setAttribute("tuNgay", tuNgay);
        request.setAttribute("denNgay", denNgay);
        request.getRequestDispatcher("ket_qua_cls.jsp").forward(request, response);
    }

    /**
     * Hiển thị form nhập kết quả cho 1 chi tiết yêu cầu CLS
     * Param: id = maChiTietYeuCau
     */
    private void showFormNhap(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {

        String idStr = request.getParameter("id");
        if (idStr == null || idStr.trim().isEmpty()) {
            response.sendRedirect("KetQuaCLSServlet");
            return;
        }

        int maChiTiet = Integer.parseInt(idStr.trim());

        // Load thông tin chi tiết yêu cầu
        ChiTietYeuCauDTO chiTiet = loadChiTietYeuCau(maChiTiet);
        if (chiTiet == null) {
            request.getSession().setAttribute("error", "Không tìm thấy yêu cầu CLS!");
            response.sendRedirect("KetQuaCLSServlet");
            return;
        }

        // Nếu đã có kết quả → redirect sang xem
        if (chiTiet.daCoKetQua) {
            response.sendRedirect("KetQuaCLSServlet?action=xem&id=" + maChiTiet);
            return;
        }

        // Load danh sách nhân viên (để chọn kỹ thuật viên thực hiện)
        List<String[]> danhSachNhanVien = loadDanhSachNhanVien();

        request.setAttribute("chiTiet", chiTiet);
        request.setAttribute("danhSachNhanVien", danhSachNhanVien);
        request.getRequestDispatcher("nhap_ket_qua_cls.jsp").forward(request, response);
    }

    /**
     * Xem kết quả CLS đã nhập
     * Param: id = maChiTietYeuCau
     */
    private void xemKetQua(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {

        String idStr = request.getParameter("id");
        if (idStr == null || idStr.trim().isEmpty()) {
            response.sendRedirect("KetQuaCLSServlet");
            return;
        }

        int maChiTiet = Integer.parseInt(idStr.trim());

        ChiTietYeuCauDTO chiTiet = loadChiTietYeuCau(maChiTiet);
        KetQuaCLSDTO ketQua      = loadKetQua(maChiTiet);

        request.setAttribute("chiTiet", chiTiet);
        request.setAttribute("ketQua", ketQua);
        request.getRequestDispatcher("xem_ket_qua_cls.jsp").forward(request, response);
    }

    /**
     * Trả về ảnh kết quả CLS (X-quang, siêu âm...) dưới dạng stream
     * Param: id = maKetQua
     */
    private void serveAnh(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {

        String idStr = request.getParameter("id");
        if (idStr == null) { response.sendError(400); return; }

        int maKetQua = Integer.parseInt(idStr.trim());

        // Lấy đường dẫn ảnh từ DB
        String duongDanAnh = null;
        String sql = "SELECT duong_dan_anh FROM ext.ket_qua_cls WHERE ma_ket_qua = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maKetQua);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) duongDanAnh = rs.getString("duong_dan_anh");
            }
        }

        if (duongDanAnh == null || duongDanAnh.isEmpty()) {
            response.sendError(404, "Không có ảnh");
            return;
        }

        // Xác định Content-Type theo đuôi file
        String lower = duongDanAnh.toLowerCase();
        String contentType = lower.endsWith(".png") ? "image/png"
                           : lower.endsWith(".gif") ? "image/gif"
                           : "image/jpeg";

        File file = new File(duongDanAnh);
        if (!file.exists()) { response.sendError(404, "File không tồn tại"); return; }

        response.setContentType(contentType);
        response.setContentLengthLong(file.length());
        Files.copy(file.toPath(), response.getOutputStream());
    }

    // ===================== POST HANDLERS =====================

    /**
     * Kỹ thuật viên lưu kết quả CLS
     * Nhận: maChiTietYeuCau, ketQuaMoTa, ketLuan, kyThuatVien, file ảnh (tùy chọn)
     */
    private void luuKetQua(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException, ServletException {

        HttpSession session = request.getSession(false);
        int maNhanVienDangNhap = session != null && session.getAttribute("maNhanVien") != null
                                 ? (Integer) session.getAttribute("maNhanVien") : 0;

        String maChiTietStr  = request.getParameter("maChiTietYeuCau");
        String ketQuaMoTa    = request.getParameter("ketQuaMoTa");
        String ketLuan       = request.getParameter("ketLuan");
        String kyThuatVienStr= request.getParameter("kyThuatVien");

        if (maChiTietStr == null || maChiTietStr.isEmpty()) {
            request.getSession().setAttribute("error", "Thiếu mã chi tiết yêu cầu!");
            response.sendRedirect("KetQuaCLSServlet");
            return;
        }

        int maChiTiet   = Integer.parseInt(maChiTietStr.trim());
        int kyThuatVien = (kyThuatVienStr != null && !kyThuatVienStr.isEmpty())
                          ? Integer.parseInt(kyThuatVienStr) : maNhanVienDangNhap;

        // Xử lý upload ảnh (tùy chọn)
        String duongDanAnh = null;
        try {
            Part filePart = request.getPart("anhKetQua");
            if (filePart != null && filePart.getSize() > 0) {
                duongDanAnh = luuFileAnh(filePart, maChiTiet);
            }
        } catch (Exception e) {
            // Không có file upload hoặc lỗi – bỏ qua, tiếp tục lưu text
            System.err.println("Không upload ảnh: " + e.getMessage());
        }

        // INSERT vào ext.ket_qua_cls
        String sqlInsert = """
            INSERT INTO ext.ket_qua_cls
                (ma_chi_tiet_yeu_cau, ngay_thuc_hien, ky_thuat_vien,
                 ket_qua_mo_ta, ket_luan, duong_dan_anh)
            VALUES (?, CURRENT_TIMESTAMP, ?, ?, ?, ?)
            RETURNING ma_ket_qua
            """;

        Connection conn = null;
        try {
            conn = DBConnection.getConnection();
            conn.setAutoCommit(false);

            int maKetQua;
            try (PreparedStatement ps = conn.prepareStatement(sqlInsert)) {
                ps.setInt(1, maChiTiet);
                ps.setObject(2, kyThuatVien > 0 ? kyThuatVien : null);
                ps.setString(3, ketQuaMoTa);
                ps.setString(4, ketLuan);
                ps.setString(5, duongDanAnh);

                try (ResultSet rs = ps.executeQuery()) {
                    if (!rs.next()) throw new SQLException("Không tạo được bản ghi kết quả");
                    maKetQua = rs.getInt("ma_ket_qua");
                }
            }

            // Cập nhật trạng thái yêu cầu CLS → hoan_thanh
            String sqlCapNhatYC = """
                UPDATE ext.yeu_cau_cls SET trang_thai = 'hoan_thanh'
                WHERE ma_yeu_cau = (
                    SELECT ma_yeu_cau FROM ext.chi_tiet_yeu_cau_cls
                    WHERE ma_chi_tiet_yeu_cau = ?
                )
                AND NOT EXISTS (
                    -- Chỉ đánh dấu hoàn thành khi TẤT CẢ dịch vụ đã có kết quả
                    SELECT 1 FROM ext.chi_tiet_yeu_cau_cls ct2
                    WHERE ct2.ma_yeu_cau = (
                        SELECT ma_yeu_cau FROM ext.chi_tiet_yeu_cau_cls
                        WHERE ma_chi_tiet_yeu_cau = ?
                    )
                    AND NOT EXISTS (
                        SELECT 1 FROM ext.ket_qua_cls kq
                        WHERE kq.ma_chi_tiet_yeu_cau = ct2.ma_chi_tiet_yeu_cau
                    )
                )
                """;
            try (PreparedStatement ps = conn.prepareStatement(sqlCapNhatYC)) {
                ps.setInt(1, maChiTiet);
                ps.setInt(2, maChiTiet);
                ps.executeUpdate();
            }

            conn.commit();
            request.getSession().setAttribute("success",
                "Đã lưu kết quả CLS thành công! Mã kết quả: " + maKetQua);
            response.sendRedirect("KetQuaCLSServlet?action=xem&id=" + maChiTiet);

        } catch (Exception e) {
            if (conn != null) try { conn.rollback(); } catch (SQLException ignored) {}
            e.printStackTrace();
            request.getSession().setAttribute("error", "Lỗi lưu kết quả: " + e.getMessage());
            response.sendRedirect("KetQuaCLSServlet?action=nhap&id=" + maChiTiet);
        } finally {
            if (conn != null) try { conn.setAutoCommit(true); conn.close(); } catch (SQLException ignored) {}
        }
    }

    /**
     * Bác sĩ ký duyệt kết quả CLS
     * Nhận: maKetQua – cập nhật bac_si_doc_ket_qua = maNhanVien đang đăng nhập
     */
    private void duyetKetQua(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {

        HttpSession session = request.getSession(false);
        int maBacSi = session != null && session.getAttribute("maNhanVien") != null
                      ? (Integer) session.getAttribute("maNhanVien") : 0;

        String maKetQuaStr       = request.getParameter("maKetQua");
        String maChiTietStr      = request.getParameter("maChiTietYeuCau");
        String ketLuanBacSi      = request.getParameter("ketLuanBacSi"); // Bác sĩ có thể bổ sung kết luận

        if (maKetQuaStr == null || maChiTietStr == null) {
            request.getSession().setAttribute("error", "Thiếu thông tin duyệt kết quả!");
            response.sendRedirect("KetQuaCLSServlet");
            return;
        }

        int maKetQua  = Integer.parseInt(maKetQuaStr.trim());
        int maChiTiet = Integer.parseInt(maChiTietStr.trim());

        String sql = """
            UPDATE ext.ket_qua_cls
            SET bac_si_doc_ket_qua = ?,
                ket_luan = CASE WHEN ? IS NOT NULL AND ? <> '' THEN ? ELSE ket_luan END
            WHERE ma_ket_qua = ?
            """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setObject(1, maBacSi > 0 ? maBacSi : null);
            ps.setString(2, ketLuanBacSi);
            ps.setString(3, ketLuanBacSi);
            ps.setString(4, ketLuanBacSi);
            ps.setInt(5, maKetQua);
            ps.executeUpdate();
        }

        request.getSession().setAttribute("success", "Đã ký duyệt kết quả CLS thành công!");
        response.sendRedirect("KetQuaCLSServlet?action=xem&id=" + maChiTiet);
    }

    // ===================== HELPER METHODS =====================

    /** Load 1 chi tiết yêu cầu CLS theo maChiTietYeuCau */
    private ChiTietYeuCauDTO loadChiTietYeuCau(int maChiTiet) throws SQLException {
        String sql = """
            SELECT
                ct.ma_chi_tiet_yeu_cau,
                ct.ma_yeu_cau,
                yc.ma_phieu_kham,
                dm.ten_dich_vu,
                dm.loai_dich_vu,
                bn.ho_ten   AS ho_ten_bn,
                bn.ma_benh_nhan,
                yc.ngay_yeu_cau::text  AS ngay_yeu_cau,
                yc.trang_thai          AS trang_thai_yc,
                (SELECT COUNT(*) FROM ext.ket_qua_cls kq
                 WHERE kq.ma_chi_tiet_yeu_cau = ct.ma_chi_tiet_yeu_cau) AS so_ket_qua
            FROM ext.chi_tiet_yeu_cau_cls ct
            JOIN ext.yeu_cau_cls yc     ON ct.ma_yeu_cau = yc.ma_yeu_cau
            JOIN ext.danh_muc_cls dm    ON ct.ma_dich_vu = dm.ma_dich_vu
            JOIN ext.phieu_kham pk      ON yc.ma_phieu_kham = pk.ma_phieu_kham
            JOIN ext.tiep_nhan tn       ON pk.ma_tiep_nhan = tn.ma_tiep_nhan
            JOIN ext.benh_nhan bn       ON tn.ma_benh_nhan = bn.ma_benh_nhan
            WHERE ct.ma_chi_tiet_yeu_cau = ?
            """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maChiTiet);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    ChiTietYeuCauDTO dto = new ChiTietYeuCauDTO();
                    dto.maChiTietYeuCau = rs.getInt("ma_chi_tiet_yeu_cau");
                    dto.maYeuCau        = rs.getInt("ma_yeu_cau");
                    dto.maPhieuKham     = rs.getInt("ma_phieu_kham");
                    dto.tenDichVu       = rs.getString("ten_dich_vu");
                    dto.loaiDichVu      = rs.getString("loai_dich_vu");
                    dto.hoTenBN         = rs.getString("ho_ten_bn");
                    dto.maBenhNhan      = rs.getInt("ma_benh_nhan");
                    dto.ngayYeuCau      = rs.getString("ngay_yeu_cau");
                    dto.trangThaiYeuCau = rs.getString("trang_thai_yc");
                    dto.daCoKetQua      = rs.getInt("so_ket_qua") > 0;
                    return dto;
                }
            }
        }
        return null;
    }

    /** Load kết quả CLS theo maChiTietYeuCau */
    private KetQuaCLSDTO loadKetQua(int maChiTiet) throws SQLException {
        String sql = """
            SELECT
                kq.ma_ket_qua,
                kq.ma_chi_tiet_yeu_cau,
                kq.ngay_thuc_hien::text AS ngay_thuc_hien,
                nv_kt.ho_ten  AS ten_ky_thuat_vien,
                nv_bs.ho_ten  AS ten_bac_si_doc,
                kq.ket_qua_mo_ta,
                kq.ket_luan,
                kq.duong_dan_anh
            FROM ext.ket_qua_cls kq
            LEFT JOIN ext.nhan_vien nv_kt ON kq.ky_thuat_vien       = nv_kt.ma_nhan_vien
            LEFT JOIN ext.nhan_vien nv_bs ON kq.bac_si_doc_ket_qua  = nv_bs.ma_nhan_vien
            WHERE kq.ma_chi_tiet_yeu_cau = ?
            ORDER BY kq.ngay_thuc_hien DESC
            LIMIT 1
            """;

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maChiTiet);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    KetQuaCLSDTO dto = new KetQuaCLSDTO();
                    dto.maKetQua           = rs.getInt("ma_ket_qua");
                    dto.maChiTietYeuCau    = rs.getInt("ma_chi_tiet_yeu_cau");
                    dto.ngayThucHien       = rs.getString("ngay_thuc_hien");
                    dto.tenKyThuatVien     = rs.getString("ten_ky_thuat_vien");
                    dto.tenBacSiDoc        = rs.getString("ten_bac_si_doc");
                    dto.ketQuaMoTa         = rs.getString("ket_qua_mo_ta");
                    dto.ketLuan            = rs.getString("ket_luan");
                    String path = rs.getString("duong_dan_anh");
                    dto.coAnh              = path != null && !path.isEmpty() && new File(path).exists();
                    return dto;
                }
            }
        }
        return null;
    }

    /** Danh sách nhân viên để chọn kỹ thuật viên thực hiện */
    private List<String[]> loadDanhSachNhanVien() throws SQLException {
        List<String[]> list = new ArrayList<>();
        String sql = "SELECT ma_nhan_vien::text, ho_ten FROM ext.nhan_vien ORDER BY ho_ten";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new String[]{ rs.getString(1), rs.getString(2) });
            }
        }
        return list;
    }

    /**
     * Lưu file ảnh upload vào thư mục trên server
     * Trả về đường dẫn tuyệt đối của file đã lưu
     */
    private String luuFileAnh(Part filePart, int maChiTiet) throws IOException {
        // Thư mục lưu ảnh CLS: /resources/data/cls_images/
        String dirPath = getServletContext().getRealPath("/resources/data/cls_images/");
        File dir = new File(dirPath);
        if (!dir.exists()) dir.mkdirs();

        // Lấy đuôi file từ submittedFileName
        String originalName = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
        String ext = originalName.contains(".")
                     ? originalName.substring(originalName.lastIndexOf("."))
                     : ".jpg";

        // Tên file: CLS_{maChiTiet}_{timestamp}.jpg
        String fileName = "CLS_" + maChiTiet + "_" + System.currentTimeMillis() + ext;
        String fullPath = dirPath + fileName;

        try (InputStream in = filePart.getInputStream()) {
            Files.copy(in, Paths.get(fullPath));
        }

        System.out.println("Đã lưu ảnh CLS: " + fullPath);
        return fullPath;
    }
}