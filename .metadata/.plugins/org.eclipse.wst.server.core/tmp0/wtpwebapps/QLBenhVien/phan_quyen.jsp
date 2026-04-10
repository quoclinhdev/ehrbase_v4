<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<%
    // Guard
    Object vaiTro = session.getAttribute("vaiTro");
    if (!"Quan Tri He Thong".equalsIgnoreCase(vaiTro != null ? vaiTro.toString() : "")) {
        response.sendRedirect(request.getContextPath() + "/dashboard.jsp");
        return;
    }
%>
<%@ include file="header.jsp" %>

<style>
/* ─── Phân quyền page ─────────────────────────────── */
.pq-title {
    font-size: 20px; font-weight: 700; color: var(--vin-blue);
    display: flex; align-items: center; gap: 10px;
}
.pq-subtitle { color: #64748b; font-size: 13px; margin-top: 4px; }

/* Bảng phân quyền */
.pq-table { width: 100%; border-collapse: separate; border-spacing: 0; font-size: 13.5px; }

.pq-table thead tr th {
    background: var(--vin-blue); color: white;
    padding: 13px 16px; font-weight: 600;
    position: sticky; top: 0; z-index: 5;
}
.pq-table thead tr th:first-child { border-radius: 10px 0 0 0; min-width: 210px; }
.pq-table thead tr th:last-child  { border-radius: 0 10px 0 0; }
.pq-table thead th { text-align: center; }
.pq-table thead th:first-child { text-align: left; }

/* Nhóm header phân cách trang */
.pq-table tr.section-row td {
    background: #f0f4fb; color: var(--vin-blue);
    font-size: 11px; font-weight: 700; text-transform: uppercase;
    letter-spacing: .6px; padding: 7px 16px; border-bottom: 1px solid #dbe4f0;
}

.pq-table tbody tr td { 
    padding: 12px 16px; border-bottom: 1px solid #f0f4fb; vertical-align: middle;
}
.pq-table tbody tr:hover td { background: #f8fafd; }
.pq-table tbody tr td:first-child { font-weight: 500; }

.trang-icon { color: var(--vin-blue); margin-right: 8px; width: 18px; text-align: center; }

/* Checkbox cell */
.pq-table td.cb-cell { text-align: center; }

/* Switch style checkbox */
.pq-switch { position: relative; display: inline-block; width: 42px; height: 24px; }
.pq-switch input { opacity: 0; width: 0; height: 0; }
.pq-slider {
    position: absolute; cursor: pointer; inset: 0;
    background: #cbd5e1; border-radius: 24px; transition: .3s;
}
.pq-slider:before {
    content: ""; position: absolute;
    height: 18px; width: 18px; left: 3px; bottom: 3px;
    background: white; border-radius: 50%; transition: .3s;
    box-shadow: 0 1px 3px rgba(0,0,0,.2);
}
.pq-switch input:checked + .pq-slider { background: #22c55e; }
.pq-switch input:checked + .pq-slider:before { transform: translateX(18px); }
.pq-switch input:disabled + .pq-slider { background: var(--vin-gold); cursor: not-allowed; }
.pq-switch input:disabled:checked + .pq-slider { background: var(--vin-gold); }

/* Admin badge cell */
.admin-full { color: var(--vin-gold); font-size: 18px; }

/* Nhóm header cards */
.nhom-card {
    border: 2px solid #e2e8f0; border-radius: 10px; padding: 14px 18px;
    display: flex; justify-content: space-between; align-items: center;
    cursor: default; transition: border-color .2s;
}
.nhom-card:hover { border-color: var(--vin-blue); }
.nhom-card .nhom-name { font-weight: 600; color: var(--vin-blue); font-size: 14px; }
.nhom-card .nhom-meta { font-size: 12px; color: #64748b; }
.nhom-card .tk-badge {
    background: #eef4ff; color: var(--vin-blue); border-radius: 20px;
    padding: 3px 12px; font-size: 12px; font-weight: 600; white-space: nowrap;
}
.nhom-card.admin-card { border-color: var(--vin-gold); background: #fffbf0; }
.nhom-card.admin-card .nhom-name { color: #b45309; }

/* Sticky save bar */
.save-bar {
    position: sticky; bottom: 0; z-index: 50;
    background: white; border-top: 2px solid #e2e8f0;
    padding: 14px 24px; display: flex; justify-content: flex-end;
    gap: 12px; margin: 0 -24px; box-shadow: 0 -4px 12px rgba(0,0,0,.06);
}

/* Tab pills */
.tab-pill { 
    background: #f1f5f9; border-radius: 8px; 
    display: inline-flex; padding: 4px; margin-bottom: 20px;
}
.tab-pill .t-btn {
    padding: 8px 20px; border-radius: 6px; border: none; background: none;
    font-size: 13px; font-weight: 500; color: #64748b; cursor: pointer; transition: .2s;
}
.tab-pill .t-btn.active { background: var(--vin-blue); color: white; }

/* Nhóm modal */
.modal-header-vin { background: var(--vin-blue); color: white; }
</style>

<div class="content-body">

    <!-- Tiêu đề -->
    <div class="d-flex justify-content-between align-items-start mb-4">
        <div>
            <div class="pq-title">
                <i class="fas fa-shield-alt"></i> Phân quyền hệ thống
            </div>
            <div class="pq-subtitle">
                Cấu hình nhóm quyền nào được truy cập trang nào trong hệ thống
            </div>
        </div>
        <button class="btn btn-vin-primary" data-bs-toggle="modal" data-bs-target="#modalThemNhom">
            <i class="fas fa-plus me-2"></i>Thêm nhóm mới
        </button>
    </div>

    <!-- Alert -->
    <c:if test="${not empty errorMessage}">
        <div class="alert alert-danger alert-dismissible fade show mb-3">
            <i class="fas fa-exclamation-triangle me-2"></i>${errorMessage}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <c:if test="${not empty successMessage}">
        <div class="alert alert-success alert-dismissible fade show mb-3">
            <i class="fas fa-check-circle me-2"></i>${successMessage}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>

    <!-- Tabs -->
    <div class="tab-pill">
        <button class="t-btn active" onclick="switchTab('tabBang', this)">
            <i class="fas fa-table me-1"></i>Bảng phân quyền
        </button>
        <button class="t-btn" onclick="switchTab('tabNhom', this)">
            <i class="fas fa-users-cog me-1"></i>Danh sách nhóm
        </button>
    </div>

    <!-- ══════ TAB 1: BẢNG PHÂN QUYỀN ══════ -->
    <div id="tabBang">
        <div class="card-vin">
            <div class="card-vin-header">
                <span class="card-vin-title">
                    <i class="fas fa-table me-2"></i>
                    Nhóm × Trang — bật/tắt để cấp/thu quyền truy cập
                </span>
                <small class="text-muted">
                    <i class="fas fa-crown me-1" style="color:var(--vin-gold)"></i>
                    Nhóm <b>Quản trị</b> luôn có tất cả quyền
                </small>
            </div>

            <form method="post" action="${pageContext.request.contextPath}/phan-quyen" id="formPQ">
                <input type="hidden" name="action" value="save">
                <div style="overflow-x:auto;">
                <table class="pq-table">
                    <thead>
                        <tr>
                            <th>Trang / Chức năng</th>
                            <c:forEach var="nhom" items="${danhSachNhom}">
                                <th>
                                    <div>${nhom.tenNhom}</div>
                                    <small style="font-weight:400;opacity:.75;font-size:11px">
                                        ${soTK[nhom.maNhom] != null ? soTK[nhom.maNhom] : 0} tài khoản
                                    </small>
                                </th>
                            </c:forEach>
                        </tr>
                    </thead>
                    <tbody>
                        <%-- Nhóm: Lâm sàng --%>
                        <tr class="section-row">
                            <td colspan="99"><i class="fas fa-heartbeat me-2"></i>Lâm sàng</td>
                        </tr>
                        <c:forEach var="trang" items="${danhSachTrang}">
                            <c:if test="${trang[0] == 'TIEP_NHAN' || trang[0] == 'CHO_KHAM' || trang[0] == 'KHAM_BENH' || trang[0] == 'BENH_NHAN' || trang[0] == 'HEN_KHAM'}">
                                <tr>
                                    <td>
                                        <i class="${trang[2]} trang-icon"></i>${trang[1]}
                                    </td>
                                    <c:forEach var="nhom" items="${danhSachNhom}">
                                        <td class="cb-cell">
                                            <c:choose>
                                                <c:when test="${nhom.maNhom == 1}">
                                                    <i class="fas fa-crown admin-full" title="Quản trị luôn có đầy đủ quyền"></i>
                                                </c:when>
                                                <c:otherwise>
                                                    <c:set var="key" value="${nhom.maNhom}_${trang[0]}"/>
                                                    <label class="pq-switch">
                                                        <input type="checkbox"
                                                               name="cb_${nhom.maNhom}_${trang[0]}"
                                                               ${quyenHienTai.contains(key) ? 'checked' : ''}>
                                                        <span class="pq-slider"></span>
                                                    </label>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                    </c:forEach>
                                </tr>
                            </c:if>
                        </c:forEach>

                        <%-- Nhóm: Cận lâm sàng & Thuốc --%>
                        <tr class="section-row">
                            <td colspan="99"><i class="fas fa-flask me-2"></i>Cận lâm sàng & Thuốc</td>
                        </tr>
                        <c:forEach var="trang" items="${danhSachTrang}">
                            <c:if test="${trang[0] == 'THUOC' || trang[0] == 'CLS' || trang[0] == 'KET_QUA_CLS'}">
                                <tr>
                                    <td><i class="${trang[2]} trang-icon"></i>${trang[1]}</td>
                                    <c:forEach var="nhom" items="${danhSachNhom}">
                                        <td class="cb-cell">
                                            <c:choose>
                                                <c:when test="${nhom.maNhom == 1}">
                                                    <i class="fas fa-crown admin-full"></i>
                                                </c:when>
                                                <c:otherwise>
                                                    <c:set var="key" value="${nhom.maNhom}_${trang[0]}"/>
                                                    <label class="pq-switch">
                                                        <input type="checkbox"
                                                               name="cb_${nhom.maNhom}_${trang[0]}"
                                                               ${quyenHienTai.contains(key) ? 'checked' : ''}>
                                                        <span class="pq-slider"></span>
                                                    </label>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                    </c:forEach>
                                </tr>
                            </c:if>
                        </c:forEach>

                        <%-- Nhóm: Báo cáo --%>
                        <tr class="section-row">
                            <td colspan="99"><i class="fas fa-chart-bar me-2"></i>Báo cáo</td>
                        </tr>
                        <c:forEach var="trang" items="${danhSachTrang}">
                            <c:if test="${trang[0] == 'BAO_CAO'}">
                                <tr>
                                    <td><i class="${trang[2]} trang-icon"></i>${trang[1]}</td>
                                    <c:forEach var="nhom" items="${danhSachNhom}">
                                        <td class="cb-cell">
                                            <c:choose>
                                                <c:when test="${nhom.maNhom == 1}">
                                                    <i class="fas fa-crown admin-full"></i>
                                                </c:when>
                                                <c:otherwise>
                                                    <c:set var="key" value="${nhom.maNhom}_${trang[0]}"/>
                                                    <label class="pq-switch">
                                                        <input type="checkbox"
                                                               name="cb_${nhom.maNhom}_${trang[0]}"
                                                               ${quyenHienTai.contains(key) ? 'checked' : ''}>
                                                        <span class="pq-slider"></span>
                                                    </label>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                    </c:forEach>
                                </tr>
                            </c:if>
                        </c:forEach>

                        <%-- Nhóm: Quản trị --%>
                        <tr class="section-row">
                            <td colspan="99"><i class="fas fa-cogs me-2"></i>Quản trị hệ thống</td>
                        </tr>
                        <c:forEach var="trang" items="${danhSachTrang}">
                            <c:if test="${trang[0] == 'KHOA_PHONG' || trang[0] == 'NHAN_VIEN' || trang[0] == 'TAI_KHOAN'}">
                                <tr>
                                    <td><i class="${trang[2]} trang-icon"></i>${trang[1]}</td>
                                    <c:forEach var="nhom" items="${danhSachNhom}">
                                        <td class="cb-cell">
                                            <c:choose>
                                                <c:when test="${nhom.maNhom == 1}">
                                                    <i class="fas fa-crown admin-full"></i>
                                                </c:when>
                                                <c:otherwise>
                                                    <c:set var="key" value="${nhom.maNhom}_${trang[0]}"/>
                                                    <label class="pq-switch">
                                                        <input type="checkbox"
                                                               name="cb_${nhom.maNhom}_${trang[0]}"
                                                               ${quyenHienTai.contains(key) ? 'checked' : ''}>
                                                        <span class="pq-slider"></span>
                                                    </label>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                    </c:forEach>
                                </tr>
                            </c:if>
                        </c:forEach>
                    </tbody>
                </table>
                </div>

                <!-- Nút lưu dính dưới -->
                <div class="save-bar">
                    <span class="text-muted" style="font-size:13px;align-self:center">
                        <i class="fas fa-info-circle me-1"></i>
                        Thay đổi sẽ có hiệu lực ngay khi nhân viên đăng nhập lại
                    </span>
                    <button type="submit" class="btn btn-vin-primary">
                        <i class="fas fa-save me-2"></i>Lưu phân quyền
                    </button>
                </div>
            </form>
        </div>
    </div>

    <!-- ══════ TAB 2: DANH SÁCH NHÓM ══════ -->
    <div id="tabNhom" style="display:none;">
        <div class="row g-3">
            <c:forEach var="nhom" items="${danhSachNhom}">
                <div class="col-md-6 col-lg-4">
                    <div class="nhom-card ${nhom.maNhom == 1 ? 'admin-card' : ''}">
                        <div>
                            <div class="nhom-name">
                                <c:if test="${nhom.maNhom == 1}">
                                    <i class="fas fa-crown me-1" style="color:var(--vin-gold)"></i>
                                </c:if>
                                ${nhom.tenNhom}
                            </div>
                            <div class="nhom-meta">${nhom.moTa}</div>
                        </div>
                        <div class="d-flex align-items-center gap-2">
                            <span class="tk-badge">
                                <i class="fas fa-users me-1"></i>
                                ${soTK[nhom.maNhom] != null ? soTK[nhom.maNhom] : 0} TK
                            </span>
                            <c:if test="${nhom.maNhom != 1}">
                                <a href="${pageContext.request.contextPath}/phan-quyen?action=delNhom&maNhom=${nhom.maNhom}"
                                   class="btn btn-sm btn-outline-danger"
                                   onclick="return confirm('Xóa nhóm \'${nhom.tenNhom}\'?\nCác tài khoản thuộc nhóm này sẽ mất quyền truy cập!')">
                                    <i class="fas fa-trash"></i>
                                </a>
                            </c:if>
                        </div>
                    </div>
                </div>
            </c:forEach>

            <!-- Card thêm nhóm mới -->
            <div class="col-md-6 col-lg-4">
                <div class="nhom-card" style="border-style:dashed;cursor:pointer;"
                     data-bs-toggle="modal" data-bs-target="#modalThemNhom">
                    <div>
                        <div class="nhom-name" style="color:#94a3b8;">
                            <i class="fas fa-plus-circle me-2"></i>Thêm nhóm mới
                        </div>
                        <div class="nhom-meta">Nhấn để tạo nhóm quyền mới</div>
                    </div>
                </div>
            </div>
        </div>
    </div>

</div><%-- end content-body --%>

<!-- ══ MODAL THÊM NHÓM ══ -->
<div class="modal fade" id="modalThemNhom" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content" style="border-radius:12px;overflow:hidden;">
            <div class="modal-header modal-header-vin">
                <h5 class="modal-title fw-600">
                    <i class="fas fa-plus-circle me-2"></i>Thêm nhóm quyền mới
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <form method="post" action="${pageContext.request.contextPath}/phan-quyen">
                <input type="hidden" name="action" value="addNhom">
                <div class="modal-body p-4">
                    <div class="mb-3">
                        <label class="form-label fw-500">
                            Tên nhóm <span class="text-danger">*</span>
                        </label>
                        <input type="text" name="tenNhom" class="form-control"
                               placeholder="VD: Điều dưỡng, Kỹ thuật viên..." required autofocus>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-500">Mô tả</label>
                        <textarea name="moTa" class="form-control" rows="2"
                                  placeholder="Nhóm này phụ trách..."></textarea>
                    </div>
                    <div class="alert" style="background:#eef4ff;border-left:3px solid var(--vin-blue);font-size:13px;">
                        <i class="fas fa-info-circle me-2" style="color:var(--vin-blue)"></i>
                        Sau khi tạo nhóm, hãy vào <b>Bảng phân quyền</b> để bật các trang cho nhóm này.
                    </div>
                </div>
                <div class="modal-footer border-0 pt-0">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Hủy</button>
                    <button type="submit" class="btn btn-vin-primary">
                        <i class="fas fa-save me-2"></i>Tạo nhóm
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
function switchTab(id, btn) {
    document.getElementById('tabBang').style.display = 'none';
    document.getElementById('tabNhom').style.display = 'none';
    document.getElementById(id).style.display = 'block';
    document.querySelectorAll('.t-btn').forEach(b => b.classList.remove('active'));
    btn.classList.add('active');
}
</script>
