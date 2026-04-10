<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ page import="java.sql.*" %>
<%@ page import="util.DBConnection" %>
<%@ page import="java.util.Base64" %>

<%
    // --- PHẦN LOGIC GIỮ NGUYÊN KHÔNG ĐỔI ---
    String maHenStr = request.getParameter("maHen");
    if (maHenStr == null || maHenStr.trim().isEmpty()) {
        response.sendRedirect("BenhNhanServlet");
        return;
    }
    int maHen = Integer.parseInt(maHenStr.trim());

    Integer maCuocHen = null;
    Integer maBenhNhan = null;
    String hoTen = null;
    java.util.Date ngaySinhDate = null;
    String gioiTinh = null;
    String sdt = null;
    String cccd = null;
    java.util.Date ngayHenDate = null;
    String thoiGianHen = null;
    String tenKhoa = null;
    String tenBs = null;
    String mucDichKham = null;
    String nhomBenhNhan = null;
    String hinhThuc = null;
    String anhBase64 = null;

    String sql = "SELECT hk.ma_cuoc_hen, hk.ma_benh_nhan, hk.ngay_hen, hk.thoi_gian_hen, " +
                 "hk.ma_khoa, hk.ma_bac_si, hk.muc_dich_kham, hk.nhom_benh_nhan, hk.hinh_thuc, " +
                 "bn.ho_ten, bn.ngay_sinh, bn.gioi_tinh, bn.sdt, bn.cccd, " +
                 "kp.ten_khoa, nv.ho_ten AS ten_bs, bn.anh_ca_nhan " +
                 "FROM ext.hen_kham hk " +
                 "JOIN ext.benh_nhan bn ON hk.ma_benh_nhan = bn.ma_benh_nhan " +
                 "LEFT JOIN ext.khoa_phong kp ON hk.ma_khoa = kp.ma_khoa " +
                 "LEFT JOIN ext.nhan_vien nv ON hk.ma_bac_si = nv.ma_nhan_vien " +
                 "WHERE hk.ma_cuoc_hen = ?";

    try (Connection conn = DBConnection.getConnection();
         PreparedStatement ps = conn.prepareStatement(sql)) {
        ps.setInt(1, maHen);
        try (ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                maCuocHen = rs.getInt("ma_cuoc_hen");
                maBenhNhan = rs.getInt("ma_benh_nhan");
                hoTen = rs.getString("ho_ten");
                ngaySinhDate = rs.getDate("ngay_sinh");
                gioiTinh = rs.getString("gioi_tinh");
                sdt = rs.getString("sdt");
                cccd = rs.getString("cccd");
                ngayHenDate = rs.getDate("ngay_hen");
                thoiGianHen = rs.getString("thoi_gian_hen");
                tenKhoa = rs.getString("ten_khoa");
                tenBs = rs.getString("ten_bs");
                mucDichKham = rs.getString("muc_dich_kham");
                nhomBenhNhan = rs.getString("nhom_benh_nhan");
                hinhThuc = rs.getString("hinh_thuc");

                byte[] anhBytes = rs.getBytes("anh_ca_nhan");
                if (anhBytes != null && anhBytes.length > 0) {
                    anhBase64 = "data:image/jpeg;base64," + Base64.getEncoder().encodeToString(anhBytes);
                }
            } else {
                response.sendRedirect("BenhNhanServlet");
                return;
            }
        }
    } catch (Exception e) {
        e.printStackTrace();
        response.sendRedirect("BenhNhanServlet");
        return;
    }

    request.setAttribute("maCuocHen", maCuocHen);
    request.setAttribute("maBenhNhan", maBenhNhan);
    request.setAttribute("hoTen", hoTen);
    request.setAttribute("ngaySinhDate", ngaySinhDate);
    request.setAttribute("gioiTinh", gioiTinh);
    request.setAttribute("sdt", sdt);
    request.setAttribute("cccd", cccd);
    request.setAttribute("ngayHenDate", ngayHenDate);
    request.setAttribute("thoiGianHen", thoiGianHen);
    request.setAttribute("tenKhoa", tenKhoa);
    request.setAttribute("tenBs", tenBs);
    request.setAttribute("mucDichKham", mucDichKham);
    request.setAttribute("nhomBenhNhan", nhomBenhNhan != null ? nhomBenhNhan : "Thường");
    request.setAttribute("hinhThuc", hinhThuc != null ? hinhThuc : "Ngoại trú");
    request.setAttribute("anhBase64", anhBase64);
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Phiếu Hẹn Khám - Vinmec Style A4</title>
    <link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;600;700&family=Roboto:wght@300;400;500;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
        :root {
            --vin-blue: #0f4c81;
            --vin-blue-dark: #0a365e;
            --vin-gold: #cfa05a;
            --text-color: #333;
        }

        body {
            font-family: 'Roboto', sans-serif;
            background-color: #f0f2f5;
            margin: 0;
            padding: 20px;
            color: var(--text-color);
        }

        /* --- CẤU HÌNH KHỔ A4 --- */
        .page {
            width: 210mm;
            min-height: 297mm; /* Chiều cao A4 chuẩn */
            background: white;
            margin: 0 auto;
            padding: 50px; /* Padding rộng hơn cho A4 */
            box-shadow: 0 0 15px rgba(0,0,0,0.1);
            position: relative;
            border-top: 8px solid var(--vin-blue); /* Viền dày hơn */
            box-sizing: border-box;
            display: flex;
            flex-direction: column;
        }

        /* HEADER */
        .header {
            display: flex; justify-content: space-between; align-items: flex-start;
            border-bottom: 2px solid var(--vin-gold);
            padding-bottom: 20px; margin-bottom: 40px;
        }
        .brand-section h1 {
            color: var(--vin-blue);
            font-family: 'Montserrat', sans-serif;
            font-weight: 700; font-size: 28px; margin: 0;
            text-transform: uppercase;
        }
        
        .doc-title {
            text-align: center; color: var(--vin-blue);
            font-family: 'Montserrat', sans-serif;
            font-size: 32px; font-weight: 700;
            text-transform: uppercase; margin-bottom: 40px;
            letter-spacing: 2px;
        }

        /* CONTENT GRID */
        .content-grid { display: flex; gap: 40px; margin-bottom: 40px; }
        .col-left { flex: 2; }
        .col-right { flex: 1; display: flex; flex-direction: column; align-items: center; }

        .info-group { margin-bottom: 20px; }
        .info-label { font-size: 13px; color: #777; text-transform: uppercase; font-weight: 600; margin-bottom: 5px; }
        .info-value { font-size: 16px; font-weight: 500; color: #000; border-bottom: 1px dashed #ddd; padding-bottom: 5px; display: block; width: 100%; }
        
        .row-2-col { display: flex; gap: 30px; }
        .row-2-col .info-group { flex: 1; }

        /* APPOINTMENT BOX */
        .appointment-box {
            background-color: #f8fbfd;
            border: 1px solid #e1e8ed;
            border-left: 6px solid var(--vin-gold);
            padding: 25px;
            margin: 30px 0;
            border-radius: 6px;
        }
        .apt-time-big { font-size: 40px; color: var(--vin-blue); font-weight: 700; font-family: 'Montserrat', sans-serif; }
        .apt-date-big { font-size: 20px; color: var(--vin-blue-dark); font-weight: 600; }

        /* QR & IMAGE */
        .qr-frame { border: 1px solid #ddd; padding: 10px; border-radius: 8px; margin-bottom: 20px; }
        .qr-code { width: 160px; height: 160px; display: block; object-fit: contain; }
        .patient-img { width: 120px; height: 160px; object-fit: cover; border-radius: 4px; border: 1px solid #ccc; box-shadow: 0 4px 8px rgba(0,0,0,0.1); }

        /* --- PHẦN HƯỚNG DẪN (DÀNH CHO A4) --- */
        .instructions {
            margin-top: auto; /* Đẩy xuống gần cuối */
            background: #f9f9f9;
            padding: 20px;
            border-radius: 8px;
            font-size: 13px;
            color: #555;
            border: 1px dashed #ccc;
        }
        .instructions h5 { color: var(--vin-blue); margin: 0 0 10px 0; font-size: 14px; text-transform: uppercase; }
        .instructions ul { margin: 0; padding-left: 20px; }
        .instructions li { margin-bottom: 5px; }

        .footer {
            margin-top: 30px;
            border-top: 1px solid #eee;
            padding-top: 20px;
            font-size: 13px;
            color: #666;
            text-align: center;
            font-style: italic;
        }

        .action-bar { text-align: center; margin-top: 30px; padding-bottom: 50px; }
        .btn { padding: 15px 30px; border: none; border-radius: 5px; font-weight: 600; cursor: pointer; text-decoration: none; display: inline-block; margin: 0 10px; font-size: 16px; }
        .btn-print { background-color: var(--vin-blue); color: white; box-shadow: 0 4px 15px rgba(15, 76, 129, 0.3); }
        .btn-print:hover { background-color: var(--vin-blue-dark); }
        .btn-back { background-color: #e0e0e0; color: #333; }

        /* --- IN ẤN A4 --- */
        @media print {
            body { background: none; margin: 0; padding: 0; }
            .action-bar { display: none !important; }
            .page {
                width: 100%; height: 100%; max-width: none; box-shadow: none; 
                margin: 0; padding: 40px; border-top: none;
            }
            .header { border-bottom-color: #000; }
            .appointment-box, .instructions { -webkit-print-color-adjust: exact; }
            
            /* Thiết lập khổ giấy A4 Đứng */
            @page { 
                size: A4 portrait; 
                margin: 0; 
            }
        }
    </style>
</head>
<body>

    <div class="page">
        <div class="header">
            <div class="brand-section">
                <div style="display: flex; align-items: center; gap: 15px;">
                    <i class="fas fa-hospital-symbol" style="font-size: 40px; color: var(--vin-gold);"></i>
                    <div>
                        <h1>VINMEC <span style="font-weight: 300; font-size: 20px;">HOSPITAL</span></h1>
                        <p style="margin-top: 5px; font-size: 12px;">458 Minh Khai, Hai Bà Trưng, Hà Nội</p>
                        <p style="margin: 0; font-size: 12px;">Hotline: <strong>1900 23 23 89</strong></p>
                    </div>
                </div>
            </div>
            <div class="meta-info" style="text-align: right;">
                <p style="margin: 0;"><strong>Mã phiếu:</strong> #${maCuocHen}</p>
                <p style="margin: 5px 0 0 0; font-size: 12px;">Ngày in: <fmt:formatDate value="<%= new java.util.Date() %>" pattern="dd/MM/yyyy HH:mm"/></p>
                <div style="margin-top: 10px; height: 30px; background: repeating-linear-gradient(90deg, #000 0px, #000 2px, #fff 2px, #fff 4px); width: 100%;"></div>
            </div>
        </div>

        <div class="doc-title">PHIẾU HẸN KHÁM BỆNH</div>

        <div class="content-grid">
            <div class="col-left">
                <h4 style="color: var(--vin-blue); border-left: 4px solid var(--vin-blue); padding-left: 10px; margin: 0 0 20px 0; text-transform: uppercase;">1. Thông tin bệnh nhân</h4>
                
                <div class="info-group">
                    <span class="info-label">Họ và tên</span>
                    <span class="info-value" style="font-size: 20px; font-weight: 700; text-transform: uppercase;">${hoTen}</span>
                </div>

                <div class="row-2-col">
                    <div class="info-group">
                        <span class="info-label">Mã Y Tế (PID)</span>
                        <span class="info-value">BN${maBenhNhan}</span>
                    </div>
                    <div class="info-group">
                        <span class="info-label">Ngày sinh</span>
                        <span class="info-value"><fmt:formatDate value="${ngaySinhDate}" pattern="dd/MM/yyyy"/></span>
                    </div>
                </div>
                
                <div class="row-2-col">
                     <div class="info-group">
                        <span class="info-label">Giới tính</span>
                        <span class="info-value">${gioiTinh}</span>
                    </div>
                    <div class="info-group">
                        <span class="info-label">Số điện thoại</span>
                        <span class="info-value">${sdt}</span>
                    </div>
                </div>
                 <div class="info-group">
                    <span class="info-label">Địa chỉ / CCCD</span>
                    <span class="info-value">${cccd != null ? cccd : '---'}</span>
                </div>

                <h4 style="color: var(--vin-blue); border-left: 4px solid var(--vin-blue); padding-left: 10px; margin: 30px 0 15px 0; text-transform: uppercase;">2. Chi tiết cuộc hẹn</h4>
                
                <div class="appointment-box">
                    <div style="display: flex; align-items: center; justify-content: space-between;">
                        <div>
                            <div class="apt-time-big">${thoiGianHen}</div>
                            <div class="apt-date-big">Ngày <fmt:formatDate value="${ngayHenDate}" pattern="dd/MM/yyyy"/></div>
                        </div>
                        <div style="text-align: right;">
                            <div style="color: var(--vin-gold); font-weight: bold; text-transform: uppercase; font-size: 14px; margin-bottom: 5px;">Chuyên Khoa</div>
                            <div style="font-size: 18px; font-weight: 700; color: var(--vin-blue-dark);">${tenKhoa != null ? tenKhoa : 'Chưa chỉ định'}</div>
                        </div>
                    </div>
                    <hr style="border: 0; border-top: 1px solid #ddd; margin: 15px 0;">
                    <div class="apt-clinic" style="margin-bottom: 8px;">
                        <i class="fas fa-user-md me-2" style="width: 20px; text-align: center;"></i> 
                        Bác sĩ: <strong>${tenBs != null ? tenBs : 'Bác sĩ trực ban'}</strong>
                    </div>
                    <div class="apt-clinic">
                        <i class="fas fa-notes-medical me-2" style="width: 20px; text-align: center;"></i> 
                        Lý do khám: <strong>${mucDichKham}</strong>
                    </div>
                </div>
            </div>

            <div class="col-right">
                <div class="qr-frame">
                    <img src="resources/data/qrcode/QR_BN<fmt:formatNumber value="${maBenhNhan}" pattern="000000"/>.png"
                         class="qr-code" alt="QR Code"
                         onerror="this.onerror=null; this.src='https://api.qrserver.com/v1/create-qr-code/?size=160x160&data=BN${maBenhNhan}';">
                </div>
                <div style="font-size: 11px; text-align: center; color: #999; margin-bottom: 30px;">
                    Quét mã QR tại Kiosk<br>để lấy số thứ tự
                </div>

                <c:choose>
                    <c:when test="${anhBase64 != null}">
                         <img src="${anhBase64}" class="patient-img" alt="Ảnh bệnh nhân">
                    </c:when>
                    <c:otherwise>
                        <div class="patient-img" style="display: flex; align-items: center; justify-content: center; background: #eee;">
                            <i class="fas fa-user" style="font-size: 50px; color: #ccc;"></i>
                        </div>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>

        <div class="instructions">
            <h5><i class="fas fa-info-circle me-1"></i> HƯỚNG DẪN DÀNH CHO NGƯỜI BỆNH</h5>
            <ul>
                <li>Vui lòng có mặt tại quầy tiếp đón trước giờ hẹn <strong>15 phút</strong> để hoàn tất thủ tục đăng ký.</li>
                <li>Mang theo <strong>CMND/CCCD/Hộ chiếu</strong> và <strong>Thẻ BHYT</strong> (nếu có) khi đi khám.</li>
                <li>Nếu có kết quả xét nghiệm/chụp chiếu cũ, vui lòng mang theo để bác sĩ tham khảo.</li>
                <li>Trong trường hợp không thể đến đúng hẹn, vui lòng liên hệ tổng đài <strong>1900 23 23 89</strong> để dời lịch.</li>
            </ul>
        </div>

        <div class="footer">
            <p>Bệnh viện Đa khoa Quốc tế Vinmec - Chất lượng - An toàn - Hiệu quả</p>
            <p>Trân trọng cảm ơn Quý khách đã tin tưởng sử dụng dịch vụ!</p>
        </div>
    </div>

    <div class="action-bar">
        <a href="BenhNhanServlet" class="btn btn-back"><i class="fas fa-arrow-left"></i> Quay lại</a>
        <button onclick="window.print()" class="btn btn-print"><i class="fas fa-print"></i> In Phiếu (A4)</button>
    </div>

    <script>
        window.onload = function() {
            // Tự động in sau 1 giây
            setTimeout(function() { window.print(); }, 800);
        }
    </script>
</body>
</html>