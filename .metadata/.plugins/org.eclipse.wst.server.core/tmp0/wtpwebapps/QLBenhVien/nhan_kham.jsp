<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>

<jsp:include page="header.jsp">
    <jsp:param name="pageTitle" value="Nhận Khám Bệnh Nhân"/>
</jsp:include>

<style>
    :root {
        --vin-blue: #0f4c81;
        --vin-blue-dark: #0a365e;
        --vin-gold: #cfa05a;
        --vin-bg-light: #f4f7f6;
        --vin-input-readonly: #eef2f5;
        --vin-text-gray: #555;
    }

    body { background-color: var(--vin-bg-light); }

    .card-vin {
        border: none;
        border-radius: 20px;
        box-shadow: 0 10px 30px rgba(0,0,0,0.1);
        background: white;
        overflow: hidden;
    }

    .card-header-vin {
        background: linear-gradient(135deg, var(--vin-blue), var(--vin-blue-dark));
        color: white;
        padding: 30px;
        border-bottom: 5px solid var(--vin-gold);
    }

    .section-title {
        color: var(--vin-blue);
        font-weight: 700;
        font-size: 1.1rem;
        margin-bottom: 25px;
        padding-bottom: 10px;
        border-bottom: 2px solid var(--vin-gold);
        position: relative;
    }

    .btn-vin-primary {
        background-color: var(--vin-blue);
        color: white;
        font-weight: 600;
        padding: 15px 40px;
        border-radius: 8px;
        box-shadow: 0 6px 15px rgba(15,76,129,0.3);
    }

    .btn-vin-primary:hover {
        background-color: var(--vin-gold);
        transform: translateY(-3px);
    }
</style>

<div class="container py-5">
    <div class="row justify-content-center">
        <div class="col-lg-11">
            <div class="card-vin">
                <div class="card-header-vin text-center">
                    <h3 class="mb-0 fw-bold"><i class="fas fa-file-medical-alt fa-2x me-3"></i>TIẾP NHẬN & NHẬN KHÁM BỆNH NHÂN</h3>
                    <p class="mb-0 mt-2 opacity-90">Ngày tiếp nhận: <fmt:formatDate value="<%= new java.util.Date() %>" pattern="dd/MM/yyyy"/></p>
                </div>

                <div class="card-body p-5">
                    <form action="NhanKhamServlet" method="post">
                        <input type="hidden" name="action" value="nhan">
                        <input type="hidden" name="maBenhNhan" value="${maBenhNhan}">
                        <c:if test="${not empty maHen}">
                            <input type="hidden" name="maHen" value="${maHen}">
                        </c:if>

                        <div class="row g-5">
                            <!-- CỘT TRÁI: THÔNG TIN BỆNH NHÂN -->
                            <div class="col-lg-5">
                                <h5 class="section-title"><i class="fas fa-user-circle me-2"></i>Thông tin bệnh nhân</h5>

                                <div class="bg-light p-4 rounded-3 mb-4 border-start border-primary border-5">
                                    <h4 class="fw-bold text-primary">${hoTen}</h4>
                                    <p class="mb-1"><strong>Mã BN:</strong> BN<fmt:formatNumber value="${maBenhNhan}" pattern="000000"/></p>
                                    <p class="mb-1"><strong>Ngày sinh:</strong> ${ngaySinh}</p>
                                    <p class="mb-0"><strong>Giới tính:</strong> ${gioiTinh}</p>
                                </div>

                                <div class="mb-4">
                                    <label class="form-label fw-bold text-primary">Đối tượng khám <span class="text-danger">*</span></label>
                                    <select name="doiTuong" class="form-select form-select-lg" required>
                                        <option value="">-- Chọn đối tượng --</option>
                                        <option value="BHYT">Bảo hiểm y tế (BHYT)</option>
                                        <option value="VienPhi">Viện phí (Thu phí)</option>
                                        <option value="MienPhi">Miễn phí / Chính sách</option>
                                        <option value="DichVu">Khám dịch vụ</option>
                                    </select>
                                </div>
                            </div>

                            <!-- CỘT PHẢI: THÔNG TIN TIẾP NHẬN -->
                            <div class="col-lg-7">
                                <h5 class="section-title"><i class="fas fa-stethoscope me-2"></i>Thông tin tiếp nhận & chỉ định</h5>

                                <div class="row g-4">
                                    <div class="col-12">
                                        <label class="form-label fw-bold">Chuyên khoa khám <span class="text-danger">*</span></label>
                                        <select name="maKhoaKham" class="form-select form-select-lg" required>
                                            <option value="">-- Chọn khoa khám --</option>
                                            <c:forEach items="${danhSachKhoa}" var="k">
                                                <option value="${k.maKhoa}">${k.tenKhoa}</option>
                                            </c:forEach>
                                        </select>
                                    </div>

                                    <div class="col-12">
                                        <label class="form-label fw-bold">Lý do khám / Triệu chứng <span class="text-danger">*</span></label>
                                        <textarea name="lyDoKham" class="form-control form-control-lg" rows="5" required 
                                                  placeholder="Mô tả rõ triệu chứng, lý do đến khám hoặc yêu cầu chuyên môn..."></textarea>
                                    </div>

                                    <div class="col-12">
                                        <div class="bg-warning bg-opacity-10 p-4 rounded border border-warning">
                                            <h6 class="fw-bold text-warning mb-3"><i class="fas fa-credit-card me-2"></i>Thông tin Bảo hiểm Y tế (nếu có)</h6>
                                            <div class="row g-3">
                                                <div class="col-md-6">
                                                    <label class="form-label">Số thẻ BHYT</label>
                                                    <input type="text" name="soTheBHYT" class="form-control form-control-lg" placeholder="Nhập số thẻ BHYT">
                                                </div>
                                                <div class="col-md-6">
                                                    <label class="form-label">Nơi đăng ký KCB ban đầu</label>
                                                    <input type="text" name="congTyBHYT" class="form-control form-control-lg" placeholder="VD: BV Bạch Mai, BV Việt Đức...">
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="text-end mt-5 pt-4 border-top">
                            <a href="BenhNhanServlet?action=chitiet&maBN=${maBenhNhan}" class="btn btn-outline-secondary btn-lg px-5 me-3">
                                <i class="fas fa-arrow-left me-2"></i>Quay lại
                            </a>
                            <button type="submit" class="btn btn-vin-primary btn-lg px-5 fw-bold">
                                <i class="fas fa-check-circle me-2"></i>Xác nhận & Chuyển vào khoa
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp" />