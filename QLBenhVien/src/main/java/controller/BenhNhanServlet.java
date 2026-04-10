package controller;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import util.DBConnection;

import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.Base64;
import java.util.HashMap;
import java.util.Map;

// === IMPORT ZXING CHO QR CODE ===
import com.google.zxing.BarcodeFormat;
import com.google.zxing.EncodeHintType;
import com.google.zxing.client.j2se.MatrixToImageWriter;
import com.google.zxing.common.BitMatrix;
import com.google.zxing.qrcode.QRCodeWriter;
import com.google.zxing.qrcode.decoder.ErrorCorrectionLevel;

@WebServlet("/BenhNhanServlet")
@MultipartConfig(maxFileSize = 16177215) // 16MB
public class BenhNhanServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    // ===================== DTO BENH NHAN =====================
    public static class BenhNhanDTO {
        private int maBenhNhan;
        private String maHoSoCu;
        private String hoTen;
        private String ngaySinh;
        private String gioiTinh;
        private String cccd;
        private String sdt;
        private Timestamp ngayDangKy;

        public BenhNhanDTO(int maBenhNhan, String maHoSoCu, String hoTen, String ngaySinh,
                           String gioiTinh, String cccd, String sdt, Timestamp ngayDangKy) {
            this.maBenhNhan = maBenhNhan;
            this.maHoSoCu = maHoSoCu;
            this.hoTen = hoTen;
            this.ngaySinh = ngaySinh;
            this.gioiTinh = gioiTinh;
            this.cccd = cccd;
            this.sdt = sdt;
            this.ngayDangKy = ngayDangKy;
        }

        public int getMaBenhNhan() { return maBenhNhan; }
        public String getMaHoSoCu() { return maHoSoCu != null ? maHoSoCu : ""; }
        public String getHoTen() { return hoTen; }
        public String getNgaySinh() { return ngaySinh; }
        public String getGioiTinh() { return gioiTinh; }
        public String getCccd() { return cccd != null ? cccd : ""; }
        public String getSdt() { return sdt != null ? sdt : ""; }
        public Timestamp getNgayDangKy() { return ngayDangKy; }
    }

    // ===================== DTO HEN KHAM =====================
    public static class HenKhamDTO {
        private int maCuocHen;
        private int maBenhNhan;
        private String hoTen, ngaySinh, gioiTinh, ngayHen, thoiGianHen, tenKhoa, tenBacSi, mucDichKham, trangThai;

        public HenKhamDTO(int maCuocHen, int maBenhNhan, String hoTen, String ngaySinh, String gioiTinh,
                          String ngayHen, String thoiGianHen, String tenKhoa, String tenBacSi,
                          String mucDichKham, String trangThai) {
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
        }

        public int getMaCuocHen() { return maCuocHen; }
        public int getMaBenhNhan() { return maBenhNhan; }
        public String getHoTen() { return hoTen; }
        public String getNgaySinh() { return ngaySinh; }
        public String getGioiTinh() { return gioiTinh; }
        public String getNgayHen() { return ngayHen; }
        public String getThoiGianHen() { return thoiGianHen; }
        public String getTenKhoa() { return tenKhoa != null ? tenKhoa : "Chưa chọn"; }
        public String getTenBacSi() { return tenBacSi != null ? tenBacSi : "Chưa chọn"; }
        public String getMucDichKham() { return mucDichKham; }
        public String getTrangThai() { return trangThai != null ? trangThai : "moi"; }
    }

    // ===================== DTO KHOA & BÁC SĨ =====================
    public static class KhoaDTO {
        private int maKhoa;
        private String tenKhoa;
        public KhoaDTO(int maKhoa, String tenKhoa) { this.maKhoa = maKhoa; this.tenKhoa = tenKhoa; }
        public int getMaKhoa() { return maKhoa; }
        public String getTenKhoa() { return tenKhoa; }
    }

    public static class BacSiDTO {
        private int maNhanVien;
        private String hoTen;
        public BacSiDTO(int maNhanVien, String hoTen) { this.maNhanVien = maNhanVien; this.hoTen = hoTen; }
        public int getMaNhanVien() { return maNhanVien; }
        public String getHoTen() { return hoTen; }
    }

    // ===================== CONTROLLER LOGIC =====================

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");

        if ("timkiem".equals(action)) {
            timKiem(request, response);
        } else if ("danhsachhen".equals(action)) {
            danhSachHenHomNay(request, response);
        } else if ("chitiet".equals(action)) {
            chiTietBenhNhan(request, response);
        } else if ("laythongtinsua".equals(action)) {
            // [MỚI] Chức năng lấy thông tin để hiển thị lên form sửa
            layThongTinDeSua(request, response);
        } else if ("xoa".equals(action)) {
            // [MỚI] Chức năng xóa bệnh nhân
            xoaBenhNhan(request, response);
        } else {
            danhSachTatCaBenhNhan(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");
        
        if ("dangky".equals(action)) {
            dangKyBenhNhanMoi(request, response);
        } else if ("capnhat".equals(action)) {
            // [MỚI] Chức năng cập nhật thông tin
            capNhatBenhNhan(request, response);
        }
    }

    // ==================== HÀM HỖ TRỢ: TẠO QR CODE (DÙNG CHUNG) ====================
    private void taoQRCaNhan(HttpServletRequest request, int maBenhNhan, 
                             String hoTen, String ngaySinh, String gioiTinh, String cccd, String sdt,
                             String quocTich, String danToc, String diaChi, 
                             String nguoiThanInfo, String tienSuCaNhan, String tienSuGiaDinh) {
        try {
            String qrDirPath = getServletContext().getRealPath("/resources/data/qrcode/");
            File qrDir = new File(qrDirPath);
            if (!qrDir.exists()) {
                qrDir.mkdirs();
            }

            StringBuilder qrContent = new StringBuilder();
            qrContent.append("BỆNH VIỆN ĐA KHOA ABC\n");
            qrContent.append("═════════════════════\n");
            qrContent.append("Mã BN: ").append(String.format("%06d", maBenhNhan)).append("\n");
            qrContent.append("Họ tên: ").append(hoTen != null ? hoTen : "").append("\n");
            qrContent.append("Ngày sinh: ").append(ngaySinh != null ? ngaySinh : "").append("\n");
            qrContent.append("Giới tính: ").append(gioiTinh != null ? gioiTinh : "").append("\n");
            qrContent.append("CCCD: ").append(cccd != null ? cccd : "").append("\n");
            qrContent.append("SĐT: ").append(sdt != null ? sdt : "").append("\n");
            qrContent.append("Quốc tịch: ").append(quocTich != null ? quocTich : "").append(" - Dân tộc: ").append(danToc != null ? danToc : "").append("\n");
            qrContent.append("Địa chỉ: ").append(diaChi).append("\n");
            qrContent.append("Người thân: ").append(nguoiThanInfo).append("\n");
            qrContent.append("Tiền sử CN: ").append(tienSuCaNhan != null ? tienSuCaNhan : "").append("\n");
            qrContent.append("Tiền sử GĐ: ").append(tienSuGiaDinh != null ? tienSuGiaDinh : "").append("\n");
            qrContent.append("═════════════════════\n");
            qrContent.append("Ngày cập nhật: ").append(new java.text.SimpleDateFormat("dd/MM/yyyy HH:mm").format(new java.util.Date()));

            Map<EncodeHintType, Object> hints = new HashMap<>();
            hints.put(EncodeHintType.ERROR_CORRECTION, ErrorCorrectionLevel.H);
            hints.put(EncodeHintType.CHARACTER_SET, "UTF-8");
            hints.put(EncodeHintType.MARGIN, 2);

            QRCodeWriter qrWriter = new QRCodeWriter();
            BitMatrix matrix = qrWriter.encode(qrContent.toString(), BarcodeFormat.QR_CODE, 400, 400, hints);

            String fileName = "QR_BN" + String.format("%06d", maBenhNhan) + ".png";
            File qrFile = new File(qrDirPath + fileName);
            MatrixToImageWriter.writeToFile(matrix, "png", qrFile);

            System.out.println("QR tạo thành công cho BN" + maBenhNhan + " tại: " + qrFile.getAbsolutePath());

        } catch (Exception e) {
            System.err.println("Lỗi tạo QR: " + e.getMessage());
            e.printStackTrace();
        }
    }

    // ==================== CHỨC NĂNG 1: ĐĂNG KÝ BỆNH NHÂN ====================
    private void dangKyBenhNhanMoi(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            String sql = "INSERT INTO ext.benh_nhan (" +
                         "ho_ten, ngay_sinh, gioi_tinh, quoc_tich, dan_toc, cccd, " +
                         "dia_chi_tinh, dia_chi_xa, dia_chi_chi_tiet, sdt, " +
                         "ho_ten_nguoi_than, sdt_nguoi_than, tien_su_benh_ca_nhan, " +
                         "tien_su_benh_gia_dinh, nguoi_tao_dang_ky, anh_ca_nhan) " +
                         "VALUES (?, ?::date, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?) " +
                         "RETURNING ma_benh_nhan";

            ps = conn.prepareStatement(sql);
            ps.setString(1, request.getParameter("hoTen"));
            ps.setString(2, request.getParameter("ngaySinh"));
            ps.setString(3, request.getParameter("gioiTinh"));
            ps.setString(4, request.getParameter("quocTich"));
            ps.setString(5, request.getParameter("danToc"));
            ps.setString(6, request.getParameter("cccd"));
            ps.setString(7, request.getParameter("diaChiTinh"));
            ps.setString(8, request.getParameter("diaChiXa"));
            ps.setString(9, request.getParameter("diaChiChiTiet"));
            ps.setString(10, request.getParameter("sdt"));
            ps.setString(11, request.getParameter("hoTenNguoiThan"));
            ps.setString(12, request.getParameter("sdtNguoiThan"));
            ps.setString(13, request.getParameter("tienSuBenhCaNhan"));
            ps.setString(14, request.getParameter("tienSuBenhGiaDinh"));

            Object maNhanVienObj = request.getSession().getAttribute("maNhanVien");
            ps.setObject(15, maNhanVienObj != null ? maNhanVienObj : null);

            Part filePart = request.getPart("anhCaNhan");
            if (filePart != null && filePart.getSize() > 0) {
                InputStream inputStream = filePart.getInputStream();
                ps.setBinaryStream(16, inputStream, (int) filePart.getSize());
            } else {
                ps.setNull(16, Types.BINARY);
            }

            rs = ps.executeQuery();
            if (rs.next()) {
                int maBenhNhanMoi = rs.getInt(1);
                
                // === GỌI HÀM TẠO QR ===
                String diaChi = (request.getParameter("diaChiChiTiet") + ", " + 
                                 request.getParameter("diaChiXa") + ", " + 
                                 request.getParameter("diaChiTinh")).replace("null", "");
                String nguoiThan = request.getParameter("hoTenNguoiThan") + " (" + request.getParameter("sdtNguoiThan") + ")";

                taoQRCaNhan(request, maBenhNhanMoi, 
                            request.getParameter("hoTen"), request.getParameter("ngaySinh"), request.getParameter("gioiTinh"),
                            request.getParameter("cccd"), request.getParameter("sdt"), request.getParameter("quocTich"),
                            request.getParameter("danToc"), diaChi, nguoiThan, 
                            request.getParameter("tienSuBenhCaNhan"), request.getParameter("tienSuBenhGiaDinh"));

                request.getSession().setAttribute("success", "Đăng ký thành công! Mã BN: " + maBenhNhanMoi);
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.getSession().setAttribute("error", "Lỗi đăng ký: " + e.getMessage());
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }
        response.sendRedirect("BenhNhanServlet");
    }

    // ==================== CHỨC NĂNG 2: CẬP NHẬT BỆNH NHÂN ====================
    private void capNhatBenhNhan(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String maBNStr = request.getParameter("maBenhNhan");
        if (maBNStr == null || maBNStr.isEmpty()) {
            response.sendRedirect("BenhNhanServlet");
            return;
        }
        int maBenhNhan = Integer.parseInt(maBNStr);

        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBConnection.getConnection();
            Part filePart = request.getPart("anhCaNhan");
            boolean coAnhMoi = (filePart != null && filePart.getSize() > 0);

            String sql;
            // Nếu người dùng upload ảnh mới thì cập nhật cả cột anh_ca_nhan, nếu không thì giữ nguyên
            if (coAnhMoi) {
                sql = "UPDATE ext.benh_nhan SET " +
                      "ho_ten=?, ngay_sinh=?::date, gioi_tinh=?, quoc_tich=?, dan_toc=?, cccd=?, " +
                      "dia_chi_tinh=?, dia_chi_xa=?, dia_chi_chi_tiet=?, sdt=?, " +
                      "ho_ten_nguoi_than=?, sdt_nguoi_than=?, tien_su_benh_ca_nhan=?, " +
                      "tien_su_benh_gia_dinh=?, anh_ca_nhan=? " +
                      "WHERE ma_benh_nhan=?";
            } else {
                sql = "UPDATE ext.benh_nhan SET " +
                      "ho_ten=?, ngay_sinh=?::date, gioi_tinh=?, quoc_tich=?, dan_toc=?, cccd=?, " +
                      "dia_chi_tinh=?, dia_chi_xa=?, dia_chi_chi_tiet=?, sdt=?, " +
                      "ho_ten_nguoi_than=?, sdt_nguoi_than=?, tien_su_benh_ca_nhan=?, " +
                      "tien_su_benh_gia_dinh=? " +
                      "WHERE ma_benh_nhan=?";
            }

            ps = conn.prepareStatement(sql);
            ps.setString(1, request.getParameter("hoTen"));
            ps.setString(2, request.getParameter("ngaySinh"));
            ps.setString(3, request.getParameter("gioiTinh"));
            ps.setString(4, request.getParameter("quocTich"));
            ps.setString(5, request.getParameter("danToc"));
            ps.setString(6, request.getParameter("cccd"));
            ps.setString(7, request.getParameter("diaChiTinh"));
            ps.setString(8, request.getParameter("diaChiXa"));
            ps.setString(9, request.getParameter("diaChiChiTiet"));
            ps.setString(10, request.getParameter("sdt"));
            ps.setString(11, request.getParameter("hoTenNguoiThan"));
            ps.setString(12, request.getParameter("sdtNguoiThan"));
            ps.setString(13, request.getParameter("tienSuBenhCaNhan"));
            ps.setString(14, request.getParameter("tienSuBenhGiaDinh"));

            if (coAnhMoi) {
                ps.setBinaryStream(15, filePart.getInputStream(), (int) filePart.getSize());
                ps.setInt(16, maBenhNhan);
            } else {
                ps.setInt(15, maBenhNhan);
            }

            int rows = ps.executeUpdate();
            if (rows > 0) {
                // === CẬP NHẬT THÀNH CÔNG -> TẠO LẠI QR MỚI ===
                String diaChi = (request.getParameter("diaChiChiTiet") + ", " + 
                                 request.getParameter("diaChiXa") + ", " + 
                                 request.getParameter("diaChiTinh")).replace("null", "");
                String nguoiThan = request.getParameter("hoTenNguoiThan") + " (" + request.getParameter("sdtNguoiThan") + ")";

                taoQRCaNhan(request, maBenhNhan, 
                            request.getParameter("hoTen"), request.getParameter("ngaySinh"), request.getParameter("gioiTinh"),
                            request.getParameter("cccd"), request.getParameter("sdt"), request.getParameter("quocTich"),
                            request.getParameter("danToc"), diaChi, nguoiThan, 
                            request.getParameter("tienSuBenhCaNhan"), request.getParameter("tienSuBenhGiaDinh"));

                request.getSession().setAttribute("success", "Cập nhật thành công bệnh nhân " + maBenhNhan);
            } else {
                request.getSession().setAttribute("error", "Không tìm thấy bệnh nhân để cập nhật!");
            }

        } catch (Exception e) {
            e.printStackTrace();
            request.getSession().setAttribute("error", "Lỗi cập nhật: " + e.getMessage());
        } finally {
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }
        
        // Quay lại trang chi tiết sau khi sửa
        response.sendRedirect("BenhNhanServlet?action=chitiet&maBN=" + maBenhNhan);
    }

    // ==================== CHỨC NĂNG 3: XÓA BỆNH NHÂN ====================
    private void xoaBenhNhan(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String maBNStr = request.getParameter("maBN");
        if (maBNStr == null) {
            response.sendRedirect("BenhNhanServlet");
            return;
        }

        try (Connection conn = DBConnection.getConnection()) {
            int maBenhNhan = Integer.parseInt(maBNStr);
            
            // Câu lệnh xóa
            String sql = "DELETE FROM ext.benh_nhan WHERE ma_benh_nhan = ?";
            
            try (PreparedStatement ps = conn.prepareStatement(sql)) {
                ps.setInt(1, maBenhNhan);
                int rows = ps.executeUpdate();
                
                if (rows > 0) {
                    // Xóa thành công trong DB -> Xóa file QR Code
                    String qrDirPath = getServletContext().getRealPath("/resources/data/qrcode/");
                    String fileName = "QR_BN" + String.format("%06d", maBenhNhan) + ".png";
                    File qrFile = new File(qrDirPath + fileName);
                    if (qrFile.exists()) {
                        qrFile.delete();
                    }
                    request.getSession().setAttribute("success", "Đã xóa bệnh nhân mã " + maBenhNhan);
                } else {
                    request.getSession().setAttribute("error", "Không tìm thấy bệnh nhân để xóa.");
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
            // Xử lý lỗi khóa ngoại (ví dụ bệnh nhân đang có lịch sử khám chữa bệnh)
            if (e.getSQLState().startsWith("23")) {
                request.getSession().setAttribute("error", "Không thể xóa: Bệnh nhân này đang có dữ liệu khám chữa bệnh!");
            } else {
                request.getSession().setAttribute("error", "Lỗi khi xóa: " + e.getMessage());
            }
        } catch (Exception e) {
            request.getSession().setAttribute("error", "Lỗi hệ thống: " + e.getMessage());
        }
        
        response.sendRedirect("BenhNhanServlet");
    }

    // ==================== CÁC HÀM XEM DANH SÁCH & CHI TIẾT ====================

    private void danhSachHenHomNay(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<HenKhamDTO> list = new ArrayList<>();
        String sql = "SELECT hk.ma_cuoc_hen, hk.ma_benh_nhan, bn.ho_ten, bn.ngay_sinh::text, bn.gioi_tinh, " +
                     "hk.ngay_hen::text, hk.thoi_gian_hen::text, kp.ten_khoa, nv.ho_ten AS ten_bs, " +
                     "hk.muc_dich_kham, hk.trang_thai " +
                     "FROM ext.hen_kham hk " +
                     "JOIN ext.benh_nhan bn ON hk.ma_benh_nhan = bn.ma_benh_nhan " +
                     "LEFT JOIN ext.khoa_phong kp ON hk.ma_khoa = kp.ma_khoa " +
                     "LEFT JOIN ext.nhan_vien nv ON hk.ma_bac_si = nv.ma_nhan_vien " +
                     "WHERE hk.ngay_hen = CURRENT_DATE " +
                     "ORDER BY hk.thoi_gian_hen";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new HenKhamDTO(
                    rs.getInt("ma_cuoc_hen"), rs.getInt("ma_benh_nhan"), rs.getString("ho_ten"),
                    rs.getString("ngay_sinh"), rs.getString("gioi_tinh"), rs.getString("ngay_hen"),
                    rs.getString("thoi_gian_hen"), rs.getString("ten_khoa"), rs.getString("ten_bs"),
                    rs.getString("muc_dich_kham"), rs.getString("trang_thai")
                ));
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        request.setAttribute("danhSachHen", list);
        loadDanhSachKhoaVaBacSi(request);
        forward(request, response, "tiepnhan.jsp");
    }

    private void loadDanhSachKhoaVaBacSi(HttpServletRequest request) {
        List<KhoaDTO> danhSachKhoa = new ArrayList<>();
        List<BacSiDTO> danhSachBacSi = new ArrayList<>();

        try (Connection conn = DBConnection.getConnection()) {
            String sqlKhoa = "SELECT ma_khoa, ten_khoa FROM ext.khoa_phong ORDER BY ten_khoa";
            try (PreparedStatement ps = conn.prepareStatement(sqlKhoa);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    danhSachKhoa.add(new KhoaDTO(rs.getInt("ma_khoa"), rs.getString("ten_khoa")));
                }
            }

            String sqlBacSi = "SELECT ma_nhan_vien, ho_ten FROM ext.nhan_vien " +
                              "WHERE LOWER(chuc_vu) LIKE '%bác sĩ%' OR LOWER(chuc_vu) LIKE '%bs%' " +
                              "ORDER BY ho_ten";
            try (PreparedStatement ps = conn.prepareStatement(sqlBacSi);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    danhSachBacSi.add(new BacSiDTO(rs.getInt("ma_nhan_vien"), rs.getString("ho_ten")));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        request.setAttribute("danhSachKhoa", danhSachKhoa);
        request.setAttribute("danhSachBacSi", danhSachBacSi);
    }

    private void timKiem(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String keyword = request.getParameter("keyword");
        List<BenhNhanDTO> list = new ArrayList<>();
        String sql = "SELECT ma_benh_nhan, ma_ho_so_cu, ho_ten, ngay_sinh::text, gioi_tinh, cccd, sdt, ngay_dang_ky " +
                     "FROM ext.benh_nhan " +
                     "WHERE ho_ten ILIKE ? OR cccd ILIKE ? OR sdt ILIKE ? OR ma_ho_so_cu ILIKE ? " +
                     "ORDER BY ngay_dang_ky DESC LIMIT 50";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            String like = "%" + (keyword == null ? "" : keyword.trim()) + "%";
            for (int i = 1; i <= 4; i++) ps.setString(i, like);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(new BenhNhanDTO(
                        rs.getInt("ma_benh_nhan"), rs.getString("ma_ho_so_cu"), rs.getString("ho_ten"),
                        rs.getString("ngay_sinh"), rs.getString("gioi_tinh"), rs.getString("cccd"),
                        rs.getString("sdt"), rs.getTimestamp("ngay_dang_ky")
                    ));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        request.setAttribute("danhSachBN", list);
        request.setAttribute("keyword", keyword);
        request.setAttribute("titleDS", null);
        loadDanhSachKhoaVaBacSi(request);
        forward(request, response, "tiepnhan.jsp");
    }

    private void danhSachTatCaBenhNhan(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<BenhNhanDTO> list = new ArrayList<>();
        String sql = "SELECT ma_benh_nhan, ma_ho_so_cu, ho_ten, ngay_sinh::text, gioi_tinh, cccd, sdt, ngay_dang_ky " +
                     "FROM ext.benh_nhan ORDER BY ngay_dang_ky DESC LIMIT 50";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(new BenhNhanDTO(
                    rs.getInt("ma_benh_nhan"), rs.getString("ma_ho_so_cu"), rs.getString("ho_ten"),
                    rs.getString("ngay_sinh"), rs.getString("gioi_tinh"), rs.getString("cccd"),
                    rs.getString("sdt"), rs.getTimestamp("ngay_dang_ky")
                ));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        request.setAttribute("danhSachBN", list);
        request.setAttribute("titleDS", "Toàn bộ danh sách bệnh nhân");
        request.setAttribute("keyword", "");
        loadDanhSachKhoaVaBacSi(request);
        forward(request, response, "tiepnhan.jsp");
    }

    private void chiTietBenhNhan(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String maBNStr = request.getParameter("maBN");
        if (maBNStr == null || maBNStr.trim().isEmpty()) {
            request.getSession().setAttribute("error", "Không có mã bệnh nhân!");
            response.sendRedirect("BenhNhanServlet");
            return;
        }

        int maBN = Integer.parseInt(maBNStr.trim());
        String sql = "SELECT ma_benh_nhan, ma_ho_so_cu, ho_ten, ngay_sinh::text AS ngay_sinh_str, gioi_tinh, " +
                     "cccd, sdt, quoc_tich, dan_toc, dia_chi_tinh, dia_chi_xa, dia_chi_chi_tiet, " +
                     "ho_ten_nguoi_than, sdt_nguoi_than, tien_su_benh_ca_nhan, tien_su_benh_gia_dinh, " +
                     "anh_ca_nhan " +
                     "FROM ext.benh_nhan WHERE ma_benh_nhan = ?";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, maBN);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    request.setAttribute("maBenhNhan", maBN);
                    request.setAttribute("maHoSoCu", rs.getString("ma_ho_so_cu"));
                    request.setAttribute("hoTen", rs.getString("ho_ten"));
                    request.setAttribute("ngaySinh", rs.getString("ngay_sinh_str"));
                    request.setAttribute("gioiTinh", rs.getString("gioi_tinh"));
                    request.setAttribute("cccd", rs.getString("cccd"));
                    request.setAttribute("sdt", rs.getString("sdt"));
                    request.setAttribute("quocTich", rs.getString("quoc_tich"));
                    request.setAttribute("danToc", rs.getString("dan_toc"));
                    request.setAttribute("diaChiTinh", rs.getString("dia_chi_tinh"));
                    request.setAttribute("diaChiXa", rs.getString("dia_chi_xa"));
                    request.setAttribute("diaChiChiTiet", rs.getString("dia_chi_chi_tiet"));
                    request.setAttribute("hoTenNguoiThan", rs.getString("ho_ten_nguoi_than"));
                    request.setAttribute("sdtNguoiThan", rs.getString("sdt_nguoi_than"));
                    request.setAttribute("tienSuCaNhan", rs.getString("tien_su_benh_ca_nhan"));
                    request.setAttribute("tienSuGiaDinh", rs.getString("tien_su_benh_gia_dinh"));

                    byte[] anhBytes = rs.getBytes("anh_ca_nhan");
                    if (anhBytes != null && anhBytes.length > 0) {
                        String base64Image = Base64.getEncoder().encodeToString(anhBytes);
                        request.setAttribute("anhBase64", "data:image/jpeg;base64," + base64Image);
                    }
                } else {
                    request.getSession().setAttribute("error", "Không tìm thấy bệnh nhân!");
                    response.sendRedirect("BenhNhanServlet");
                    return;
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.getSession().setAttribute("error", "Lỗi tải thông tin: " + e.getMessage());
            response.sendRedirect("BenhNhanServlet");
            return;
        }

        forward(request, response, "chitiet_benhnhan.jsp");
    }

    // [MỚI] Hàm lấy thông tin để hiển thị form sửa (tái sử dụng logic query của chi tiết)
    private void layThongTinDeSua(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String maBNStr = request.getParameter("maBN");
        if (maBNStr != null) {
            // Tạm thời gọi lại hàm chiTietBenhNhan để set attributes
            // Nhưng thay vì forward đến 'chitiet_benhnhan.jsp' ở cuối hàm đó, 
            // ta cần copy logic query ra hoặc điều hướng khéo léo.
            // Để code đơn giản và không bị lặp, tôi sẽ thực hiện query lại ở đây:
            
            int maBN = Integer.parseInt(maBNStr.trim());
            String sql = "SELECT ma_benh_nhan, ho_ten, ngay_sinh::text AS ngay_sinh_str, gioi_tinh, " +
                         "cccd, sdt, quoc_tich, dan_toc, dia_chi_tinh, dia_chi_xa, dia_chi_chi_tiet, " +
                         "ho_ten_nguoi_than, sdt_nguoi_than, tien_su_benh_ca_nhan, tien_su_benh_gia_dinh, anh_ca_nhan " +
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
                        request.setAttribute("cccd", rs.getString("cccd"));
                        request.setAttribute("sdt", rs.getString("sdt"));
                        request.setAttribute("quocTich", rs.getString("quoc_tich"));
                        request.setAttribute("danToc", rs.getString("dan_toc"));
                        request.setAttribute("diaChiTinh", rs.getString("dia_chi_tinh"));
                        request.setAttribute("diaChiXa", rs.getString("dia_chi_xa"));
                        request.setAttribute("diaChiChiTiet", rs.getString("dia_chi_chi_tiet"));
                        request.setAttribute("hoTenNguoiThan", rs.getString("ho_ten_nguoi_than"));
                        request.setAttribute("sdtNguoiThan", rs.getString("sdt_nguoi_than"));
                        request.setAttribute("tienSuCaNhan", rs.getString("tien_su_benh_ca_nhan"));
                        request.setAttribute("tienSuGiaDinh", rs.getString("tien_su_benh_gia_dinh"));
                        // Có thể load ảnh nếu muốn hiển thị ảnh cũ
                    }
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
            
            // Forward đến trang JSP dành riêng cho việc sửa
            forward(request, response, "sua_benhnhan.jsp");
        }
    }

    private void forward(HttpServletRequest req, HttpServletResponse resp, String page)
            throws ServletException, IOException {
        RequestDispatcher rd = req.getRequestDispatcher(page);
        rd.forward(req, resp);
    }
}