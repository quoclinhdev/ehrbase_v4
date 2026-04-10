<%@ page pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<%@ include file="header.jsp" %>

<style>
    @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=JetBrains+Mono:wght@400;500&display=swap');

    .xem-page { font-family: 'Plus Jakarta Sans', sans-serif; }
    .xem-wrap { max-width: 900px; margin: 0 auto; padding: 0 4px; }

    /* ===== BREADCRUMB ===== */
    .breadcrumb-bar {
        display: flex; align-items: center; gap: 8px;
        margin-bottom: 18px; font-size: 0.8rem; color: #9ca3af;
    }
    .breadcrumb-bar a { color: #9ca3af; text-decoration: none; transition: color 0.15s; }
    .breadcrumb-bar a:hover { color: #0a4f8a; }
    .breadcrumb-bar .sep { color: #d1d5db; }
    .breadcrumb-bar .cur { color: #374151; font-weight: 600; }

    /* ===== STATUS BANNER ===== */
    .status-banner {
        border-radius: 14px; padding: 18px 22px;
        display: flex; align-items: center; gap: 16px;
        margin-bottom: 20px;
        position: relative; overflow: hidden;
    }
    .status-banner.approved {
        background: linear-gradient(135deg, #ecfdf5, #d1fae5);
        border: 1px solid #6ee7b7;
    }
    .status-banner.pending {
        background: linear-gradient(135deg, #fffbeb, #fef3c7);
        border: 1px solid #fcd34d;
    }
    .status-banner.no-result {
        background: linear-gradient(135deg, #f8fafc, #f1f5f9);
        border: 1px solid #e2e8f0;
    }
    .status-banner::after {
        content: '';
        position: absolute; right: -20px; top: -20px;
        width: 100px; height: 100px;
        border-radius: 50%;
        background: rgba(255,255,255,0.4);
    }
    .sb-icon-wrap {
        width: 48px; height: 48px; border-radius: 14px;
        display: flex; align-items: center; justify-content: center;
        font-size: 1.4rem; flex-shrink: 0;
        position: relative; z-index: 1;
    }
    .approved  .sb-icon-wrap { background: #bbf7d0; }
    .pending   .sb-icon-wrap { background: #fde68a; }
    .no-result .sb-icon-wrap { background: #e2e8f0; }
    .sb-text { position: relative; z-index: 1; }
    .sb-main { font-weight: 800; font-size: 1rem; }
    .approved  .sb-main { color: #065f46; }
    .pending   .sb-main { color: #92400e; }
    .no-result .sb-main { color: #374151; }
    .sb-sub { font-size: 0.8rem; color: #6b7280; margin-top: 3px; }
    .sb-actions { margin-left: auto; position: relative; z-index: 1; }

    /* ===== SECTION CARDS ===== */
    .sec-card {
        background: white;
        border-radius: 14px;
        box-shadow: 0 1px 3px rgba(0,0,0,0.06), 0 4px 16px rgba(0,0,0,0.03);
        margin-bottom: 16px;
        overflow: hidden;
    }
    .sec-head {
        padding: 14px 22px;
        border-bottom: 1px solid #f3f4f6;
        display: flex; align-items: center; gap: 10px;
    }
    .sec-head-icon {
        width: 30px; height: 30px; border-radius: 8px;
        display: flex; align-items: center; justify-content: center;
        font-size: 0.85rem; flex-shrink: 0;
    }
    .sec-head-icon.blue   { background: #eff6ff; color: #2563eb; }
    .sec-head-icon.teal   { background: #f0fdfa; color: #0d9488; }
    .sec-head-icon.amber  { background: #fffbeb; color: #d97706; }
    .sec-head-icon.purple { background: #f5f3ff; color: #7c3aed; }
    .sec-head h3 { font-size: 0.88rem; font-weight: 700; color: #111827; margin: 0; }
    .sec-body { padding: 20px 22px; }

    /* ===== INFO GRID ===== */
    .ig { display: grid; grid-template-columns: repeat(3, 1fr); gap: 18px; }
    @media (max-width: 640px) { .ig { grid-template-columns: repeat(2, 1fr); } }
    .ig-item .ig-lbl {
        font-size: 0.7rem; font-weight: 700; color: #9ca3af;
        text-transform: uppercase; letter-spacing: 0.07em; margin-bottom: 5px;
    }
    .ig-item .ig-val { font-size: 0.9rem; font-weight: 600; color: #111827; }
    .ig-item .ig-val.mono {
        font-family: 'JetBrains Mono', monospace;
        font-size: 0.82rem; color: #6366f1;
    }
    .ig-item .ig-val.green { color: #059669; }
    .ig-item .ig-val.link { color: #2563eb; text-decoration: none; }
    .ig-item .ig-val.link:hover { text-decoration: underline; }

    /* ===== PERFORMER ROW ===== */
    .performer-row {
        display: flex; gap: 20px; flex-wrap: wrap;
        padding: 14px 0; border-bottom: 1px solid #f3f4f6;
        margin-bottom: 16px;
    }
    .performer-chip {
        display: flex; align-items: center; gap: 9px;
    }
    .p-avatar {
        width: 36px; height: 36px; border-radius: 10px;
        display: flex; align-items: center; justify-content: center;
        font-size: 0.75rem; font-weight: 700; flex-shrink: 0;
    }
    .p-avatar.ktv  { background: #eff6ff; color: #2563eb; }
    .p-avatar.bsdc { background: #f0fdf4; color: #059669; }
    .p-info .p-role { font-size: 0.68rem; font-weight: 700; color: #9ca3af; text-transform: uppercase; letter-spacing: 0.06em; }
    .p-info .p-name { font-size: 0.88rem; font-weight: 700; color: #111827; margin-top: 1px; }
    .p-info .p-pending { font-size: 0.85rem; color: #d1d5db; font-style: italic; }

    /* ===== RESULT BLOCKS ===== */
    .result-block {
        border-radius: 10px; padding: 16px 18px; margin-bottom: 12px;
        border: 1px solid transparent;
    }
    .result-block.data-block {
        background: #f8fafc; border-color: #e5e7eb;
    }
    .result-block.concl-block {
        background: #fffbeb; border-color: #fde68a;
    }
    .rb-header {
        display: flex; align-items: center; gap: 8px; margin-bottom: 10px;
    }
    .rb-dot { width: 8px; height: 8px; border-radius: 50%; flex-shrink: 0; }
    .data-block .rb-dot { background: #94a3b8; }
    .concl-block .rb-dot { background: #f59e0b; }
    .rb-label {
        font-size: 0.7rem; font-weight: 800; letter-spacing: 0.09em;
        text-transform: uppercase;
    }
    .data-block .rb-label { color: #64748b; }
    .concl-block .rb-label { color: #92400e; }
    .rb-content {
        font-size: 0.88rem; line-height: 1.75; color: #1e293b;
        white-space: pre-wrap;
        font-family: 'JetBrains Mono', monospace;
    }
    .concl-block .rb-content { font-family: 'Plus Jakarta Sans', sans-serif; font-size: 0.92rem; }
    .rb-empty { color: #cbd5e1; font-style: italic; font-family: 'Plus Jakarta Sans', sans-serif; }

    /* ===== IMAGE VIEWER ===== */
    .img-section { margin-top: 14px; }
    .img-label {
        display: flex; align-items: center; gap: 7px;
        font-size: 0.7rem; font-weight: 800; color: #9ca3af;
        text-transform: uppercase; letter-spacing: 0.08em;
        margin-bottom: 10px;
    }
    .img-label::before, .img-label::after {
        content: ''; flex: 1; height: 1px; background: #f3f4f6;
    }
    .result-img {
        display: block; max-width: 100%; max-height: 460px;
        border-radius: 12px; margin: 0 auto;
        box-shadow: 0 4px 24px rgba(0,0,0,0.12);
        cursor: zoom-in; transition: transform 0.2s, box-shadow 0.2s;
    }
    .result-img:hover { transform: scale(1.01); box-shadow: 0 8px 32px rgba(0,0,0,0.18); }
    .img-hint { text-align: center; font-size: 0.73rem; color: #cbd5e1; margin-top: 8px; }

    /* ===== APPROVE FORM ===== */
    .approve-card {
        background: white;
        border-radius: 14px;
        border: 2px dashed #fcd34d;
        padding: 22px;
        margin-bottom: 16px;
    }
    .approve-header {
        display: flex; align-items: center; gap: 10px; margin-bottom: 16px;
    }
    .approve-icon {
        width: 36px; height: 36px; background: #fef3c7;
        border-radius: 10px; display: flex; align-items: center;
        justify-content: center; font-size: 1rem;
    }
    .approve-title { font-size: 0.92rem; font-weight: 700; color: #92400e; }
    .approve-sub   { font-size: 0.78rem; color: #9ca3af; margin-top: 2px; }
    .approve-textarea {
        width: 100%; padding: 11px 14px;
        border: 1.5px solid #e5e7eb; border-radius: 10px;
        font-size: 0.9rem; font-family: 'Plus Jakarta Sans', sans-serif;
        resize: vertical; min-height: 80px; outline: none;
        background: #fafafa; transition: border-color 0.2s, box-shadow 0.2s;
        color: #374151;
    }
    .approve-textarea:focus {
        border-color: #0a4f8a;
        box-shadow: 0 0 0 3px rgba(10,79,138,0.08);
        background: white;
    }
    .approve-lbl { font-size: 0.8rem; font-weight: 600; color: #374151; margin-bottom: 7px; display: block; }

    /* ===== ACTION BAR ===== */
    .action-bar {
        display: flex; gap: 10px; flex-wrap: wrap;
        padding: 16px 0 4px;
    }
    .btn-x {
        display: inline-flex; align-items: center; gap: 7px;
        padding: 9px 20px; border: none; border-radius: 10px;
        font-size: 0.88rem; font-weight: 700; cursor: pointer;
        text-decoration: none; transition: all 0.18s;
        font-family: 'Plus Jakarta Sans', sans-serif;
    }
    .btn-x-approve {
        background: linear-gradient(135deg, #0a4f8a, #1d4ed8);
        color: white;
        box-shadow: 0 2px 8px rgba(10,79,138,0.25);
    }
    .btn-x-approve:hover { color: white; transform: translateY(-1px); box-shadow: 0 4px 16px rgba(10,79,138,0.3); }
    .btn-x-edit {
        background: #fffbeb; color: #92400e;
        border: 1.5px solid #fde68a;
    }
    .btn-x-edit:hover { background: #fef3c7; color: #78350f; }
    .btn-x-record {
        background: #eff6ff; color: #1d4ed8;
        border: 1.5px solid #dbeafe;
    }
    .btn-x-record:hover { background: #dbeafe; color: #1e40af; }
    .btn-x-back {
        background: #f8fafc; color: #64748b;
        border: 1.5px solid #e2e8f0;
    }
    .btn-x-back:hover { background: #f1f5f9; color: #374151; }
    .btn-x-print {
        background: #f8fafc; color: #64748b;
        border: 1.5px solid #e2e8f0;
    }
    .btn-x-print:hover { background: #f1f5f9; color: #374151; }
    .ms-auto { margin-left: auto; }

    /* ===== EMPTY ===== */
    .empty-result {
        text-align: center; padding: 60px 20px;
    }
    .empty-result .er-icon {
        width: 68px; height: 68px; background: #f1f5f9;
        border-radius: 18px; display: flex; align-items: center;
        justify-content: center; font-size: 1.7rem;
        margin: 0 auto 14px;
    }
    .empty-result h3 { font-size: 0.95rem; font-weight: 700; color: #374151; margin: 0 0 6px; }
    .empty-result p  { font-size: 0.82rem; color: #9ca3af; margin: 0 0 20px; }

    /* ===== MODAL ===== */
    .modal-overlay {
        display: none; position: fixed; inset: 0;
        background: rgba(0,0,0,0.88); z-index: 9999;
        align-items: center; justify-content: center;
        backdrop-filter: blur(4px);
    }
    .modal-overlay.open { display: flex; }
    .modal-overlay img { max-width: 92vw; max-height: 90vh; border-radius: 12px; box-shadow: 0 20px 60px rgba(0,0,0,0.5); }
    .modal-close {
        position: fixed; top: 18px; right: 22px;
        width: 38px; height: 38px;
        background: rgba(255,255,255,0.12); border: 1px solid rgba(255,255,255,0.2);
        border-radius: 50%; color: white; font-size: 1.1rem;
        cursor: pointer; display: flex; align-items: center; justify-content: center;
        transition: background 0.2s;
    }
    .modal-close:hover { background: rgba(255,255,255,0.22); }

    @media print {
        .sidebar, .action-bar, .approve-card, .no-print,
        .breadcrumb-bar, .modal-overlay { display: none !important; }
        body { background: white; }
        .sec-card { box-shadow: none; border: 1px solid #e5e7eb; }
    }
</style>

            <div class="xem-page">
            <div class="xem-wrap">

                <%-- Breadcrumb --%>
                <div class="breadcrumb-bar">
                    <a href="KetQuaCLSServlet"><i class="fas fa-flask me-1"></i>Kết quả CLS</a>
                    <span class="sep">/</span>
                    <span class="cur">Chi tiết kết quả</span>
                    <div style="margin-left:auto;display:flex;gap:8px" class="no-print">
                        <a href="javascript:window.print()" style="color:#9ca3af;text-decoration:none;font-size:0.8rem">
                            <i class="fas fa-print me-1"></i>In
                        </a>
                    </div>
                </div>

                <%-- Không tìm thấy --%>
                <c:if test="${empty chiTiet}">
                    <div class="sec-card">
                        <div class="sec-body" style="text-align:center;padding:56px 20px">
                            <div style="font-size:2.5rem;margin-bottom:12px">🔍</div>
                            <p style="color:#9ca3af;font-size:0.95rem;margin:0 0 18px">Không tìm thấy thông tin yêu cầu CLS.</p>
                            <a href="KetQuaCLSServlet" class="btn-x btn-x-back">← Quay lại danh sách</a>
                        </div>
                    </div>
                </c:if>

                <c:if test="${not empty chiTiet}">

                    <%-- Status banner --%>
                    <c:choose>
                        <c:when test="${not empty ketQua and not empty ketQua.tenBacSiDoc}">
                            <div class="status-banner approved">
                                <div class="sb-icon-wrap">✅</div>
                                <div class="sb-text">
                                    <div class="sb-main">Đã được bác sĩ ký duyệt</div>
                                    <div class="sb-sub">BS. ${ketQua.tenBacSiDoc} · ${ketQua.ngayThucHien}</div>
                                </div>
                            </div>
                        </c:when>
                        <c:when test="${not empty ketQua}">
                            <div class="status-banner pending">
                                <div class="sb-icon-wrap">⏳</div>
                                <div class="sb-text">
                                    <div class="sb-main">Chờ bác sĩ ký duyệt</div>
                                    <div class="sb-sub">Kết quả đã nhập – bác sĩ chưa xem xét</div>
                                </div>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="status-banner no-result">
                                <div class="sb-icon-wrap">📋</div>
                                <div class="sb-text">
                                    <div class="sb-main">Chưa có kết quả</div>
                                    <div class="sb-sub">Kỹ thuật viên chưa nhập kết quả cho yêu cầu này</div>
                                </div>
                                <div class="sb-actions">
                                    <a href="KetQuaCLSServlet?action=nhap&id=${chiTiet.maChiTietYeuCau}"
                                       class="btn-x btn-x-approve">
                                        <i class="fas fa-pen"></i> Nhập kết quả ngay
                                    </a>
                                </div>
                            </div>
                        </c:otherwise>
                    </c:choose>

                    <%-- Thông tin yêu cầu --%>
                    <div class="sec-card">
                        <div class="sec-head">
                            <div class="sec-head-icon blue"><i class="fas fa-id-card"></i></div>
                            <h3>Thông tin yêu cầu CLS</h3>
                        </div>
                        <div class="sec-body">
                            <div class="ig">
                                <div class="ig-item">
                                    <div class="ig-lbl">Bệnh nhân</div>
                                    <div class="ig-val">${chiTiet.hoTenBN}</div>
                                </div>
                                <div class="ig-item">
                                    <div class="ig-lbl">Mã bệnh nhân</div>
                                    <div class="ig-val mono">BN#${chiTiet.maBenhNhan}</div>
                                </div>
                                <div class="ig-item">
                                    <div class="ig-lbl">Dịch vụ CLS</div>
                                    <div class="ig-val green">${chiTiet.tenDichVu}</div>
                                </div>
                                <div class="ig-item">
                                    <div class="ig-lbl">Loại dịch vụ</div>
                                    <div class="ig-val">${not empty chiTiet.loaiDichVu ? chiTiet.loaiDichVu : '—'}</div>
                                </div>
                                <div class="ig-item">
                                    <div class="ig-lbl">Ngày yêu cầu</div>
                                    <div class="ig-val">${chiTiet.ngayYeuCau}</div>
                                </div>
                                <div class="ig-item">
                                    <div class="ig-lbl">Phiếu khám</div>
                                    <div class="ig-val">
                                        <a href="XemPhieuKhamServlet?maPhieuKham=${chiTiet.maPhieuKham}"
                                           class="ig-val link">
                                            <i class="fas fa-external-link-alt" style="font-size:0.7rem;margin-right:4px"></i>#${chiTiet.maPhieuKham}
                                        </a>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <%-- Kết quả --%>
                    <c:if test="${not empty ketQua}">
                        <div class="sec-card">
                            <div class="sec-head">
                                <div class="sec-head-icon teal"><i class="fas fa-microscope"></i></div>
                                <h3>Kết quả thực hiện</h3>
                            </div>
                            <div class="sec-body">

                                <%-- Người thực hiện --%>
                                <div class="performer-row">
                                    <div class="performer-chip">
                                        <div class="p-avatar ktv"><i class="fas fa-user-cog"></i></div>
                                        <div class="p-info">
                                            <div class="p-role">Kỹ thuật viên</div>
                                            <c:choose>
                                                <c:when test="${not empty ketQua.tenKyThuatVien}">
                                                    <div class="p-name">${ketQua.tenKyThuatVien}</div>
                                                </c:when>
                                                <c:otherwise>
                                                    <div class="p-pending">Chưa ghi nhận</div>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                    </div>
                                    <div class="performer-chip">
                                        <div class="p-avatar bsdc"><i class="fas fa-user-md"></i></div>
                                        <div class="p-info">
                                            <div class="p-role">Bác sĩ duyệt</div>
                                            <c:choose>
                                                <c:when test="${not empty ketQua.tenBacSiDoc}">
                                                    <div class="p-name" style="color:#059669">BS. ${ketQua.tenBacSiDoc}</div>
                                                </c:when>
                                                <c:otherwise>
                                                    <div class="p-pending">Chưa duyệt</div>
                                                </c:otherwise>
                                            </c:choose>
                                        </div>
                                    </div>
                                    <div style="margin-left:auto;font-family:'JetBrains Mono',monospace;font-size:0.75rem;color:#9ca3af;align-self:center">
                                        ${ketQua.ngayThucHien}
                                    </div>
                                </div>

                                <%-- Mô tả kết quả --%>
                                <div class="result-block data-block">
                                    <div class="rb-header">
                                        <div class="rb-dot"></div>
                                        <span class="rb-label">Mô tả kết quả</span>
                                    </div>
                                    <div class="rb-content">
                                        <c:choose>
                                            <c:when test="${not empty ketQua.ketQuaMoTa}">${ketQua.ketQuaMoTa}</c:when>
                                            <c:otherwise><span class="rb-empty">Chưa có mô tả</span></c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>

                                <%-- Kết luận --%>
                                <div class="result-block concl-block">
                                    <div class="rb-header">
                                        <div class="rb-dot"></div>
                                        <span class="rb-label">Kết luận</span>
                                    </div>
                                    <div class="rb-content">
                                        <c:choose>
                                            <c:when test="${not empty ketQua.ketLuan}">${ketQua.ketLuan}</c:when>
                                            <c:otherwise><span class="rb-empty">Chưa có kết luận</span></c:otherwise>
                                        </c:choose>
                                    </div>
                                </div>

                                <%-- Ảnh --%>
                                <c:if test="${ketQua.coAnh}">
                                    <div class="img-section">
                                        <div class="img-label">Hình ảnh đính kèm</div>
                                        <img class="result-img"
                                             src="KetQuaCLSServlet?action=anh&id=${ketQua.maKetQua}"
                                             alt="Ảnh kết quả CLS"
                                             onclick="openModal(this.src)">
                                        <div class="img-hint">
                                            <i class="fas fa-search-plus me-1"></i>Nhấn vào ảnh để phóng to
                                        </div>
                                    </div>
                                </c:if>

                            </div>
                        </div>

                        <%-- Form duyệt --%>
                        <c:if test="${empty ketQua.tenBacSiDoc}">
                            <div class="approve-card no-print">
                                <div class="approve-header">
                                    <div class="approve-icon">⚠️</div>
                                    <div>
                                        <div class="approve-title">Bác sĩ ký duyệt kết quả</div>
                                        <div class="approve-sub">Xem xét kết quả và xác nhận hoặc bổ sung kết luận</div>
                                    </div>
                                </div>
                                <form method="post" action="KetQuaCLSServlet">
                                    <input type="hidden" name="action" value="duyet">
                                    <input type="hidden" name="maKetQua" value="${ketQua.maKetQua}">
                                    <input type="hidden" name="maChiTietYeuCau" value="${chiTiet.maChiTietYeuCau}">
                                    <label class="approve-lbl">Kết luận bổ sung của bác sĩ (tùy chọn)</label>
                                    <textarea name="ketLuanBacSi" class="approve-textarea"
                                              placeholder="Xác nhận kết quả hoặc thêm nhận xét của bác sĩ...">${ketQua.ketLuan}</textarea>
                                    <div style="display:flex;justify-content:flex-end;margin-top:12px">
                                        <button type="submit" class="btn-x btn-x-approve">
                                            <i class="fas fa-signature"></i> Ký duyệt kết quả
                                        </button>
                                    </div>
                                </form>
                            </div>
                        </c:if>

                    </c:if><%-- end not empty ketQua --%>

                    <%-- Action bar --%>
                    <div class="action-bar no-print">
                        <a href="KetQuaCLSServlet?action=nhap&id=${chiTiet.maChiTietYeuCau}" class="btn-x btn-x-edit">
                            <i class="fas fa-pen"></i> Sửa kết quả
                        </a>
                        <a href="XemPhieuKhamServlet?maPhieuKham=${chiTiet.maPhieuKham}" class="btn-x btn-x-record">
                            <i class="fas fa-file-medical"></i> Xem phiếu khám
                        </a>
                        <a href="KetQuaCLSServlet" class="btn-x btn-x-back ms-auto">
                            <i class="fas fa-arrow-left"></i> Danh sách CLS
                        </a>
                    </div>

                </c:if>

            </div><%-- end xem-wrap --%>
            </div><%-- end xem-page --%>

        </div><%-- đóng content-body --%>
    </div><%-- đóng main-wrapper --%>

<%-- Modal zoom ảnh --%>
<div class="modal-overlay" id="modalOverlay" onclick="closeModal()">
    <button class="modal-close" onclick="closeModal()"><i class="fas fa-times"></i></button>
    <img id="modalImg" src="" alt="Ảnh phóng to">
</div>

<script>
    function openModal(src) {
        document.getElementById('modalImg').src = src;
        document.getElementById('modalOverlay').classList.add('open');
        document.body.style.overflow = 'hidden';
    }
    function closeModal() {
        document.getElementById('modalOverlay').classList.remove('open');
        document.body.style.overflow = '';
    }
    document.addEventListener('keydown', e => { if (e.key === 'Escape') closeModal(); });
</script>

</body>
</html>
