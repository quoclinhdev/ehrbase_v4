<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Cập nhật Bệnh nhân - HIS System</title>
    <jsp:include page="header.jsp" /> 
</head>
<body class="bg-light">

<div class="container py-5">
    <div class="row justify-content-center">
        <div class="col-lg-11">
            <form action="BenhNhanServlet" method="post" enctype="multipart/form-data" class="card shadow-lg border-0">
                <div class="card-header bg-warning text-dark py-3">
                    <div class="d-flex justify-content-between align-items-center">
                        <h4 class="mb-0 fw-bold"><i class="fas fa-user-edit me-2"></i>CẬP NHẬT THÔNG TIN BỆNH NHÂN</h4>
                        <a href="BenhNhanServlet" class="btn btn-outline-dark btn-sm"><i class="fas fa-arrow-left me-2"></i>Quay lại</a>
                    </div>
                </div>

                <div class="card-body p-4 bg-white">
                    <input type="hidden" name="action" value="capnhat">
                    <input type="hidden" name="maBenhNhan" value="${maBenhNhan}">
                    
                    <div class="row g-4">
                        <div class="col-lg-9">
                            <h6 class="text-uppercase fw-bold text-primary mb-3 border-bottom pb-2">I. Thông tin hành chính</h6>
                            <div class="row g-3">
                                <div class="col-md-4">
                                    <label class="form-label fw-bold small">Họ và tên <span class="text-danger">*</span></label>
                                    <input type="text" name="hoTen" class="form-control text-uppercase fw-bold" value="${hoTen}" required>
                                </div>
                                <div class="col-md-3">
                                    <label class="form-label fw-bold small">Ngày sinh</label>
                                    <input type="date" name="ngaySinh" class="form-control" value="${ngaySinh}">
                                </div>
                                <div class="col-md-2">
                                    <label class="form-label fw-bold small">Giới tính</label>
                                    <select name="gioiTinh" class="form-select">
                                        <option value="Nam" ${gioiTinh == 'Nam' ? 'selected' : ''}>Nam</option>
                                        <option value="Nữ" ${gioiTinh == 'Nữ' ? 'selected' : ''}>Nữ</option>
                                    </select>
                                </div>
                                <div class="col-md-3">
                                    <label class="form-label fw-bold small">Số điện thoại</label>
                                    <input type="text" name="sdt" class="form-control" value="${sdt}">
                                </div>

                                <div class="col-md-4">
                                    <label class="form-label fw-bold small">CCCD/CMND</label>
                                    <input type="text" name="cccd" class="form-control" value="${cccd}">
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label fw-bold small">Quốc tịch</label>
                                    <input type="text" name="quocTich" class="form-control" value="${quocTich}">
                                </div>
                                <div class="col-md-4">
                                    <label class="form-label fw-bold small">Dân tộc</label>
                                    <input type="text" name="danToc" class="form-control" value="${danToc}">
                                </div>
                            </div>

                            <h6 class="text-uppercase fw-bold text-primary mt-4 mb-3 border-bottom pb-2">II. Địa chỉ liên hệ</h6>
                            <div class="alert alert-light border small text-muted mb-2">
                                <i class="fas fa-info-circle me-1"></i> Địa chỉ hiện tại: <strong>${diaChiChiTiet}, ${diaChiXa}, ${diaChiTinh}</strong>
                            </div>
                            <div class="row g-3">
                                <input type="hidden" id="oldTinh" value="${diaChiTinh}">
                                <input type="hidden" id="oldXa" value="${diaChiXa}">

                                <div class="col-md-6">
                                    <label class="form-label fw-bold small">Tỉnh / Thành phố (Chọn lại nếu thay đổi)</label>
                                    <select name="diaChiTinh" id="tinhThanh" class="form-select">
                                        <option value="${diaChiTinh}" selected>${diaChiTinh}</option>
                                    </select>
                                </div>
                                <div class="col-md-6">
                                    <label class="form-label fw-bold small">Quận / Huyện / Xã</label>
                                    <select name="diaChiXa" id="xaPhuong" class="form-select">
                                        <option value="${diaChiXa}" selected>${diaChiXa}</option>
                                    </select>
                                </div>
                                <div class="col-12">
                                    <label class="form-label fw-bold small">Số nhà, đường, thôn/xóm</label>
                                    <input type="text" name="diaChiChiTiet" class="form-control" value="${diaChiChiTiet}">
                                </div>
                            </div>
                        </div>

                        <div class="col-lg-3">
                            <div class="card border-0 bg-light p-3 h-100">
                                <div class="text-center mb-3">
                                    <label class="form-label fw-bold text-primary">Ảnh nhận diện</label>
                                    <div class="photo-preview-box mx-auto bg-white border" style="width: 100%; height: 180px; display: flex; align-items: center; justify-content: center; overflow: hidden; border-radius: 8px;">
                                        <c:choose>
                                            <c:when test="${not empty anhBase64}">
                                                <img id="photoPreview" src="${anhBase64}" style="width: 100%; height: 100%; object-fit: cover;">
                                                <div id="placeholderText" style="display: none;"></div>
                                            </c:when>
                                            <c:otherwise>
                                                <img id="photoPreview" src="#" style="display:none; width: 100%; height: 100%; object-fit: cover;">
                                                <div id="placeholderText" class="text-center p-3">
                                                    <i class="fas fa-camera text-muted fa-2x mb-2"></i><br>
                                                    <small class="text-muted">Chưa có ảnh</small>
                                                </div>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                    <input type="file" name="anhCaNhan" class="form-control form-control-sm mt-2" accept="image/*" onchange="previewPhoto(this)">
                                    <small class="text-danger fst-italic" style="font-size: 0.75rem;">*Để trống nếu không thay đổi ảnh</small>
                                </div>

                                <hr class="text-muted opacity-25">

                                <div class="mb-3">
                                    <label class="form-label fw-bold small">Người liên hệ khẩn cấp</label>
                                    <input type="text" name="hoTenNguoiThan" class="form-control form-control-sm mb-1" placeholder="Họ tên" value="${hoTenNguoiThan}">
                                    <input type="text" name="sdtNguoiThan" class="form-control form-control-sm" placeholder="SĐT" value="${sdtNguoiThan}">
                                </div>
                                <div class="mb-3">
                                    <label class="form-label fw-bold small">Tiền sử bệnh cá nhân</label>
                                    <textarea name="tienSuBenhCaNhan" class="form-control form-control-sm" rows="3">${tienSuCaNhan}</textarea>
                                </div>
                                <div class="mb-3">
                                    <label class="form-label fw-bold small">Tiền sử bệnh gia đình</label>
                                    <textarea name="tienSuBenhGiaDinh" class="form-control form-control-sm" rows="3">${tienSuGiaDinh}</textarea>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="card-footer bg-light text-end py-3">
                    <a href="BenhNhanServlet" class="btn btn-secondary me-2">Hủy bỏ</a>
                    <button type="submit" class="btn btn-warning fw-bold px-4"><i class="fas fa-sync-alt me-2"></i>Cập Nhật Hồ Sơ</button>
                </div>
            </form>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp" />

