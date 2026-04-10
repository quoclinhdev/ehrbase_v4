<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

<jsp:include page="header.jsp">
    <jsp:param name="pageTitle" value="Sửa Thuốc" />
    <jsp:param name="currentPage" value="danhmucthuoc" />
</jsp:include>

<div class="content-body">
    <div class="container-fluid">
        <div class="card-vin">
            <div class="card-vin-header">
                <h3 class="card-vin-title"><i class="fas fa-edit"></i> SỬA THÔNG TIN THUỐC</h3>
            </div>
            <div class="card-vin-body">
                <c:if test="${thuoc != null}">
                    <form action="DanhMucThuocServlet" method="post">
                        <input type="hidden" name="action" value="update">
                        <input type="hidden" name="maThuoc" value="${thuoc.maThuoc}">

                        <div class="row g-3">
                            <div class="col-md-5">
                                <label class="form-label">Tên thuốc</label>
                                <input type="text" name="tenThuoc" class="form-control" value="${thuoc.tenThuoc}" required>
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Hoạt chất</label>
                                <input type="text" name="hoatChat" class="form-control" value="${thuoc.hoatChat}">
                            </div>
                            <div class="col-md-3">
                                <label class="form-label">Đơn vị tính</label>
                                <input type="text" name="donViTinh" class="form-control" value="${thuoc.donViTinh}">
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Đơn giá (VNĐ)</label>
                                <input type="number" name="donGia" class="form-control" value="${thuoc.donGia}" min="0" required>
                            </div>
                            <div class="col-md-3">
                                <label class="form-label">Số lượng tồn</label>
                                <input type="number" name="soLuongTon" class="form-control" value="${thuoc.soLuongTon}" min="0">
                            </div>
                        </div>

                        <div class="text-end mt-4">
                            <a href="DanhMucThuocServlet?action=list" class="btn btn-secondary me-3">Hủy</a>
                            <button type="submit" class="btn btn-vin-primary">Cập nhật thuốc</button>
                        </div>
                    </form>
                </c:if>
                <c:if test="${thuoc == null}">
                    <div class="alert alert-warning">Không tìm thấy thuốc để sửa!</div>
                </c:if>
            </div>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp" />