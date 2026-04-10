<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

<jsp:include page="header.jsp">
    <jsp:param name="pageTitle" value="Danh Sách Bệnh Nhân Chờ Khám"/>
</jsp:include>

<style>
    :root {
        --vin-primary: #1a3c6e;
        --vin-secondary: #e8a035;
        --vin-bg-light: #f3f6f9;
        --vin-text-gray: #6c757d;
    }

    body {
        background-color: var(--vin-bg-light);
        font-family: 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
    }

    .card-modern {
        border: none;
        border-radius: 12px;
        box-shadow: 0 4px 20px rgba(0, 0, 0, 0.05);
        background: #fff;
    }

    .card-header-clean {
        background-color: transparent;
        border-bottom: 1px solid rgba(0,0,0,0.05);
        padding: 1.5rem;
        display: flex;
        justify-content: space-between;
        align-items: center;
    }

    .card-header-clean h5 {
        color: var(--vin-primary);
        font-weight: 700;
        margin: 0;
        text-transform: uppercase;
        letter-spacing: 0.5px;
        font-size: 1.1rem;
    }

    .btn-vin-primary {
        background-color: var(--vin-primary);
        color: white;
        border: none;
        padding: 10px 20px;
        border-radius: 6px;
        font-weight: 600;
        box-shadow: 0 4px 6px rgba(26, 60, 110, 0.2);
    }
    .btn-vin-primary:hover {
        background-color: #132f58;
    }

    .table-modern thead th {
        background-color: #f8f9fa;
        color: var(--vin-primary);
        font-weight: 600;
        border-bottom: 2px solid #e9ecef;
        text-transform: uppercase;
        font-size: 0.85rem;
        padding: 1rem;
    }
    .table-modern tbody td {
        padding: 1rem;
        vertical-align: middle;
        border-bottom: 1px solid #f1f1f1;
        color: #495057;
    }
    .table-modern tbody tr:hover {
        background-color: #fcfcfc;
    }

    .avatar-circle {
        width: 45px;
        height: 45px;
        background-color: #e2ecf9;
        color: var(--vin-primary);
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        font-weight: bold;
        font-size: 1.2rem;
    }
</style>