<script>
    function previewPhoto(input) {
        const preview = document.getElementById('photoPreview');
        const placeholder = document.getElementById('placeholderText');
        if (input.files && input.files[0]) {
            const reader = new FileReader();
            reader.onload = function(e) {
                preview.src = e.target.result;
                preview.style.display = 'block';
                if(placeholder) placeholder.style.display = 'none';
            }
            reader.readAsDataURL(input.files[0]);
        }
    }

    // Logic Tỉnh/Thành cho trang Edit
    const DVHC_JSON_URL = 'resources/data/dvhcvn-2025.json';
    let divisions = [];
    document.addEventListener('DOMContentLoaded', function () {
        fetch(DVHC_JSON_URL).then(r => r.json()).then(data => {
            divisions = data;
            const tinhSelect = document.getElementById('tinhThanh');
            const oldTinh = document.getElementById('oldTinh').value;
            
            // Xóa options cũ (trừ cái selected hiện tại do JSP render)
            // Tuy nhiên để đơn giản, ta load lại từ đầu và set selected
            tinhSelect.innerHTML = '<option value="">-- Chọn Tỉnh/Thành --</option>';
            
            divisions.sort((a, b) => a.name.localeCompare(b.name));
            divisions.forEach(prov => {
                const opt = document.createElement('option');
                opt.value = prov.name; 
                opt.textContent = prov.name; 
                opt.dataset.code = prov.code;
                if(prov.name === oldTinh) opt.selected = true;
                tinhSelect.appendChild(opt);
            });
            
            // Trigger change event manually to load Districts/Wards if a province is selected
            if(oldTinh) {
                tinhSelect.dispatchEvent(new Event('change'));
            }

        }).catch(e => console.error(e));

        document.getElementById('tinhThanh').addEventListener('change', function () {
            const code = this.selectedOptions[0]?.dataset.code;
            const xaSelect = document.getElementById('xaPhuong');
            const oldXa = document.getElementById('oldXa').value;

            xaSelect.innerHTML = '<option value="">-- Chọn Phường/Xã --</option>';
            
            if (!code) return; // Nếu chọn lại giá trị rỗng hoặc không tìm thấy code
            
            const prov = divisions.find(p => p.code == code);
            if (prov && prov.wards) {
                prov.wards.sort((a, b) => a.name.localeCompare(b.name));
                prov.wards.forEach(w => {
                    const opt = document.createElement('option');
                    opt.value = w.name; opt.textContent = w.name;
                    if(w.name === oldXa && this.value === document.getElementById('oldTinh').value) {
                         opt.selected = true;
                    }
                    xaSelect.appendChild(opt);
                });
            }
        });
    });
</script>

</body>
</html>