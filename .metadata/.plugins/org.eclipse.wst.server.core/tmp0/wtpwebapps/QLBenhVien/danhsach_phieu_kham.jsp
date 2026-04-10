<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>

<jsp:include page="header.jsp">
    <jsp:param name="pageTitle" value="Danh sách Phiếu Khám" />
    <jsp:param name="currentPage" value="danhsachphieukham" />
</jsp:include>

<div class="content-body">
    <div class="container-fluid">
        <div class="card-vin">
            <div class="card-vin-header">
                <h3 class="card-vin-title">
                    <i class="fas fa-file-medical me-3"></i>DANH SÁCH PHIẾU KHÁM
                </h3>
            </div>

            <div class="card-vin-body">
                <!-- Alert -->
                <c:if test="${not empty sessionScope.success}">
                    <div class="alert alert-success alert-dismissible fade show mb-4">
                        <i class="fas fa-check-circle me-2"></i> ${sessionScope.success}
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                    <c:remove var="success" scope="session"/>
                </c:if>

                <c:if test="${not empty requestScope.error}">
                    <div class="alert alert-danger alert-dismissible fade show mb-4">
                        <i class="fas fa-exclamation-triangle me-2"></i> ${requestScope.error}
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                </c:if>

                <!-- Table danh sách -->
                <div class="table-responsive">
                    <table class="table table-hover table-bordered vin-table">
                        <thead class="table-light">
                            <tr>
                                <th>Mã phiếu</th>
                                <th>Bệnh nhân</th>
                                <th>Mã BN</th>
                                <th>Ngày khám</th>
                                <th>Bác sĩ</th>
                                <th>Chẩn đoán sơ bộ</th>
                                <th>Trạng thái</th>
                                <th>Thao tác</th>
                            </tr>
                        </thead>
                        <tbody>
                            <c:forEach var="phieu" items="${danhSachPhieu}">
                                <tr>
                                    <td>PK<fmt:formatNumber value="${phieu.maPhieuKham}" pattern="000000"/></td>
                                    <td><strong>${phieu.hoTenBN}</strong></td>
                                    <td>BN${phieu.maBN}</td>
                                    <td>${phieu.ngayKham}</td>
                                    <td>${phieu.bacSi}</td>
                                    <td>${phieu.chanDoanSoBo}</td>
                                    <td>
                                        <span class="badge ${phieu.trangThai == 'DaKham' ? 'bg-success' : 'bg-warning'}">
                                            ${phieu.trangThai == 'DaKham' ? 'Đã khám' : 'Đang xử lý'}
                                        </span>
                                    </td>
                                    <td class="text-center">
                                        <a href="XemPhieuKhamServlet?maPhieuKham=${phieu.maPhieuKham}"
                                           class="btn btn-primary btn-sm rounded-pill">
                                            <i class="fas fa-eye me-1"></i>Xem
                                        </a>
                                    </td>
                                </tr>
                            </c:forEach>

                            <c:if test="${empty danhSachPhieu}">
                                <tr>
                                    <td colspan="8" class="text-center py-5 text-muted">
                                        <i class="fas fa-file-medical-alt fa-3x mb-3 opacity-50"></i><br>
                                        <strong>Chưa có phiếu khám nào</strong><br>
                                        <small>Hãy khám bệnh để tạo phiếu mới</small>
                                    </td>
                                </tr>
                            </c:if>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp" />