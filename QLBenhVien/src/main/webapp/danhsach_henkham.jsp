<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>

<%
    if (session.getAttribute("hoTen") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Danh Sách Hẹn Khám Hôm Nay | HIS System</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">

    <style>
        body { font-family: 'Inter', sans-serif; background-color: #f3f6f9; }
        .navbar { background: white; box-shadow: 0 2px 10px rgba(0,0,0,0.05); padding: 1rem 0; }
        .card { border: none; border-radius: 12px; box-shadow: 0 0.5rem 1rem rgba(0,0,0,0.05); }
        .card-header { background: white; border-bottom: 1px solid #eee; font-weight: 600; }
        .table thead th { background-color: #f8f9fa; text-transform: uppercase; font-size: 0.85rem; color: #6c757d; }
    </style>
</head>
<body>

    <nav class="navbar navbar-expand-lg navbar-light sticky-top">
        <div class="container-fluid px-4">
            <a class="navbar-brand fw-bold text-primary" href="dashboard.jsp">
                <i class="fas fa-hospital-user me-2"></i>HIS SYSTEM
            </a>
            <div class="collapse navbar-collapse justify-content-end">
                <ul class="navbar-nav align-items-center">
                    <li class="nav-item me-3">
                        <span class="text-muted small">Xin chào,</span>
                        <span class="fw-bold text-dark"><%= session.getAttribute("hoTen") %></span>
                        <span class="badge bg-info text-dark ms-1"><%= session.getAttribute("vaiTro") %></span>
                    </li>
                    <li class="nav-item">
                        <a href="LogoutServlet" class="btn btn-outline-danger btn-sm">
                            <i class="fas fa-sign-out-alt me-1"></i> Đăng xuất
                        </a>
                    </li>
                </ul>
            </div>
        </div>
    </nav>

    <div class="container-fluid px-4 py-4">
        <div class="row">
            <div class="col-12">
                <div class="card">
                    <div class="card-header d-flex justify-content-between align-items-center">
                        <h5 class="card-title mb-0">
                            <i class="fas fa-calendar-check text-primary me-2"></i>
                            Danh Sách Hẹn Khám Hôm Nay
                            <span class="badge bg-primary rounded-pill">${danhSachHen.size()}</span>
                        </h5>
                        <a href="BenhNhanServlet" class="btn btn-outline-secondary btn-sm">
                            <i class="fas fa-arrow-left me-1"></i> Quay lại tiếp nhận
                        </a>
                    </div>
                    <div class="card-body p-0 table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead>
                                <tr>
                                    <th class="ps-4">Giờ hẹn</th>
                                    <th>Bệnh nhân</th>
                                    <th>Khoa / Bác sĩ</th>
                                    <th>Mục đích khám</th>
                                    <th>Nhóm BN</th>
                                    <th>Hình thức</th>
                                    <th>Trạng thái</th>
                                    <th class="text-end pe-4">Thao tác</th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:if test="${empty danhSachHen}">
                                    <tr>
                                        <td colspan="8" class="text-center py-5 text-muted">
                                            <i class="fas fa-calendar-times fa-3x mb-3"></i><br>
                                            Không có cuộc hẹn nào hôm nay
                                        </td>
                                    </tr>
                                </c:if>
                                <c:forEach items="${danhSachHen}" var="hk">
                                    <tr>
                                        <td class="ps-4 fw-bold text-primary">${hk.thoiGianHen}</td>
                                        <td>
                                            <strong>${hk.hoTen}</strong><br>
                                            <small class="text-muted">Mã BN: ${hk.maBenhNhan} | ${hk.ngaySinh} - ${hk.gioiTinh}</small>
                                        </td>
                                        <td>
                                            <span class="badge bg-light text-dark border">${hk.tenKhoa != null ? hk.tenKhoa : 'Chưa chọn'}</span><br>
                                            <small>${hk.tenBacSi != null ? hk.tenBacSi : 'Chưa chọn'}</small>
                                        </td>
                                        <td>${hk.mucDichKham}</td>
                                        <td>${hk.nhomBenhNhan != null ? hk.nhomBenhNhan : 'Thường'}</td>
                                        <td>${hk.hinhThuc != null ? hk.hinhThuc : 'Ngoại trú'}</td>
                                        <td>
                                            <span class="badge bg-${hk.trangThai == 'moi' ? 'success' : 'secondary'}">
                                                ${hk.trangThai == 'moi' ? 'Mới' : hk.trangThai}
                                            </span>
                                        </td>
                                        <td class="text-end pe-4">
                                            <a href="TiepNhanServlet?action=nhan&maHen=${hk.maCuocHen}" 
                                               class="btn btn-success btn-sm" 
                                               onclick="return confirm('Xác nhận nhận bệnh nhân này vào khám?')">
                                                <i class="fas fa-check"></i> Nhận
                                            </a>
                                            <a href="HenKhamServlet?action=huy&maHen=${hk.maCuocHen}" 
                                               class="btn btn-outline-danger btn-sm" 
                                               onclick="return confirm('Hủy cuộc hẹn này?')">
                                                <i class="fas fa-times"></i>
                                            </a>
                                        </td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>