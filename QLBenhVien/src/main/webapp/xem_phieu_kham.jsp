<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>

<jsp:include page="header.jsp">
    <jsp:param name="pageTitle" value="Xem Phiếu Khám" />
</jsp:include>

<style>
    @media print {
        .no-print { display: none !important; }
        body { background: white; }
        .card-modern { box-shadow: none; border: 1px solid #ddd; }
    }

    .print-btn {
        background: linear-gradient(135deg, #28a745, #218838);
        color: white;
        border: none;
        padding: 12px 30px;
        border-radius: 8px;
        font-weight: bold;
        box-shadow: 0 4px 10px rgba(40,167,69,0.3);
    }

    .print-btn:hover { background: linear-gradient(135deg, #218838, #1e7e34); }
</style>

<div class="container py-5">
    <div class="card-modern shadow-lg mx-auto" style="max-width: 900px;">
        <div class="card-header-vin text-white py-4">
            <h3 class="mb-0 fw-bold text-center"><i class="fas fa-file-medical me-3"></i>PHIẾU KHÁM BỆNH</h3>
        </div>

        <div class="card-body p-5">
            <c:if test="${not empty error}">
                <div class="alert alert-danger text-center">${error}</div>
            </c:if>

            <c:if test="${phieuKham != null}">
                <!-- Header phiếu -->
                <div class="text-center mb-5">
                    <h4 class="fw-bold text-primary">VINMEC HEALTHCARE SYSTEM</h4>
                    <p class="text-muted">Phiếu khám bệnh - Mã: PK<fmt:formatNumber value="${phieuKham.maPhieuKham}" pattern="000000"/></p>
                </div>

                <!-- Thông tin bệnh nhân -->
                <div class="row mb-4">
                    <div class="col-md-6">
                        <strong>Họ tên:</strong> ${phieuKham.hoTenBN}<br>
                        <strong>Ngày sinh:</strong> ${phieuKham.ngaySinh}<br>
                        <strong>Giới tính:</strong> ${phieuKham.gioiTinh}
                    </div>
                    <div class="col-md-6 text-end">
                        <strong>Ngày khám:</strong> ${phieuKham.ngayKham}<br>
                        <strong>Bác sĩ:</strong> ${phieuKham.bacSi}
                    </div>
                </div>

                <!-- Chẩn đoán -->
                <div class="mb-4">
                    <h5 class="fw-bold text-primary"><i class="fas fa-diagnoses me-2"></i>Chẩn đoán</h5>
                    <p><strong>Sơ bộ:</strong> ${phieuKham.chanDoanSoBo}</p>
                    <p><strong>ICD-10:</strong> ${phieuKham.chanDoanICD10}</p>
                    <p><strong>Kết luận:</strong> ${phieuKham.ketLuan}</p>
                </div>

<!-- Chỉ định CLS -->
<div class="mb-4">
    <h5 class="fw-bold text-primary"><i class="fas fa-flask me-2"></i>Chỉ định cận lâm sàng</h5>
    <c:choose>
        <c:when test="${not empty phieuKham.chiTietCLS}">
            <ul class="list-group list-group-flush">
                <c:forEach var="cls" items="${phieuKham.chiTietCLS}">
                    <li class="list-group-item">${cls.tenDichVu}</li>
                </c:forEach>
            </ul>
        </c:when>
        <c:otherwise>
            <p class="text-muted">Không có chỉ định CLS.</p>
        </c:otherwise>
    </c:choose>
</div>

<!-- Đơn thuốc -->
<div class="mb-5">
    <h5 class="fw-bold text-primary"><i class="fas fa-prescription-bottle-alt me-2"></i>Đơn thuốc</h5>
    <c:choose>
        <c:when test="${not empty phieuKham.chiTietThuoc}">
            <table class="table table-bordered">
                <thead class="table-light">
                    <tr>
                        <th>Thuốc</th>
                        <th>Số lượng</th>
                        <th>Liều dùng</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="thuoc" items="${phieuKham.chiTietThuoc}">
                        <tr>
                            <td>${thuoc.tenThuoc}</td>
                            <td>${thuoc.soLuong}</td>
                            <td>${thuoc.lieuDung}</td>
                        </tr>
                    </c:forEach>
                </tbody>
            </table>
        </c:when>
        <c:otherwise>
            <p class="text-muted">Không kê đơn thuốc.</p>
        </c:otherwise>
    </c:choose>
</div>

                <!-- Chữ ký -->
                <div class="row mt-5">
                    <div class="col-6 text-center">
                        <p>Người bệnh</p>
                        <br><br><br>
                        <p>.........................</p>
                    </div>
                    <div class="col-6 text-center">
                        <p>Bác sĩ khám</p>
                        <br><br><br>
                        <p>${phieuKham.bacSi}</p>
                    </div>
                </div>

                <!-- Nút in & quay lại -->
                <div class="text-center mt-5 no-print">
                    <button class="btn print-btn btn-lg me-3" onclick="window.print()">
                        <i class="fas fa-print me-2"></i>In phiếu khám
                    </button>
                    <a href="ChoKhamServlet" class="btn btn-secondary btn-lg">
                        <i class="fas fa-arrow-left me-2"></i>Quay lại danh sách
                    </a>
                </div>
            </c:if>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp" />