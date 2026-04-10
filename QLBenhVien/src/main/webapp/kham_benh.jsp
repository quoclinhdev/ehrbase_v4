<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>

<jsp:include page="header.jsp">
    <jsp:param name="pageTitle" value="Phiếu Khám Bệnh"/>
</jsp:include>

<style>
    :root {
        --vin-primary: #1a3c6e;
        --vin-secondary: #e8a035;
        --vin-bg-light: #f3f6f9;
        --shadow-card: 0 4px 20px rgba(0,0,0,0.06);
        --border-radius: 8px;
    }

    body {
        background-color: var(--vin-bg-light);
        font-family: 'Segoe UI', Roboto, Arial, sans-serif;
    }

    .card-modern {
        border: none;
        border-radius: var(--border-radius);
        box-shadow: var(--shadow-card);
        background: #fff;
    }

    .card-header-vin {
        background: var(--vin-primary);
        color: white;
        border-bottom: 4px solid var(--vin-secondary);
    }

    .form-section {
        background: #f8f9fa;
        border-radius: var(--border-radius);
        padding: 1.5rem;
        margin-bottom: 1.5rem;
        border: 1px solid #e9ecef;
    }

    .form-label {
        font-weight: 600;
        color: var(--vin-primary);
        margin-bottom: 0.5rem;
    }

    .btn-vin-save {
        background: linear-gradient(135deg, var(--vin-secondary), #d48c2c);
        border: none;
        color: white;
        font-weight: 600;
        padding: 12px 30px;
        border-radius: var(--border-radius);
        box-shadow: 0 4px 10px rgba(232,160,53,0.3);
    }

    .btn-vin-save:hover {
        transform: translateY(-2px);
        box-shadow: 0 8px 20px rgba(232,160,53,0.4);
    }

    .btn-add-row {
        background-color: #28a745;
        color: white;
    }

    .btn-remove-row {
        background-color: #dc3545;
        color: white;
    }

    .avatar-circle {
        width: 70px;
        height: 70px;
        background: #e2ecf9;
        color: var(--vin-primary);
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        font-weight: bold;
        font-size: 1.8rem;
    }
</style>

<div class="container py-5">
    <div class="card-modern shadow-lg">
        <div class="card-header-vin text-white py-4">
            <h3 class="mb-0 fw-bold text-center"><i class="fas fa-stethoscope me-3"></i>PHIẾU KHÁM BỆNH</h3>
        </div>

        <div class="card-body p-5">
            <c:if test="${not empty error}">
                <div class="alert alert-danger mb-4">${error}</div>
            </c:if>

            <c:if test="${benhNhan != null}">
                <!-- Thông tin bệnh nhân -->
                <div class="row mb-5 align-items-center">
                    <div class="col-md-8">
                        <div class="d-flex align-items-center">
                            <div class="avatar-circle me-4">
                                ${fn:toUpperCase(fn:substring(benhNhan.hoTen, 0, 1))}
                            </div>
                            <div>
                                <h4 class="mb-1 fw-bold text-dark">${benhNhan.hoTen}</h4>
                                <p class="mb-0">
                                    <strong>Mã BN:</strong> BN<fmt:formatNumber value="${benhNhan.maBenhNhan}" pattern="000000"/> 
                                    • <strong>Ngày sinh:</strong> ${benhNhan.ngaySinh} 
                                    • <strong>Giới tính:</strong> ${benhNhan.gioiTinh}
                                </p>
                                <p class="mb-0 mt-1">
                                    <strong>Lý do khám:</strong> ${benhNhan.lyDoKham}
                                </p>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4 text-end">
                        <small class="text-muted">Ngày khám: <fmt:formatDate value="<%= new java.util.Date() %>" pattern="dd/MM/yyyy HH:mm"/></small>
                    </div>
                </div>

                <!-- Form khám bệnh -->
                <form action="KhamBenhServlet" method="post">
                    <input type="hidden" name="action" value="luu">
                    <input type="hidden" name="maTiepNhan" value="${maTiepNhan}">
                    <input type="hidden" name="maBenhNhan" value="${benhNhan.maBenhNhan}">

                    <!-- Dấu hiệu sinh tồn -->
                    <div class="form-section">
                        <h5 class="mb-4 fw-bold text-primary"><i class="fas fa-heartbeat me-2"></i>Dấu hiệu sinh tồn</h5>
                        <div class="row g-3">
                            <div class="col-md-4">
                                <label class="form-label">Mạch (lần/phút)</label>
                                <input type="text" name="mach" class="form-control" placeholder="80">
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Huyết áp (mmHg)</label>
                                <input type="text" name="huyetAp" class="form-control" placeholder="120/80">
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Nhiệt độ (°C)</label>
                                <input type="text" name="nhietDo" class="form-control" placeholder="36.5">
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Nhịp thở (lần/phút)</label>
                                <input type="text" name="nhipTho" class="form-control" placeholder="18">
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Cân nặng (kg)</label>
                                <input type="text" name="canNang" class="form-control" placeholder="65">
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Chiều cao (cm)</label>
                                <input type="text" name="chieuCao" class="form-control" placeholder="170">
                            </div>
                        </div>
                    </div>

                    <!-- Chẩn đoán -->
                    <div class="form-section">
                        <h5 class="mb-4 fw-bold text-primary"><i class="fas fa-diagnoses me-2"></i>Chẩn đoán & Kết luận</h5>
                        <div class="mb-3">
                            <label class="form-label">Chẩn đoán sơ bộ</label>
                            <textarea name="chanDoanSoBo" class="form-control" rows="2" placeholder="Mô tả triệu chứng..."></textarea>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Chẩn đoán ICD-10</label>
                            <input type="text" name="chanDoanICD10" class="form-control" placeholder="Ví dụ: J45 - Hen suyễn">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Triệu chứng</label>
                            <textarea name="trieuChung" class="form-control" rows="3" placeholder="Triệu chứng chính..."></textarea>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Quá trình bệnh lý</label>
                            <textarea name="quaTrinhBenhLy" class="form-control" rows="3" placeholder="Diễn tiến bệnh..."></textarea>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Hướng điều trị</label>
                            <textarea name="huongDieuTri" class="form-control" rows="3" placeholder="Kế hoạch điều trị..."></textarea>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Kết luận</label>
                            <textarea name="ketLuan" class="form-control" rows="3" placeholder="Tổng kết..."></textarea>
                        </div>
                    </div>

                    <!-- Chỉ định cận lâm sàng -->
                    <div class="form-section">
                        <h5 class="mb-4 fw-bold text-primary"><i class="fas fa-flask me-2"></i>Chỉ định cận lâm sàng</h5>
                        <div class="table-responsive">
                            <table class="table table-bordered table-sm" id="tableCLS">
                                <thead class="bg-light">
                                    <tr>
                                        <th>Dịch vụ CLS</th>
                                        <th>Ghi chú</th>
                                        <th style="width:60px;"></th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <tr>
                                        <td>
                                            <select name="maDichVuCLS" class="form-select" required>
                                                <option value="">Chọn dịch vụ</option>
                                                <c:forEach items="${danhSachCLS}" var="cls">
                                                    <option value="${cls.maDichVu}">${cls.tenDichVu}</option>
                                                </c:forEach>
                                            </select>
                                        </td>
                                        <td><input type="text" name="ghiChuCLS" class="form-control" placeholder="Ghi chú"></td>
                                        <td><button type="button" class="btn btn-danger btn-sm btn-remove-row"><i class="fas fa-trash"></i></button></td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                        <button type="button" class="btn btn-outline-primary btn-sm mt-3" id="btnAddCLS">
                            <i class="fas fa-plus me-1"></i>Thêm chỉ định CLS
                        </button>
                    </div>

                    <!-- Kê đơn thuốc -->
                    <div class="form-section">
                        <h5 class="mb-4 fw-bold text-primary"><i class="fas fa-prescription-bottle-alt me-2"></i>Kê đơn thuốc</h5>
                        <div class="table-responsive">
                            <table class="table table-bordered table-sm" id="tableThuoc">
                                <thead class="bg-light">
                                    <tr>
                                        <th>Tên thuốc</th>
                                        <th>Số lượng</th>
                                        <th>Liều dùng</th>
                                        <th>Ghi chú</th>
                                        <th style="width:60px;"></th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <tr>
                                        <td><input type="text" name="tenThuoc" class="form-control" placeholder="Tên thuốc" required></td>
                                        <td><input type="number" name="soLuong" class="form-control" min="1" placeholder="Số lượng" required></td>
                                        <td><input type="text" name="lieuDung" class="form-control" placeholder="Liều dùng"></td>
                                        <td><input type="text" name="ghiChuThuoc" class="form-control" placeholder="Ghi chú"></td>
                                        <td><button type="button" class="btn btn-danger btn-sm btn-remove-row"><i class="fas fa-trash"></i></button></td>
                                    </tr>
                                </tbody>
                            </table>
                        </div>
                        <button type="button" class="btn btn-outline-success btn-sm mt-3" id="btnAddThuoc">
                            <i class="fas fa-plus me-1"></i>Thêm thuốc
                        </button>
                    </div>

                    <!-- Nút lưu -->
                    <div class="text-end mt-5">
                        <button type="submit" class="btn btn-vin-save btn-lg shadow-lg">
                            <i class="fas fa-save me-2"></i>LƯU & IN PHIẾU KHÁM
                        </button>
                    </div>
                </form>
            </c:if>

            <c:if test="${benhNhan == null}">
                <div class="text-center py-5">
                    <i class="fas fa-exclamation-triangle fa-5x text-danger mb-4"></i>
                    <h4 class="text-danger">Không tìm thấy thông tin bệnh nhân!</h4>
                    <p>Vui lòng quay lại danh sách chờ khám.</p>
                </div>
            </c:if>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp" />

<!-- JavaScript thêm dòng động -->
<script>
    // Thêm dòng CLS
    document.getElementById('btnAddCLS').addEventListener('click', function() {
        const tbody = document.querySelector('#tableCLS tbody');
        const row = document.createElement('tr');
        row.innerHTML = `
            <td>
                <select name="maDichVuCLS" class="form-select" required>
                    <option value="">Chọn dịch vụ</option>
                    <c:forEach items="${danhSachCLS}" var="cls">
                        <option value="${cls.maDichVu}">${cls.tenDichVu}</option>
                    </c:forEach>
                </select>
            </td>
            <td><input type="text" name="ghiChuCLS" class="form-control" placeholder="Ghi chú"></td>
            <td><button type="button" class="btn btn-danger btn-sm btn-remove-row"><i class="fas fa-trash"></i></button></td>
        `;
        tbody.appendChild(row);
        row.querySelector('.btn-remove-row').onclick = () => row.remove();
    });

    // Thêm dòng thuốc
    document.getElementById('btnAddThuoc').addEventListener('click', function() {
        const tbody = document.querySelector('#tableThuoc tbody');
        const row = document.createElement('tr');
        row.innerHTML = `
            <td><input type="text" name="tenThuoc" class="form-control" placeholder="Tên thuốc" required></td>
            <td><input type="number" name="soLuong" class="form-control" min="1" placeholder="Số lượng" required></td>
            <td><input type="text" name="lieuDung" class="form-control" placeholder="Liều dùng"></td>
            <td><input type="text" name="ghiChuThuoc" class="form-control" placeholder="Ghi chú"></td>
            <td><button type="button" class="btn btn-danger btn-sm btn-remove-row"><i class="fas fa-trash"></i></button></td>
        `;
        tbody.appendChild(row);
        row.querySelector('.btn-remove-row').onclick = () => row.remove();
    });
</script>