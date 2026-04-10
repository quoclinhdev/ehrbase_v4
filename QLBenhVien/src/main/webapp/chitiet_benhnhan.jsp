<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

<%-- 1. Nhúng Header (Đã bao gồm Sidebar, Kiểm tra Login, CSS chung) --%>
<jsp:include page="header.jsp">
    <jsp:param name="page" value="benhnhan" />
</jsp:include>

<style>
    /* CSS dành riêng cho trang Chi tiết hồ sơ */
    .card-vin {
        border: none;
        box-shadow: 0 4px 20px rgba(0,0,0,0.08);
        border-radius: 12px;
        overflow: hidden;
        background: white;
    }

    .card-header-vin {
        background: linear-gradient(135deg, var(--vinmec-navy), #0d2b52);
        color: white;
        padding: 24px;
        text-align: center;
        border-bottom: 5px solid #cfa05a; /* Vin Gold */
    }

    .left-panel {
        background: white;
        border-right: 1px dashed #e0e7ff;
        padding: 50px 30px;
        text-align: center;
    }

    .patient-avatar {
        width: 180px; height: 180px;
        object-fit: cover; border-radius: 50%;
        border: 6px solid white;
        box-shadow: 0 8px 25px rgba(15,76,129,0.2);
        margin-bottom: 25px;
    }

    .avatar-placeholder {
        width: 180px; height: 180px;
        background: linear-gradient(135deg, #f1f5f9, #e2e8f0);
        border-radius: 50%; display: flex; align-items: center; justify-content: center;
        margin: 0 auto 25px; color: #94a3b8;
    }

    .bn-code-box {
        background: #e6f0ff; color: var(--vinmec-navy);
        padding: 10px 25px; border-radius: 30px;
        font-weight: 700; font-size: 1.25rem;
        margin-bottom: 30px; display: inline-block;
        box-shadow: 0 2px 10px rgba(15,76,129,0.1);
    }

    .qr-img {
        width: 180px; height: 180px;
        border: 2px solid #e0e7ff; padding: 8px; background: white;
        border-radius: 12px; margin-bottom: 15px;
        box-shadow: 0 4px 15px rgba(0,0,0,0.08);
    }

    .right-panel { padding: 40px 50px; }

    .section-title {
        color: var(--vinmec-navy);
        font-weight: 700; text-transform: uppercase; font-size: 1.1rem;
        border-bottom: 2px solid #cfa05a;
        padding-bottom: 10px; margin: 30px 0 20px;
    }

    .info-row { margin-bottom: 16px; display: flex; align-items: baseline; }
    .info-label { color: #64748b; font-weight: 600; width: 160px; flex-shrink: 0; }
    .info-value { color: #1e293b; font-weight: 500; flex-grow: 1; }

    .address-box, .contact-box {
        background: #f8fbff; border-left: 5px solid #cfa05a;
        padding: 15px 20px; border-radius: 8px; margin-bottom: 15px;
    }

    @media print {
        .no-print { display: none !important; }
        .main-wrapper { margin-left: 0 !important; padding: 0 !important; }
        .sidebar, .top-header, .toggle-btn-circle { display: none !important; }
        .card-vin { box-shadow: none; border: 1px solid #eee; }
    }
</style>

<div class="container-fluid no-print mb-3">
    <div class="d-flex align-items-center justify-content-between">
        <nav aria-label="breadcrumb">
            <ol class="breadcrumb mb-0">
                <li class="breadcrumb-item"><a href="dashboard.jsp">Trang chủ</a></li>
                <li class="breadcrumb-item"><a href="BenhNhanServlet">Hồ sơ bệnh nhân</a></li>
                <li class="breadcrumb-item active">Chi tiết BN<fmt:formatNumber value="${maBenhNhan}" pattern="000000"/></li>
            </ol>
        </nav>
        <button onclick="window.print()" class="btn btn-primary">
            <i class="fas fa-print me-2"></i>In hồ sơ
        </button>
    </div>
</div>

<div class="card-vin shadow">
    <div class="card-header-vin">
        <h3 class="mb-0 fw-bold">HỒ SƠ THÔNG TIN BỆNH NHÂN</h3>
    </div>

    <div class="row g-0">
        <div class="col-lg-4 left-panel">
            <c:choose>
                <c:when test="${not empty anhBase64}">
                    <img src="${anhBase64}" alt="Ảnh bệnh nhân" class="patient-avatar">
                </c:when>
                <c:otherwise>
                    <div class="avatar-placeholder">
                        <i class="fas fa-user fa-5x"></i>
                    </div>
                </c:otherwise>
            </c:choose>

            <div class="bn-code-box">
                BN<fmt:formatNumber value="${maBenhNhan}" pattern="000000"/>
            </div>

            <h6 class="text-primary fw-bold mt-3">MÃ QR TRA CỨU</h6>
            <img src="resources/data/qrcode/QR_BN<fmt:formatNumber value="${maBenhNhan}" pattern="000000"/>.png"
                 class="qr-img"
                 alt="QR Code"
                 onerror="this.src='https://api.qrserver.com/v1/create-qr-code/?size=150x150&data=BN${maBenhNhan}'">
            
            <p class="small text-muted mt-3 px-3">Quét mã QR để tra cứu nhanh bệnh án trên hệ thống nội bộ.</p>
        </div>

        <div class="col-lg-8 right-panel">
            <div class="section-title">Thông tin cơ bản</div>
            <div class="row">
                <div class="col-md-6 info-row">
                    <span class="info-label">Họ và tên:</span>
                    <span class="info-value text-uppercase fw-bold text-primary">${hoTen}</span>
                </div>
                <div class="col-md-6 info-row">
                    <span class="info-label">Giới tính:</span>
                    <span class="info-value">${gioiTinh}</span>
                </div>
                <div class="col-md-6 info-row">
                    <span class="info-label">Ngày sinh:</span>
                    <span class="info-value">${ngaySinh}</span>
                </div>
                <div class="col-md-6 info-row">
                    <span class="info-label">CCCD/CMND:</span>
                    <span class="info-value">${cccd != null ? cccd : '-'}</span>
                </div>
                <div class="col-md-6 info-row">
                    <span class="info-label">Số điện thoại:</span>
                    <span class="info-value fw-bold">${sdt}</span>
                </div>
                <div class="col-md-6 info-row">
                    <span class="info-label">Mã hồ sơ cũ:</span>
                    <span class="info-value">${maHoSoCu != null ? maHoSoCu : '-'}</span>
                </div>
            </div>

            <div class="section-title">Địa chỉ & Liên lạc</div>
            <div class="address-box">
                <div class="fw-bold">${diaChiChiTiet}</div>
                <div class="text-secondary">
                    ${diaChiXa}, ${diaChiTinh}
                </div>
            </div>

            <div class="contact-box mt-3">
                <div class="info-label mb-1">Người thân khẩn cấp:</div>
                <span class="fw-bold text-danger">${hoTenNguoiThan}</span>
                <span class="mx-2">|</span>
                <span class="fw-bold text-dark">${sdtNguoiThan}</span>
            </div>

            <div class="section-title">Tiền sử bệnh lý</div>
            <div class="row">
                <div class="col-12 mb-3">
                    <div class="info-label">Cá nhân:</div>
                    <div class="info-value mt-1 border p-2 rounded bg-light">
                        ${not empty tienSuCaNhan ? tienSuCaNhan : 'Không có ghi nhận đặc biệt.'}
                    </div>
                </div>
                <div class="col-12">
                    <div class="info-label">Gia đình:</div>
                    <div class="info-value mt-1 border p-2 rounded bg-light">
                        ${not empty tienSuGiaDinh ? tienSuGiaDinh : 'Không có ghi nhận đặc biệt.'}
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<div class="text-center mt-5 no-print mb-5">
    <a href="BenhNhanServlet" class="btn btn-outline-secondary btn-lg px-5 me-3">
        <i class="fas fa-arrow-left me-2"></i>Quay lại
    </a>
    <button onclick="window.print()" class="btn btn-primary btn-lg px-5">
        <i class="fas fa-print me-2"></i>In hồ sơ
    </button>
</div>

<%-- 2. Nhúng Footer (Đóng các thẻ wrapper, body, html và nạp JS) --%>
<%@ include file="footer.jsp" %>