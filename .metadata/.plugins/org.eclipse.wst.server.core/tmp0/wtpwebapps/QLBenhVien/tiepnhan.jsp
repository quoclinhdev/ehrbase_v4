<%@ page pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%
    if (session.getAttribute("hoTen") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<%@ include file="header.jsp" %>

<style>
    @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=JetBrains+Mono:wght@400;500&display=swap');

    .tp-page { font-family: 'Plus Jakarta Sans', sans-serif; }

    /* ===== HERO ===== */
    .tp-hero {
        background: linear-gradient(135deg, #0a3d62 0%, #0a4f8a 60%, #1e6fa8 100%);
        border-radius: 16px; padding: 22px 28px; margin-bottom: 20px;
        display: flex; align-items: center; justify-content: space-between;
        position: relative; overflow: hidden;
    }
    .tp-hero::before { content:''; position:absolute; top:-50px; right:-30px; width:180px; height:180px; background:rgba(255,255,255,0.05); border-radius:50%; }
    .tp-hero::after  { content:''; position:absolute; bottom:-60px; right:120px; width:220px; height:220px; background:rgba(255,255,255,0.03); border-radius:50%; }
    .tp-hero-left { position:relative; z-index:1; }
    .tp-hero-badge { display:inline-flex; align-items:center; gap:5px; background:rgba(255,255,255,0.14); color:#bae6fd; font-size:0.7rem; font-weight:700; text-transform:uppercase; letter-spacing:0.1em; padding:4px 11px; border-radius:20px; margin-bottom:7px; }
    .tp-hero h1 { color:white; font-size:1.45rem; font-weight:800; margin:0 0 4px; }
    .tp-hero p  { color:rgba(255,255,255,0.55); font-size:0.82rem; margin:0; }
    .tp-hero-right { position:relative; z-index:1; display:flex; gap:9px; flex-shrink:0; }

    /* ===== STAT MINI CARDS ===== */
    .stat-row { display:grid; grid-template-columns:repeat(4,1fr); gap:12px; margin-bottom:18px; }
    .smc { background:white; border-radius:12px; padding:14px 16px; box-shadow:0 1px 3px rgba(0,0,0,0.06),0 4px 12px rgba(0,0,0,0.03); display:flex; align-items:center; gap:12px; transition:transform 0.15s; }
    .smc:hover { transform:translateY(-2px); }
    .smc-ico { width:40px; height:40px; border-radius:10px; display:flex; align-items:center; justify-content:center; font-size:0.95rem; flex-shrink:0; }
    .smc-ico.blue   { background:#eff6ff; color:#2563eb; }
    .smc-ico.amber  { background:#fffbeb; color:#d97706; }
    .smc-ico.green  { background:#f0fdf4; color:#059669; }
    .smc-ico.purple { background:#f5f3ff; color:#7c3aed; }
    .smc-num { font-size:1.5rem; font-weight:800; color:#111827; line-height:1; font-family:'JetBrains Mono',monospace; }
    .smc-lbl { font-size:0.7rem; color:#9ca3af; font-weight:600; text-transform:uppercase; letter-spacing:0.05em; margin-top:2px; }

    /* ===== SEARCH BAR ===== */
    .search-panel { background:white; border-radius:12px; padding:16px 20px; box-shadow:0 1px 3px rgba(0,0,0,0.06); margin-bottom:16px; }
    .search-inner { display:flex; gap:10px; flex-wrap:wrap; align-items:flex-end; }
    .search-field { flex:1; min-width:240px; position:relative; }
    .search-field input {
        width:100%; padding:10px 14px 10px 40px; border:1.5px solid #e5e7eb; border-radius:10px;
        font-size:0.9rem; font-family:'Plus Jakarta Sans',sans-serif; background:#fafafa; outline:none;
        transition:border-color 0.2s,background 0.2s; color:#374151;
    }
    .search-field input:focus { border-color:#0a4f8a; background:white; box-shadow:0 0 0 3px rgba(10,79,138,0.08); }
    .search-field .sf-ico { position:absolute; left:13px; top:50%; transform:translateY(-50%); color:#9ca3af; font-size:0.82rem; }
    .search-field label { display:block; font-size:0.7rem; font-weight:700; color:#9ca3af; text-transform:uppercase; letter-spacing:0.07em; margin-bottom:5px; }

    .btn-search { padding:10px 22px; background:#0a4f8a; color:white; border:none; border-radius:10px; font-size:0.88rem; font-weight:700; cursor:pointer; font-family:'Plus Jakarta Sans',sans-serif; transition:all 0.18s; display:inline-flex; align-items:center; gap:7px; }
    .btn-search:hover { background:#093e6e; }
    .btn-new { padding:10px 20px; background:linear-gradient(135deg,#d97706,#f59e0b); color:white; border:none; border-radius:10px; font-size:0.88rem; font-weight:700; cursor:pointer; font-family:'Plus Jakarta Sans',sans-serif; transition:all 0.18s; display:inline-flex; align-items:center; gap:7px; box-shadow:0 2px 8px rgba(217,119,6,0.3); }
    .btn-new:hover { background:linear-gradient(135deg,#b45309,#d97706); }
    .btn-ds-hen { padding:10px 18px; background:#f3f4f6; color:#374151; border:1.5px solid #e5e7eb; border-radius:10px; font-size:0.88rem; font-weight:600; cursor:pointer; font-family:'Plus Jakarta Sans',sans-serif; transition:all 0.18s; display:inline-flex; align-items:center; gap:7px; text-decoration:none; }
    .btn-ds-hen:hover { background:#e5e7eb; color:#111827; }

    /* ===== TABLE CARD ===== */
    .tbl-card { background:white; border-radius:14px; box-shadow:0 1px 3px rgba(0,0,0,0.06),0 4px 16px rgba(0,0,0,0.03); overflow:hidden; margin-bottom:16px; }
    .tbl-head { padding:14px 20px; border-bottom:1px solid #f3f4f6; display:flex; justify-content:space-between; align-items:center; }
    .tbl-head h2 { font-size:0.9rem; font-weight:800; color:#111827; margin:0; display:flex; align-items:center; gap:8px; }
    .tbl-ico { width:26px; height:26px; border-radius:7px; display:flex; align-items:center; justify-content:center; font-size:0.75rem; }
    .tbl-ico.amber { background:#fffbeb; color:#d97706; }
    .tbl-ico.blue  { background:#eff6ff; color:#2563eb; }
    .count-pill { background:#f3f4f6; color:#6b7280; padding:3px 10px; border-radius:20px; font-size:0.72rem; font-weight:700; font-family:'JetBrains Mono',monospace; }

    .tp-tbl { width:100%; border-collapse:collapse; }
    .tp-tbl thead tr { background:#f8fafc; }
    .tp-tbl th { padding:10px 14px; text-align:left; font-size:0.68rem; font-weight:700; color:#9ca3af; text-transform:uppercase; letter-spacing:0.07em; border-bottom:1px solid #e5e7eb; white-space:nowrap; }
    .tp-tbl td { padding:12px 14px; border-bottom:1px solid #f3f4f6; vertical-align:middle; }
    .tp-tbl tr:last-child td { border-bottom:none; }
    .tp-tbl tbody tr { transition:background 0.1s; }
    .tp-tbl tbody tr:hover td { background:#f8faff; }

    /* patient cells */
    .av { width:36px; height:36px; border-radius:10px; background:#eff6ff; color:#0a4f8a; display:flex; align-items:center; justify-content:center; font-weight:800; font-size:0.9rem; flex-shrink:0; }
    .pt-name { font-weight:700; color:#111827; font-size:0.88rem; }
    .pt-meta { font-size:0.72rem; color:#9ca3af; margin-top:2px; }
    .pt-id { font-family:'JetBrains Mono',monospace; font-size:0.72rem; background:#f5f3ff; color:#6d28d9; padding:2px 7px; border-radius:6px; font-weight:600; }
    .time-num { font-family:'JetBrains Mono',monospace; font-size:1.05rem; font-weight:700; color:#0a4f8a; }
    .dept-name { font-weight:700; color:#0a4f8a; font-size:0.85rem; }
    .dept-doc  { font-size:0.72rem; color:#9ca3af; margin-top:1px; font-style:italic; }
    .qr-img { width:38px; height:38px; border-radius:7px; border:1px solid #e5e7eb; cursor:zoom-in; transition:transform 0.15s; }
    .qr-img:hover { transform:scale(1.3); }

    /* badges */
    .bdg { display:inline-flex; align-items:center; gap:4px; padding:4px 10px; border-radius:20px; font-size:0.71rem; font-weight:700; white-space:nowrap; }
    .bdg::before { content:''; width:5px; height:5px; border-radius:50%; flex-shrink:0; }
    .bdg-new   { background:#ecfdf5; color:#065f46; } .bdg-new::before   { background:#10b981; }
    .bdg-pend  { background:#fffbeb; color:#92400e; } .bdg-pend::before  { background:#f59e0b; }
    .bdg-done  { background:#eff6ff; color:#1e40af; } .bdg-done::before  { background:#3b82f6; }

    /* action buttons */
    .act-cell { display:flex; gap:5px; align-items:center; }
    .ibt { width:30px; height:30px; border:none; border-radius:8px; display:flex; align-items:center; justify-content:center; font-size:0.78rem; cursor:pointer; transition:all 0.15s; text-decoration:none; }
    .ibt-recv  { background:#0a4f8a; color:white; box-shadow:0 2px 6px rgba(10,79,138,0.25); }
    .ibt-recv:hover  { background:#093e6e; color:white; }
    .ibt-view  { background:#eff6ff; color:#2563eb; }
    .ibt-view:hover  { background:#dbeafe; color:#1e40af; }
    .ibt-edit  { background:#fffbeb; color:#d97706; }
    .ibt-edit:hover  { background:#fef3c7; color:#92400e; }
    .ibt-del   { background:#fef2f2; color:#dc2626; }
    .ibt-del:hover   { background:#fee2e2; color:#991b1b; }
    .ibt-cal   { background:linear-gradient(135deg,#d97706,#f59e0b); color:white; box-shadow:0 2px 6px rgba(217,119,6,0.25); }
    .ibt-cal:hover   { background:linear-gradient(135deg,#b45309,#d97706); color:white; }
    .ibt-cancel { background:#fef2f2; color:#dc2626; }
    .ibt-cancel:hover { background:#fee2e2; color:#991b1b; }

    /* ===== EMPTY ===== */
    .empty-box { text-align:center; padding:60px 20px; }
    .empty-ico { width:64px; height:64px; background:#f1f5f9; border-radius:16px; display:flex; align-items:center; justify-content:center; font-size:1.7rem; margin:0 auto 14px; }
    .empty-box h3 { font-size:0.95rem; font-weight:700; color:#374151; margin:0 0 5px; }
    .empty-box p  { font-size:0.82rem; color:#9ca3af; margin:0; }

    /* ===== MODAL OVERRIDES ===== */
    .modal-content { border:none; border-radius:16px; overflow:hidden; }
    .modal-hdr-blue { background:linear-gradient(135deg,#0a3d62,#0a4f8a); color:white; padding:18px 24px; border:none; }
    .modal-hdr-blue .modal-title { font-weight:800; font-size:1rem; }
    .modal-hdr-amber { background:linear-gradient(135deg,#d97706,#f59e0b); color:white; padding:18px 24px; border:none; }
    .modal-hdr-amber .modal-title { font-weight:800; font-size:1rem; color:white; }
    .modal-body-bg { background:#f8fafc; }
    .modal-section { background:white; border-radius:12px; padding:20px; margin-bottom:14px; box-shadow:0 1px 3px rgba(0,0,0,0.04); }
    .modal-section-title { font-size:0.75rem; font-weight:800; color:#9ca3af; text-transform:uppercase; letter-spacing:0.08em; margin-bottom:14px; padding-bottom:10px; border-bottom:1px solid #f3f4f6; display:flex; align-items:center; gap:7px; }
    .modal-section-title .ms-ico { width:22px; height:22px; border-radius:6px; display:flex; align-items:center; justify-content:center; font-size:0.72rem; }
    .ms-ico.blue { background:#eff6ff; color:#2563eb; }
    .ms-ico.green { background:#f0fdf4; color:#059669; }
    .ms-ico.purple { background:#f5f3ff; color:#7c3aed; }

    .fl { display:flex; flex-direction:column; gap:4px; }
    .fl label { font-size:0.78rem; font-weight:700; color:#6b7280; }
    .fl input, .fl select, .fl textarea {
        padding:9px 12px; border:1.5px solid #e5e7eb; border-radius:9px;
        font-size:0.88rem; font-family:'Plus Jakarta Sans',sans-serif; background:#fafafa; outline:none;
        transition:border-color 0.2s; color:#374151;
    }
    .fl input:focus, .fl select:focus, .fl textarea:focus { border-color:#0a4f8a; background:white; box-shadow:0 0 0 3px rgba(10,79,138,0.08); }
    .fl input[style*="uppercase"] { text-transform:uppercase; }

    .photo-zone { width:140px; height:168px; border:2px dashed #d1d5db; border-radius:12px; display:flex; align-items:center; justify-content:center; background:#fafafa; overflow:hidden; cursor:pointer; transition:border-color 0.2s; }
    .photo-zone:hover { border-color:#0a4f8a; }
    .photo-zone img { width:100%; height:100%; object-fit:cover; display:none; }
    .photo-placeholder { text-align:center; padding:16px; }
    .photo-placeholder i { font-size:1.5rem; color:#d1d5db; display:block; margin-bottom:6px; }
    .photo-placeholder span { font-size:0.72rem; color:#9ca3af; }

    .bn-preview-card { background:linear-gradient(135deg,#f0f9ff,#e0f2fe); border:1px solid #bae6fd; border-radius:12px; padding:14px 18px; margin-bottom:16px; display:flex; align-items:center; gap:14px; }
    .bn-prev-av { width:44px; height:44px; border-radius:12px; background:#0a4f8a; color:white; display:flex; align-items:center; justify-content:center; font-weight:800; font-size:1.1rem; flex-shrink:0; }
    .bn-prev-name { font-weight:800; color:#0c4a6e; font-size:1rem; }
    .bn-prev-meta { font-size:0.78rem; color:#0369a1; margin-top:2px; }

    .btn-modal-primary { padding:10px 26px; background:linear-gradient(135deg,#0a4f8a,#1d4ed8); color:white; border:none; border-radius:10px; font-size:0.9rem; font-weight:700; cursor:pointer; font-family:'Plus Jakarta Sans',sans-serif; transition:all 0.18s; display:inline-flex; align-items:center; gap:7px; box-shadow:0 2px 8px rgba(10,79,138,0.25); }
    .btn-modal-primary:hover { transform:translateY(-1px); box-shadow:0 4px 16px rgba(10,79,138,0.3); }
    .btn-modal-amber { padding:10px 26px; background:linear-gradient(135deg,#d97706,#f59e0b); color:white; border:none; border-radius:10px; font-size:0.9rem; font-weight:700; cursor:pointer; font-family:'Plus Jakarta Sans',sans-serif; transition:all 0.18s; display:inline-flex; align-items:center; gap:7px; }
    .btn-modal-amber:hover { transform:translateY(-1px); }
    .btn-modal-cancel { padding:10px 20px; background:white; color:#6b7280; border:1.5px solid #e5e7eb; border-radius:10px; font-size:0.9rem; font-weight:600; cursor:pointer; font-family:'Plus Jakarta Sans',sans-serif; transition:all 0.18s; }
    .btn-modal-cancel:hover { background:#f9fafb; }
</style>

            <div class="tp-page">

                <%-- Hero --%>
                <div class="tp-hero">
                    <div class="tp-hero-left">
                        <div class="tp-hero-badge"><i class="fas fa-user-plus"></i> Tiếp nhận</div>
                        <h1>Tiếp Nhận Bệnh Nhân</h1>
                        <p>Tra cứu hồ sơ, đặt lịch hẹn và tiếp nhận khám bệnh</p>
                    </div>
                    <div class="tp-hero-right">
                        <a href="DanhSachHenKhamServlet" class="btn-ds-hen">
                            <i class="fas fa-calendar-check"></i> Danh sách hẹn
                        </a>
                        <button class="btn-new" data-bs-toggle="modal" data-bs-target="#modalDangKy">
                            <i class="fas fa-plus"></i> Đăng ký mới
                        </button>
                    </div>
                </div>

                <%-- Stat row --%>
                <div class="stat-row">
                    <div class="smc">
                        <div class="smc-ico blue"><i class="fas fa-users"></i></div>
                        <div>
                            <div class="smc-num">${danhSachBN != null ? danhSachBN.size() : 0}</div>
                            <div class="smc-lbl">Bệnh nhân tìm thấy</div>
                        </div>
                    </div>
                    <div class="smc">
                        <div class="smc-ico amber"><i class="fas fa-calendar-alt"></i></div>
                        <div>
                            <div class="smc-num">${danhSachHen != null ? danhSachHen.size() : 0}</div>
                            <div class="smc-lbl">Lịch hẹn hôm nay</div>
                        </div>
                    </div>
                    <div class="smc">
                        <div class="smc-ico green"><i class="fas fa-search"></i></div>
                        <div>
                            <div class="smc-num" style="font-size:0.85rem;color:#9ca3af;padding-top:4px">
                                ${not empty keyword ? keyword : 'Chưa tìm kiếm'}
                            </div>
                            <div class="smc-lbl">Từ khóa hiện tại</div>
                        </div>
                    </div>
                    <div class="smc">
                        <div class="smc-ico purple"><i class="fas fa-clock"></i></div>
                        <div>
                            <div class="smc-num" style="font-size:0.85rem;color:#9ca3af;padding-top:4px">
                                <fmt:formatDate value="<%=new java.util.Date()%>" pattern="dd/MM/yyyy"/>
                            </div>
                            <div class="smc-lbl">Ngày hôm nay</div>
                        </div>
                    </div>
                </div>

                <%-- Alerts --%>
                <c:if test="${not empty sessionScope.success}">
                    <div class="alert alert-success alert-dismissible fade show" role="alert" style="border-radius:10px;border:none;border-left:4px solid #10b981;background:#f0fdf4;color:#065f46">
                        <i class="fas fa-check-circle me-2"></i>${sessionScope.success}
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                    <% session.removeAttribute("success"); %>
                </c:if>
                <c:if test="${not empty sessionScope.error}">
                    <div class="alert alert-danger alert-dismissible fade show" role="alert" style="border-radius:10px;border:none;border-left:4px solid #ef4444;background:#fef2f2;color:#991b1b">
                        <i class="fas fa-exclamation-circle me-2"></i>${sessionScope.error}
                        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
                    </div>
                    <% session.removeAttribute("error"); %>
                </c:if>

                <%-- Search panel --%>
                <div class="search-panel">
                    <form action="BenhNhanServlet" method="get">
                        <input type="hidden" name="action" value="timkiem">
                        <div class="search-inner">
                            <div class="search-field" style="flex:1">
                                <label><i class="fas fa-search" style="margin-right:4px"></i>Tra cứu hồ sơ bệnh nhân</label>
                                <div style="position:relative">
                                    <i class="fas fa-search sf-ico"></i>
                                    <input type="text" name="keyword" value="${keyword}"
                                           placeholder="Nhập Mã hồ sơ, Họ tên, CCCD hoặc Số điện thoại...">
                                </div>
                            </div>
                            <div style="align-self:flex-end">
                                <button type="submit" class="btn-search">
                                    <i class="fas fa-search"></i> Tìm kiếm
                                </button>
                            </div>
                        </div>
                    </form>
                </div>

                <%-- Lịch hẹn hôm nay --%>
                <c:if test="${not empty danhSachHen}">
                <div class="tbl-card">
                    <div class="tbl-head">
                        <h2>
                            <div class="tbl-ico amber"><i class="fas fa-clock"></i></div>
                            Lịch hẹn khám hôm nay
                        </h2>
                        <span class="count-pill">${danhSachHen.size()} lịch hẹn</span>
                    </div>
                    <div style="overflow-x:auto">
                    <table class="tp-tbl">
                        <thead><tr>
                            <th>Giờ hẹn</th>
                            <th>Bệnh nhân</th>
                            <th>Khoa / Bác sĩ</th>
                            <th>Mục đích khám</th>
                            <th>Trạng thái</th>
                            <th>Thao tác</th>
                        </tr></thead>
                        <tbody>
                            <c:forEach items="${danhSachHen}" var="hk">
                            <tr>
                                <td><span class="time-num">${hk.thoiGianHen}</span></td>
                                <td>
                                    <div style="display:flex;align-items:center;gap:10px">
                                        <div class="av">${fn:toUpperCase(fn:substring(hk.hoTen,0,1))}</div>
                                        <div>
                                            <div class="pt-name">${hk.hoTen}</div>
                                            <div class="pt-meta">${hk.gioiTinh} · ${hk.ngaySinh}</div>
                                        </div>
                                    </div>
                                </td>
                                <td>
                                    <div class="dept-name">${hk.tenKhoa}</div>
                                    <div class="dept-doc">BS. ${not empty hk.tenBacSi ? hk.tenBacSi : 'Chưa chỉ định'}</div>
                                </td>
                                <td><span style="font-size:0.82rem;color:#6b7280;max-width:160px;display:inline-block;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">${hk.mucDichKham}</span></td>
                                <td>
                                    <c:choose>
                                        <c:when test="${hk.trangThai == 'moi'}"><span class="bdg bdg-new">Chờ tiếp nhận</span></c:when>
                                        <c:when test="${hk.trangThai == 'DaNhan'}"><span class="bdg bdg-done">Đã tiếp nhận</span></c:when>
                                        <c:otherwise><span class="bdg bdg-pend">${hk.trangThai}</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <div class="act-cell">
                                        <a href="NhanKhamServlet?maBN=${hk.maBenhNhan}&maHen=${hk.maCuocHen}" class="ibt ibt-recv" title="Tiếp nhận khám">
                                            <i class="fas fa-sign-in-alt"></i>
                                        </a>
                                        <a href="HenKhamServlet?action=huy&maHen=${hk.maCuocHen}" class="ibt ibt-cancel" title="Hủy hẹn">
                                            <i class="fas fa-times"></i>
                                        </a>
                                    </div>
                                </td>
                            </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                    </div>
                </div>
                </c:if>

                <%-- Danh sách bệnh nhân --%>
                <c:if test="${not empty danhSachBN}">
                <div class="tbl-card">
                    <div class="tbl-head">
                        <h2>
                            <div class="tbl-ico blue"><i class="fas fa-list-ul"></i></div>
                            <c:choose>
                                <c:when test="${not empty titleDS}">${titleDS}</c:when>
                                <c:otherwise>Kết quả tìm kiếm</c:otherwise>
                            </c:choose>
                        </h2>
                        <span class="count-pill">${danhSachBN.size()} bệnh nhân</span>
                    </div>
                    <div style="overflow-x:auto">
                    <table class="tp-tbl">
                        <thead><tr>
                            <th>Mã hồ sơ</th>
                            <th>Họ và tên</th>
                            <th>Thông tin cá nhân</th>
                            <th>Liên hệ</th>
                            <th style="text-align:center">QR</th>
                            <th>Thao tác</th>
                        </tr></thead>
                        <tbody>
                            <c:forEach items="${danhSachBN}" var="bn">
                            <tr>
                                <td>
                                    <span class="pt-id">BN<fmt:formatNumber value="${bn.maBenhNhan}" pattern="000000"/></span>
                                    <div style="font-size:0.72rem;color:#9ca3af;margin-top:4px">HS cũ: ${not empty bn.maHoSoCu ? bn.maHoSoCu : '—'}</div>
                                </td>
                                <td>
                                    <div style="display:flex;align-items:center;gap:10px">
                                        <div class="av">${fn:toUpperCase(fn:substring(bn.hoTen,0,1))}</div>
                                        <div class="pt-name">${bn.hoTen}</div>
                                    </div>
                                </td>
                                <td>
                                    <div style="font-size:0.82rem;color:#374151">${bn.ngaySinh}</div>
                                    <div style="font-size:0.72rem;color:#9ca3af;margin-top:2px">${bn.gioiTinh}</div>
                                </td>
                                <td>
                                    <span style="font-family:'JetBrains Mono',monospace;font-size:0.82rem;font-weight:600;color:#374151">
                                        ${not empty bn.sdt ? bn.sdt : '—'}
                                    </span>
                                </td>
                                <td style="text-align:center">
                                    <img src="resources/data/qrcode/QR_BN<fmt:formatNumber value="${bn.maBenhNhan}" pattern="000000"/>.png"
                                         class="qr-img" onclick="window.open(this.src)"
                                         onerror="this.style.opacity='0.15'"
                                         alt="QR">
                                </td>
                                <td>
                                    <div class="act-cell">
                                        <button class="ibt ibt-cal" title="Đặt lịch hẹn"
                                                onclick="fillHenKham('${bn.maBenhNhan}','${fn:escapeXml(bn.hoTen)}','${bn.ngaySinh}','${bn.gioiTinh}')"
                                                data-bs-toggle="modal" data-bs-target="#modalHenKham">
                                            <i class="fas fa-calendar-plus"></i>
                                        </button>
                                        <a href="BenhNhanServlet?action=chitiet&maBN=${bn.maBenhNhan}" class="ibt ibt-view" title="Xem chi tiết">
                                            <i class="fas fa-eye"></i>
                                        </a>
                                        <a href="BenhNhanServlet?action=laythongtinsua&maBN=${bn.maBenhNhan}" class="ibt ibt-edit" title="Sửa thông tin">
                                            <i class="fas fa-pen"></i>
                                        </a>
                                        <button class="ibt ibt-del" title="Xóa" onclick="confirmDelete('${bn.maBenhNhan}')">
                                            <i class="fas fa-trash-alt"></i>
                                        </button>
                                    </div>
                                </td>
                            </tr>
                            </c:forEach>
                        </tbody>
                    </table>
                    </div>
                </div>
                </c:if>

                <%-- Empty state --%>
                <c:if test="${empty danhSachBN && empty danhSachHen}">
                <div class="tbl-card">
                    <div class="empty-box">
                        <div class="empty-ico">🏥</div>
                        <h3>Chưa có dữ liệu hiển thị</h3>
                        <p>Tìm kiếm bệnh nhân hoặc đăng ký hồ sơ mới</p>
                    </div>
                </div>
                </c:if>

            </div><%-- end tp-page --%>

        </div><%-- đóng content-body --%>
    </div><%-- đóng main-wrapper --%>

<%-- ===== MODAL ĐĂNG KÝ BỆNH NHÂN ===== --%>
<div class="modal fade" id="modalDangKy" tabindex="-1" data-bs-backdrop="static">
    <div class="modal-dialog modal-xl modal-dialog-scrollable">
        <form action="BenhNhanServlet" method="post" enctype="multipart/form-data" class="modal-content">
            <div class="modal-header modal-hdr-blue">
                <h5 class="modal-title"><i class="fas fa-user-plus me-2"></i>ĐĂNG KÝ BỆNH NHÂN MỚI</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body modal-body-bg p-4">
                <input type="hidden" name="action" value="dangky">
                <div class="row g-4">
                    <%-- Left: thông tin --%>
                    <div class="col-lg-9">
                        <div class="modal-section">
                            <div class="modal-section-title">
                                <div class="ms-ico blue"><i class="fas fa-id-card"></i></div>
                                I. Thông tin hành chính
                            </div>
                            <div class="row g-3">
                                <div class="col-md-4">
                                    <div class="fl">
                                        <label>Họ và tên <span style="color:#ef4444">*</span></label>
                                        <input type="text" name="hoTen" required style="text-transform:uppercase" placeholder="NGUYỄN VĂN A">
                                    </div>
                                </div>
                                <div class="col-md-2">
                                    <div class="fl">
                                        <label>Ngày sinh</label>
                                        <input type="date" name="ngaySinh">
                                    </div>
                                </div>
                                <div class="col-md-2">
                                    <div class="fl">
                                        <label>Giới tính</label>
                                        <select name="gioiTinh">
                                            <option value="Nam">Nam</option>
                                            <option value="Nữ">Nữ</option>
                                        </select>
                                    </div>
                                </div>
                                <div class="col-md-4">
                                    <div class="fl">
                                        <label>Số điện thoại</label>
                                        <input type="text" name="sdt" placeholder="0901234567">
                                    </div>
                                </div>
                                <div class="col-md-4">
                                    <div class="fl">
                                        <label>CCCD / CMND</label>
                                        <input type="text" name="cccd">
                                    </div>
                                </div>
                                <div class="col-md-4">
                                    <div class="fl">
                                        <label>Quốc tịch</label>
                                        <input type="text" name="quocTich" value="Việt Nam">
                                    </div>
                                </div>
                                <div class="col-md-4">
                                    <div class="fl">
                                        <label>Dân tộc</label>
                                        <input type="text" name="danToc" value="Kinh">
                                    </div>
                                </div>
                            </div>
                        </div>

                        <div class="modal-section">
                            <div class="modal-section-title">
                                <div class="ms-ico green"><i class="fas fa-map-marker-alt"></i></div>
                                II. Địa chỉ liên hệ
                            </div>
                            <div class="row g-3">
                                <div class="col-md-6">
                                    <div class="fl">
                                        <label>Tỉnh / Thành phố <span style="color:#ef4444">*</span></label>
                                        <select name="diaChiTinh" id="tinhThanh" required></select>
                                    </div>
                                </div>
                                <div class="col-md-6">
                                    <div class="fl">
                                        <label>Quận / Huyện / Xã <span style="color:#ef4444">*</span></label>
                                        <select name="diaChiXa" id="xaPhuong" required disabled></select>
                                    </div>
                                </div>
                                <div class="col-12">
                                    <div class="fl">
                                        <label>Số nhà, đường, thôn/xóm</label>
                                        <input type="text" name="diaChiChiTiet" placeholder="123 Đường ABC, Phường XYZ">
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>

                    <%-- Right: ảnh + người thân --%>
                    <div class="col-lg-3">
                        <div class="modal-section h-100">
                            <div class="modal-section-title">
                                <div class="ms-ico purple"><i class="fas fa-camera"></i></div>
                                Ảnh & Liên hệ khẩn
                            </div>
                            <div style="text-align:center;margin-bottom:14px">
                                <div class="photo-zone mx-auto" onclick="document.getElementById('anhInput').click()">
                                    <img id="photoPreview" src="#" alt="">
                                    <div class="photo-placeholder" id="placeholderText">
                                        <i class="fas fa-camera"></i>
                                        <span>Nhấn để chọn ảnh</span>
                                    </div>
                                </div>
                                <input type="file" id="anhInput" name="anhCaNhan" accept="image/*" style="display:none" onchange="previewPhoto(this)">
                                <div style="font-size:0.7rem;color:#9ca3af;margin-top:6px">JPG, PNG – Tối đa 16MB</div>
                            </div>
                            <div class="fl mb-3">
                                <label>Người liên hệ khẩn cấp</label>
                                <input type="text" name="hoTenNguoiThan" placeholder="Họ tên người thân" style="margin-bottom:6px">
                                <input type="text" name="sdtNguoiThan" placeholder="Số điện thoại">
                            </div>
                            <div class="fl mb-3">
                                <label>Tiền sử bệnh cá nhân</label>
                                <textarea name="tienSuBenhCaNhan" rows="3" placeholder="Dị ứng, bệnh mãn tính..."></textarea>
                            </div>
                            <div class="fl">
                                <label>Tiền sử bệnh gia đình</label>
                                <textarea name="tienSuBenhGiaDinh" rows="3"></textarea>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            <div class="modal-footer" style="background:white;border-top:1px solid #f3f4f6;padding:14px 20px;gap:10px">
                <button type="button" class="btn-modal-cancel" data-bs-dismiss="modal">Hủy</button>
                <button type="submit" class="btn-modal-primary"><i class="fas fa-save"></i> Lưu hồ sơ</button>
            </div>
        </form>
    </div>
</div>

<%-- ===== MODAL HẸN KHÁM ===== --%>
<div class="modal fade" id="modalHenKham" tabindex="-1">
    <div class="modal-dialog modal-lg">
        <form action="HenKhamServlet" method="post" class="modal-content">
            <div class="modal-header modal-hdr-amber">
                <h5 class="modal-title"><i class="far fa-calendar-alt me-2"></i>PHIẾU HẸN KHÁM BỆNH</h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body modal-body-bg p-4">
                <input type="hidden" name="action" value="tao">
                <input type="hidden" name="maBenhNhan" id="hn_maBN_hidden">

                <%-- Preview BN --%>
                <div class="bn-preview-card">
                    <div class="bn-prev-av" id="hn_preview_av">A</div>
                    <div>
                        <div class="bn-prev-name" id="hn_display_name">—</div>
                        <div class="bn-prev-meta">
                            Mã: <strong id="hn_display_id">—</strong> &nbsp;·&nbsp;
                            Ngày sinh: <span id="hn_display_dob">—</span> &nbsp;·&nbsp;
                            <span id="hn_display_sex">—</span>
                        </div>
                    </div>
                </div>

                <div class="modal-section">
                    <div class="modal-section-title">
                        <div class="ms-ico blue"><i class="fas fa-calendar-alt"></i></div>
                        Thông tin lịch hẹn
                    </div>
                    <div class="row g-3">
                        <div class="col-md-6">
                            <div class="fl">
                                <label>Ngày khám <span style="color:#ef4444">*</span></label>
                                <input type="date" name="ngayHen" required>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="fl">
                                <label>Giờ khám dự kiến <span style="color:#ef4444">*</span></label>
                                <input type="time" name="thoiGianHen" required>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="fl">
                                <label>Chuyên khoa <span style="color:#ef4444">*</span></label>
                                <select name="maKhoa" required>
                                    <option value="">— Chọn khoa khám bệnh —</option>
                                    <c:forEach items="${danhSachKhoa}" var="k">
                                        <option value="${k.maKhoa}">${k.tenKhoa}</option>
                                    </c:forEach>
                                </select>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="fl">
                                <label>Bác sĩ yêu cầu</label>
                                <select name="maBacSi">
                                    <option value="">— Chỉ định ngẫu nhiên —</option>
                                    <c:forEach items="${danhSachBacSi}" var="bs">
                                        <option value="${bs.maNhanVien}">${bs.hoTen}</option>
                                    </c:forEach>
                                </select>
                            </div>
                        </div>
                        <div class="col-12">
                            <div class="fl">
                                <label>Triệu chứng / Lý do khám <span style="color:#ef4444">*</span></label>
                                <textarea name="mucDichKham" rows="2" required placeholder="Mô tả triệu chứng lâm sàng sơ bộ..."></textarea>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="fl">
                                <label>Đối tượng ưu tiên</label>
                                <select name="nhomBenhNhan">
                                    <option value="">Không ưu tiên</option>
                                    <option value="Người già">Người già (&gt;80t)</option>
                                    <option value="Trẻ em">Trẻ em (&lt;6t)</option>
                                    <option value="Khuyết tật">Người khuyết tật</option>
                                </select>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="fl">
                                <label>Hình thức khám</label>
                                <select name="hinhThuc">
                                    <option value="Ngoại trú">Ngoại trú</option>
                                    <option value="Nội trú">Nội trú</option>
                                </select>
                            </div>
                        </div>
                        <div class="col-12">
                            <div class="form-check" style="margin-top:4px">
                                <input class="form-check-input" type="checkbox" name="baoNhac" value="true" id="baoNhacCheck" checked>
                                <label class="form-check-label" for="baoNhacCheck" style="font-size:0.83rem;color:#6b7280">
                                    Gửi tin nhắc hẹn (SMS/Zalo)
                                </label>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
            <div class="modal-footer" style="background:white;border-top:1px solid #f3f4f6;padding:14px 20px;gap:10px">
                <button type="button" class="btn-modal-cancel" data-bs-dismiss="modal">Hủy</button>
                <button type="submit" class="btn-modal-amber"><i class="fas fa-print me-1"></i> Lưu & In phiếu</button>
            </div>
        </form>
    </div>
</div>

<script>
    function fillHenKham(ma, ten, ngaysinh, gioitinh) {
        document.getElementById('hn_display_name').textContent = ten;
        document.getElementById('hn_display_id').textContent  = 'BN' + String(ma).padStart(6, '0');
        document.getElementById('hn_display_dob').textContent = ngaysinh;
        document.getElementById('hn_display_sex').textContent = gioitinh;
        document.getElementById('hn_maBN_hidden').value       = ma;
        const av = document.getElementById('hn_preview_av');
        if (av && ten) av.textContent = ten.trim().split(' ').pop()[0].toUpperCase();
    }

    function confirmDelete(id) {
        if (confirm('CẢNH BÁO:\n\nHành động này sẽ xóa vĩnh viễn hồ sơ bệnh nhân.\n\nBạn có chắc chắn không?')) {
            window.location.href = 'BenhNhanServlet?action=xoa&maBN=' + id;
        }
    }

    function previewPhoto(input) {
        const preview     = document.getElementById('photoPreview');
        const placeholder = document.getElementById('placeholderText');
        if (input.files && input.files[0]) {
            const reader = new FileReader();
            reader.onload = e => {
                preview.src = e.target.result;
                preview.style.display = 'block';
                placeholder.style.display = 'none';
            };
            reader.readAsDataURL(input.files[0]);
        }
    }

    // Load tỉnh/thành
    const DVHC_JSON_URL = 'resources/data/dvhcvn-2025.json';
    let divisions = [];
    document.addEventListener('DOMContentLoaded', function () {
        fetch(DVHC_JSON_URL).then(r => r.json()).then(data => {
            divisions = data;
            const tinhSelect = document.getElementById('tinhThanh');
            divisions.sort((a, b) => a.name.localeCompare(b.name));
            tinhSelect.innerHTML = '<option value="">— Chọn Tỉnh/Thành phố —</option>';
            divisions.forEach(prov => {
                const opt = document.createElement('option');
                opt.value = prov.name; opt.textContent = prov.name; opt.dataset.code = prov.code;
                tinhSelect.appendChild(opt);
            });
        }).catch(e => console.error('Lỗi tải địa danh:', e));

        document.getElementById('tinhThanh').addEventListener('change', function () {
            const code = this.selectedOptions[0]?.dataset.code;
            const xaSelect = document.getElementById('xaPhuong');
            xaSelect.innerHTML = '<option value="">— Chọn Phường/Xã —</option>';
            xaSelect.disabled = true;
            if (!code) return;
            const prov = divisions.find(p => p.code == code);
            if (prov && prov.wards) {
                prov.wards.sort((a, b) => a.name.localeCompare(b.name));
                prov.wards.forEach(w => {
                    const opt = document.createElement('option');
                    opt.value = w.name; opt.textContent = w.name;
                    xaSelect.appendChild(opt);
                });
                xaSelect.disabled = false;
            }
        });
    });
</script>

</body>
</html>
