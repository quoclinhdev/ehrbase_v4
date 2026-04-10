<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>

<jsp:include page="header.jsp">
    <jsp:param name="pageTitle" value="Quản lý Danh mục CLS"/>
</jsp:include>

<style>
    :root {
        --vin-primary: #1a3c6e;
        --vin-secondary: #e8a035;
        --vin-bg-light: #f3f6f9;
    }

    body { background-color: var(--vin-bg-light); font-family: 'Segoe UI', sans-serif; }
    .card-modern { border: none; border-radius: 12px; box-shadow: 0 4px 20px rgba(0,0,0,0.05); background: white; }
    .card-header-vin { background: var(--vin-primary); color: white; border-bottom: 4px solid var(--vin-secondary); }
    .btn-vin-primary { background: var(--vin-primary); color: white; border: none; }
    .btn-vin-primary:hover { background: #132f58; }
    .btn-vin-edit { background: #ffc107; color: black; border: none; }
    .btn-vin-delete { background: #dc3545; color: white; border: none; }
    .table-modern thead th { background: #f8f9fa; color: var(--vin-primary); font-weight: 600; text-transform: uppercase; }
</style>

<div class="container py-5">
    <div class="card-modern shadow-lg">
        <div class="card-header-vin text-white py-4">
            <h3 class="mb-0 fw-bold text-center">
                <i class="fas fa-flask-vial me-3"></i>QUẢN LÝ DANH MỤC DỊCH VỤ CẬN LÂM SÀNG
            </h3>
        </div>

        <div class="card-body p-5">
            <!-- Thông báo thành công -->
            <c:if test="${not empty sessionScope.success}">
                <div class="alert alert-success alert-dismissible fade show">
                    ${sessionScope.success}
                    <c:remove var="success" scope="session"/>
                </div>
            </c:if>

            <!-- Thông báo lỗi -->
            <c:if test="${not empty requestScope.error}">
                <div class="alert alert-danger alert-dismissible fade show">
                    ${requestScope.error}
                </div>
            </c:if>

            <!-- Form Thêm mới -->
            <div class="mb-5">
                <h5 class="fw-bold text-primary mb-3"><i class="fas fa-plus-circle me-2"></i>Thêm dịch vụ CLS mới</h5>
                <form action="DanhMucCLSServlet" method="post" class="row g-3">
                    <input type="hidden" name="action" value="insert">

                    <div class="col-md-4">
                        <label class="form-label">Tên dịch vụ <span class="text-danger">*</span></label>
                        <input type="text" name="tenDichVu" class="form-control" required placeholder="Ví dụ: Xét nghiệm máu tổng quát">
                    </div>

                    <div class="col-md-3">
                        <label class="form-label">Loại dịch vụ</label>
                        <select name="loaiDichVu" class="form-select">
                            <option value="Xet_nghiem">Xét nghiệm</option>
                            <option value="Chan_doan_hinh_anh">Chẩn đoán hình ảnh</option>
                            <option value="Chan_doan_chuc_nang">Chẩn đoán chức năng</option>
                            <option value="Tham_khao">Thăm khám khác</option>
                        </select>
                    </div>

                    <div class="col-md-3">
                        <label class="form-label">Giá dịch vụ (VNĐ) <span class="text-danger">*</span></label>
                        <input type="number" name="giaDichVu" class="form-control" min="0" step="1000" required placeholder="150000">
                    </div>

                    <div class="col-md-2 d-flex align-items-end">
                        <button type="submit" class="btn btn-vin-save w-100">
                            <i class="fas fa-save me-1"></i>Lưu
                        </button>
                    </div>
                </form>
            </div>

            <!-- Danh sách -->
            <h5 class="fw-bold text-primary mb-3"><i class="fas fa-list-ul me-2"></i>Danh sách dịch vụ CLS</h5>
            <div class="table-responsive">
                <table class="table table-modern table-hover table-bordered">
                    <thead>
                        <tr>
                            <th class="text-center">Mã DV</th>
                            <th>Tên dịch vụ</th>
                            <th>Loại dịch vụ</th>
                            <th class="text-end">Giá (VNĐ)</th>
                            <th class="text-center">Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach var="cls" items="${danhSachCLS}">
                            <tr>
                                <td class="text-center">${cls.maDichVu}</td>
                                <td>${cls.tenDichVu}</td>
                                <td>${cls.loaiDichVu}</td>
                                <td class="text-end">
                                    <fmt:formatNumber value="${cls.giaDichVu}" type="number" minFractionDigits="0"/> ₫
                                </td>
                                <td class="text-center">
                                    <a href="DanhMucCLSServlet?action=edit&maDichVu=${cls.maDichVu}" 
                                       class="btn btn-vin-edit btn-sm me-1">
                                        <i class="fas fa-edit"></i> Sửa
                                    </a>
                                    <a href="DanhMucCLSServlet?action=delete&maDichVu=${cls.maDichVu}" 
                                       class="btn btn-vin-delete btn-sm"
                                       onclick="return confirm('Bạn có chắc muốn xóa dịch vụ \"${cls.tenDichVu}\" này?');">
                                        <i class="fas fa-trash"></i> Xóa
                                    </a>
                                </td>
                            </tr>
                        </c:forEach>

                        <c:if test="${empty danhSachCLS}">
                            <tr>
                                <td colspan="5" class="text-center text-muted py-5">
                                    <i class="fas fa-inbox fa-3x mb-3"></i><br>
                                    Chưa có dịch vụ CLS nào. Hãy thêm mới bên trên!
                                </td>
                            </tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp" />