<div class="container-fluid py-4">
    <div class="row g-4 mb-4">
        <div class="col-md-4">
            <div class="card-modern p-3 d-flex align-items-center flex-row">
                <div class="bg-primary bg-opacity-10 p-3 rounded-circle me-3">
                    <i class="fas fa-users text-primary fa-2x"></i>
                </div>
                <div>
                    <h3 class="mb-0 fw-bold text-dark">${danhSachChoKham.size()}</h3>
                    <small class="text-muted text-uppercase fw-bold" style="font-size: 0.75rem;">Bệnh nhân đang chờ</small>
                </div>
            </div>
        </div>
        <div class="col-md-8 text-end d-flex align-items-center justify-content-end">
            <div>
                <p class="mb-0 text-muted">Khoa Khám Bệnh - Hệ thống HIS</p>
                <strong style="color: var(--vin-primary); font-size: 1.2rem;">VINMEC INSPIRED HOSPITAL INFORMATION SYSTEM</strong>
            </div>
        </div>
    </div>

    <div class="row g-4">
        <div class="col-12">
            <div class="card-modern">
                <div class="card-header-clean">
                    <h5><i class="fas fa-clock me-2 text-primary"></i>DANH SÁCH BỆNH NHÂN ĐANG CHỜ KHÁM - ${tenKhoa}</h5>
                    <span class="badge bg-primary rounded-pill">${danhSachChoKham.size()} bệnh nhân</span>
                </div>

                <div class="card-body p-4">
                    <c:if test="${empty danhSachChoKham}">
                        <div class="text-center py-5">
                            <i class="fas fa-clipboard-check fa-5x text-success opacity-50 mb-4"></i>
                            <h4 class="text-success fw-bold">Tuyệt vời!</h4>
                            <p class="text-muted">Hiện tại không có bệnh nhân nào đang chờ khám tại khoa.</p>
                        </div>
                    </c:if>

                    <c:if test="${not empty danhSachChoKham}">
                        <div class="table-responsive">
                            <table id="tableChoKham" class="table table-modern table-hover">
                                <thead>
                                    <tr>
                                        <th class="text-center">STT</th>
                                        <th>MÃ HỒ SƠ</th>
                                        <th>HỌ & TÊN</th>
                                        <th>THÔNG TIN CƠ BẢN</th>
                                        <th>LÝ DO KHÁM</th>
                                        <th class="text-center">THỜI GIAN CHỜ</th>
                                        <th class="text-center">QR CODE</th>
                                        <th class="text-center">THAO TÁC</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach items="${danhSachChoKham}" var="bn" varStatus="stt">
                                        <tr>
                                            <td class="text-center fw-bold text-primary">${stt.index + 1}</td>
                                            <td>
                                                <span class="badge bg-primary text-white">
                                                    BN<fmt:formatNumber value="${bn.maBenhNhan}" pattern="000000"/>
                                                </span>
                                            </td>
                                            <td>
                                                <div class="d-flex align-items-center">
                                                    <div class="avatar-circle me-3">
                                                        ${fn:toUpperCase(fn:substring(bn.hoTen, 0, 1))}
                                                    </div>
                                                    <div class="fw-bold">${bn.hoTen}</div>
                                                </div>
                                            </td>
                                            <td>
                                                <small class="d-block"><i class="fas fa-calendar-alt text-muted me-2"></i>${bn.ngaySinh}</small>
                                                <small class="d-block"><i class="fas fa-venus-mars text-muted me-2"></i>${bn.gioiTinh}</small>
                                            </td>
                                            <td class="text-muted fst-italic">${bn.lyDoKham}</td>
                                            <td class="text-center">
                                                <span class="badge bg-warning text-dark">
                                                    <i class="fas fa-hourglass-half me-1"></i> ${bn.thoiGianCho}
                                                </span>
                                            </td>
                                            <td class="text-center">
                                                <img src="resources/data/qrcode/QR_BN<fmt:formatNumber value="${bn.maBenhNhan}" pattern="000000"/>.png"
                                                     alt="QR" width="60" height="60" class="border rounded shadow-sm">
                                            </td>
                                            <td class="text-center">
                                                <a href="KhamBenhServlet?action=goi&maTiepNhan=${bn.maTiepNhan}&maBN=${bn.maBenhNhan}"
                                                   class="btn btn-success px-4 shadow-sm">
                                                    <i class="fas fa-user-md me-2"></i>GỌI KHÁM
                                                </a>
                                            </td>
                                        </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </div>
                    </c:if>
                </div>
            </div>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp" />

<!-- DataTables Scripts – LOAD ĐÚNG THỨ TỰ -->
<script src="https://code.jquery.com/jquery-3.7.0.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://cdn.datatables.net/1.13.7/js/jquery.dataTables.min.js"></script>
<script src="https://cdn.datatables.net/1.13.7/js/dataTables.bootstrap5.min.js"></script>
<script src="https://cdn.datatables.net/responsive/2.5.0/js/dataTables.responsive.min.js"></script>
<script src="https://cdn.datatables.net/responsive/2.5.0/js/responsive.bootstrap5.min.js"></script>

<script>
    $(document).ready(function() {
        $('#tableChoKham').DataTable({
            language: {
                url: 'https://cdn.datatables.net/plug-ins/1.13.7/i18n/vi.json'
            },
            responsive: true,
            pageLength: 10,
            lengthMenu: [10, 25, 50],
            order: [[5, 'asc']], // Sắp xếp theo thời gian chờ tăng dần
            columnDefs: [
                { orderable: false, targets: [0, 6, 7] } // Không sắp xếp STT, QR, Thao tác
            ]
        });
    });
</script>