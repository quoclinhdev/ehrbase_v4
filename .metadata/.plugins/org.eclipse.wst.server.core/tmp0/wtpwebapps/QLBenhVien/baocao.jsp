<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%
    // Kiểm tra session
    if (session.getAttribute("userId") == null) {
        response.sendRedirect(request.getContextPath() + "/LoginServlet");
        return;
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Báo Cáo Thống Kê</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.10.5/font/bootstrap-icons.css">
    <style>
        body { background: #f4f6f9; }
        .card { border-radius: 12px; box-shadow: 0 2px 8px rgba(0,0,0,0.08); }
        .stat-card { border-left: 4px solid; }
        .stat-card.blue  { border-color: #0d6efd; }
        .stat-card.green { border-color: #198754; }
        .stat-card.orange{ border-color: #fd7e14; }
        .stat-card.red   { border-color: #dc3545; }
        .stat-number { font-size: 1.8rem; font-weight: 700; }
        .nav-tabs .nav-link.active { background: #0d6efd; color: #fff; border-radius: 8px 8px 0 0; }
        .table th { background: #e9f0fb; }
        .section-title { font-size: 1.1rem; font-weight: 600; color: #0d6efd; border-bottom: 2px solid #0d6efd; padding-bottom: 6px; margin-bottom: 16px; }
    </style>
</head>
<body>
<div class="container-fluid py-4">

    <h4 class="mb-4"><i class="bi bi-bar-chart-fill text-primary"></i> Báo Cáo Thống Kê</h4>

    <%-- Thông báo lỗi --%>
    <c:if test="${not empty error}">
        <div class="alert alert-danger"><i class="bi bi-exclamation-triangle"></i> ${error}</div>
    </c:if>

    <%-- ══ FORM LỌC ══════════════════════════════════════════════════════ --%>
    <div class="card mb-4">
        <div class="card-body">
            <form method="get" action="${pageContext.request.contextPath}/BaoCaoServlet" class="row g-3 align-items-end">
                <input type="hidden" name="page" value="baocao">

                <div class="col-md-2">
                    <label class="form-label fw-semibold">Từ ngày</label>
                    <input type="date" name="tuNgay" class="form-control" value="${tuNgay}">
                </div>
                <div class="col-md-2">
                    <label class="form-label fw-semibold">Đến ngày</label>
                    <input type="date" name="denNgay" class="form-control" value="${denNgay}">
                </div>
                <div class="col-md-3">
                    <label class="form-label fw-semibold">Khoa / Phòng</label>
                    <select name="maKhoa" class="form-select">
                        <option value="">-- Tất cả khoa --</option>
                        <c:forEach var="k" items="${dsKhoa}">
                            <option value="${k.maKhoa}" ${maKhoa == k.maKhoa ? 'selected' : ''}>${k.tenKhoa}</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="col-md-3">
                    <label class="form-label fw-semibold">Bác sĩ</label>
                    <select name="maBacSi" class="form-select">
                        <option value="">-- Tất cả bác sĩ --</option>
                        <c:forEach var="bs" items="${dsBacSi}">
                            <option value="${bs.maBacSi}" ${maBacSi == bs.maBacSi ? 'selected' : ''}>${bs.hoTen}</option>
                        </c:forEach>
                    </select>
                </div>
                <div class="col-md-2 d-flex gap-2">
                    <button type="submit" class="btn btn-primary w-100">
                        <i class="bi bi-search"></i> Lọc
                    </button>
                    <a href="${pageContext.request.contextPath}/BaoCaoServlet?page=baocao" class="btn btn-secondary w-100">
                        <i class="bi bi-arrow-counterclockwise"></i>
                    </a>
                </div>
            </form>
        </div>
    </div>

    <%-- ══ TỔNG QUAN ════════════════════════════════════════════════════ --%>
    <div class="row g-3 mb-4">
        <div class="col-md-3">
            <div class="card stat-card blue p-3">
                <div class="text-muted small"><i class="bi bi-people"></i> Tổng bệnh nhân</div>
                <div class="stat-number text-primary">${tongBenhNhan}</div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card stat-card green p-3">
                <div class="text-muted small"><i class="bi bi-clipboard2-pulse"></i> Tổng lượt khám</div>
                <div class="stat-number text-success">${tongLuotKham}</div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card stat-card orange p-3">
                <div class="text-muted small"><i class="bi bi-cash-stack"></i> Tổng doanh thu</div>
                <div class="stat-number text-warning">
                    <fmt:formatNumber value="${tongDoanhThu}" type="number"/> đ
                </div>
            </div>
        </div>
        <div class="col-md-3">
            <div class="card stat-card red p-3">
                <div class="text-muted small"><i class="bi bi-prescription2"></i> Tổng toa thuốc</div>
                <div class="stat-number text-danger">${tongToaThuoc}</div>
            </div>
        </div>
    </div>

    <%-- ══ TABS NỘI DUNG ════════════════════════════════════════════════ --%>
    <ul class="nav nav-tabs mb-3" id="baocaoTab">
        <li class="nav-item">
            <a class="nav-link active" data-bs-toggle="tab" href="#tabBenhNhan">
                <i class="bi bi-people"></i> Bệnh nhân
            </a>
        </li>
        <li class="nav-item">
            <a class="nav-link" data-bs-toggle="tab" href="#tabDoanhThu">
                <i class="bi bi-cash-stack"></i> Doanh thu
            </a>
        </li>
        <li class="nav-item">
            <a class="nav-link" data-bs-toggle="tab" href="#tabThuoc">
                <i class="bi bi-capsule"></i> Thuốc / Vật tư
            </a>
        </li>
        <li class="nav-item">
            <a class="nav-link" data-bs-toggle="tab" href="#tabKhoa">
                <i class="bi bi-building"></i> Theo Khoa
            </a>
        </li>
    </ul>

    <div class="tab-content">

        <%-- ── Tab 1: Bệnh nhân ─────────────────────────────────────── --%>
        <div class="tab-pane fade show active" id="tabBenhNhan">
            <div class="card">
                <div class="card-body">
                    <div class="section-title">Danh sách bệnh nhân tiếp nhận</div>
                    <div class="table-responsive">
                        <table class="table table-bordered table-hover table-sm align-middle">
                            <thead>
                                <tr>
                                    <th>#</th>
                                    <th>Mã BN</th>
                                    <th>Họ tên</th>
                                    <th>Ngày sinh</th>
                                    <th>Giới tính</th>
                                    <th>SĐT</th>
                                    <th>Ngày tiếp nhận</th>
                                    <th>Lý do khám</th>
                                    <th>Đối tượng</th>
                                    <th>Khoa</th>
                                    <th>Chẩn đoán</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${empty dsBenhNhan}">
                                        <tr><td colspan="11" class="text-center text-muted">Không có dữ liệu</td></tr>
                                    </c:when>
                                    <c:otherwise>
                                        <c:forEach var="bn" items="${dsBenhNhan}" varStatus="st">
                                            <tr>
                                                <td>${st.index + 1}</td>
                                                <td>${bn.maBenhNhan}</td>
                                                <td>${bn.hoTen}</td>
                                                <td>${bn.ngaySinh}</td>
                                                <td>${bn.gioiTinh}</td>
                                                <td>${bn.sdt}</td>
                                                <td>${bn.ngayTiepNhan}</td>
                                                <td>${bn.lyDoKham}</td>
                                                <td>${bn.doiTuong}</td>
                                                <td>${bn.tenKhoa}</td>
                                                <td>${bn.chanDoan}</td>
                                            </tr>
                                        </c:forEach>
                                    </c:otherwise>
                                </c:choose>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>

        <%-- ── Tab 2: Doanh thu ──────────────────────────────────────── --%>
        <div class="tab-pane fade" id="tabDoanhThu">
            <div class="card">
                <div class="card-body">
                    <div class="section-title">Doanh thu theo ngày</div>
                    <div class="table-responsive">
                        <table class="table table-bordered table-hover table-sm align-middle">
                            <thead>
                                <tr>
                                    <th>#</th>
                                    <th>Ngày</th>
                                    <th class="text-end">Doanh thu (đ)</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${empty doanhThuNgay}">
                                        <tr><td colspan="3" class="text-center text-muted">Không có dữ liệu</td></tr>
                                    </c:when>
                                    <c:otherwise>
                                        <c:forEach var="dt" items="${doanhThuNgay}" varStatus="st">
                                            <tr>
                                                <td>${st.index + 1}</td>
                                                <td>${dt.ngay}</td>
                                                <td class="text-end">
                                                    <fmt:formatNumber value="${dt.doanhThu}" type="number"/>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </c:otherwise>
                                </c:choose>
                            </tbody>
                            <tfoot>
                                <tr class="table-primary fw-bold">
                                    <td colspan="2" class="text-end">Tổng cộng:</td>
                                    <td class="text-end">
                                        <fmt:formatNumber value="${tongDoanhThu}" type="number"/> đ
                                    </td>
                                </tr>
                            </tfoot>
                        </table>
                    </div>
                </div>
            </div>
        </div>

        <%-- ── Tab 3: Thuốc / Vật tư ─────────────────────────────────── --%>
        <div class="tab-pane fade" id="tabThuoc">
            <div class="card">
                <div class="card-body">
                    <div class="section-title">Thống kê sử dụng thuốc / vật tư</div>
                    <div class="table-responsive">
                        <table class="table table-bordered table-hover table-sm align-middle">
                            <thead>
                                <tr>
                                    <th>#</th>
                                    <th>Mã thuốc</th>
                                    <th>Tên thuốc</th>
                                    <th>Hoạt chất</th>
                                    <th>ĐVT</th>
                                    <th class="text-end">Đơn giá</th>
                                    <th class="text-end">Tồn kho</th>
                                    <th class="text-end">Đã dùng</th>
                                    <th class="text-end">Thành tiền</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${empty dsThuoc}">
                                        <tr><td colspan="9" class="text-center text-muted">Không có dữ liệu</td></tr>
                                    </c:when>
                                    <c:otherwise>
                                        <c:forEach var="t" items="${dsThuoc}" varStatus="st">
                                            <tr>
                                                <td>${st.index + 1}</td>
                                                <td>${t.maThuoc}</td>
                                                <td>${t.tenThuoc}</td>
                                                <td>${t.hoatChat}</td>
                                                <td>${t.donViTinh}</td>
                                                <td class="text-end"><fmt:formatNumber value="${t.donGia}" type="number"/></td>
                                                <td class="text-end ${t.soLuongTon < 10 ? 'text-danger fw-bold' : ''}">${t.soLuongTon}</td>
                                                <td class="text-end">${t.tongSuDung}</td>
                                                <td class="text-end"><fmt:formatNumber value="${t.tongTien}" type="number"/></td>
                                            </tr>
                                        </c:forEach>
                                    </c:otherwise>
                                </c:choose>
                            </tbody>
                        </table>
                    </div>
                    <small class="text-danger"><i class="bi bi-exclamation-circle"></i> Số lượng tồn kho màu đỏ = dưới 10 đơn vị, cần nhập thêm.</small>
                </div>
            </div>
        </div>

        <%-- ── Tab 4: Theo Khoa ──────────────────────────────────────── --%>
        <div class="tab-pane fade" id="tabKhoa">
            <div class="card">
                <div class="card-body">
                    <div class="section-title">Thống kê theo khoa / phòng</div>
                    <div class="table-responsive">
                        <table class="table table-bordered table-hover table-sm align-middle">
                            <thead>
                                <tr>
                                    <th>#</th>
                                    <th>Mã khoa</th>
                                    <th>Tên khoa</th>
                                    <th>Loại khoa</th>
                                    <th class="text-end">Bệnh nhân</th>
                                    <th class="text-end">Lượt khám</th>
                                    <th class="text-end">Doanh thu (đ)</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:choose>
                                    <c:when test="${empty dsTheoKhoa}">
                                        <tr><td colspan="7" class="text-center text-muted">Không có dữ liệu</td></tr>
                                    </c:when>
                                    <c:otherwise>
                                        <c:forEach var="k" items="${dsTheoKhoa}" varStatus="st">
                                            <tr>
                                                <td>${st.index + 1}</td>
                                                <td>${k.maKhoa}</td>
                                                <td>${k.tenKhoa}</td>
                                                <td>${k.loaiKhoa}</td>
                                                <td class="text-end">${k.tongBN}</td>
                                                <td class="text-end">${k.tongLuot}</td>
                                                <td class="text-end"><fmt:formatNumber value="${k.tongDoanhThu}" type="number"/></td>
                                            </tr>
                                        </c:forEach>
                                    </c:otherwise>
                                </c:choose>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>

    </div><%-- end tab-content --%>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
