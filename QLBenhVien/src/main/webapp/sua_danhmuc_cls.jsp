<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<jsp:include page="header.jsp">
    <jsp:param name="pageTitle" value="Sửa Dịch vụ CLS"/>
</jsp:include>

<style>
    .card-modern { border-radius: 12px; box-shadow: 0 4px 20px rgba(0,0,0,0.05); }
    .card-header-vin { background: #1a3c6e; color: white; border-bottom: 4px solid #e8a035; }
    .btn-vin-save { background: #e8a035; color: white; border: none; }
    .btn-vin-save:hover { background: #d48c2c; }
    .form-label { font-weight: 600; color: #1a3c6e; }
</style>

<div class="container py-5">
    <div class="card-modern shadow-lg">
        <div class="card-header-vin text-white py-4">
            <h3 class="mb-0 fw-bold text-center">
                <i class="fas fa-edit me-3"></i>SỬA DỊCH VỤ CẬN LÂM SÀNG
            </h3>
        </div>

        <div class="card-body p-5">
            <c:if test="${dichVu != null}">
                <form action="DanhMucCLSServlet" method="post">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="maDichVu" value="${dichVu.maDichVu}">

                    <div class="mb-4">
                        <label class="form-label">Tên dịch vụ <span class="text-danger">*</span></label>
                        <input type="text" name="tenDichVu" class="form-control form-control-lg" 
                               value="${dichVu.tenDichVu}" required>
                    </div>

                    <div class="mb-4">
                        <label class="form-label">Loại dịch vụ</label>
                        <select name="loaiDichVu" class="form-select form-select-lg">
                            <option value="Xet_nghiem" ${dichVu.loaiDichVu == 'Xet_nghiem' ? 'selected' : ''}>Xét nghiệm</option>
                            <option value="Chan_doan_hinh_anh" ${dichVu.loaiDichVu == 'Chan_doan_hinh_anh' ? 'selected' : ''}>Chẩn đoán hình ảnh</option>
                            <option value="Chan_doan_chuc_nang" ${dichVu.loaiDichVu == 'Chan_doan_chuc_nang' ? 'selected' : ''}>Chẩn đoán chức năng</option>
                            <option value="Tham_khao" ${dichVu.loaiDichVu == 'Tham_khao' ? 'selected' : ''}>Thăm khám khác</option>
                        </select>
                    </div>

                    <div class="mb-4">
                        <label class="form-label">Giá dịch vụ (VNĐ) <span class="text-danger">*</span></label>
                        <input type="number" name="giaDichVu" class="form-control form-control-lg" 
                               value="${dichVu.giaDichVu}" min="0" step="1000" required>
                    </div>

                    <div class="text-end mt-5">
                        <a href="DanhMucCLSServlet?action=list" class="btn btn-secondary btn-lg me-3">Hủy</a>
                        <button type="submit" class="btn btn-vin-save btn-lg">
                            <i class="fas fa-save me-2"></i>Cập nhật dịch vụ
                        </button>
                    </div>
                </form>
            </c:if>

            <c:if test="${dichVu == null}">
                <div class="text-center py-5">
                    <i class="fas fa-exclamation-triangle fa-5x text-danger mb-4"></i>
                    <h4 class="text-danger">Không tìm thấy dịch vụ để sửa!</h4>
                    <a href="DanhMucCLSServlet?action=list" class="btn btn-primary mt-3">Quay lại danh sách</a>
                </div>
            </c:if>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp" />