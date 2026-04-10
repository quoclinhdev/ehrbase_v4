<%@ page pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<%@ include file="header.jsp" %>

<style>
    @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=JetBrains+Mono:wght@400;500&display=swap');

    .cls-page { font-family: 'Plus Jakarta Sans', sans-serif; }

    /* ===== HERO HEADER ===== */
    .cls-hero {
        background: linear-gradient(135deg, #0a4f8a 0%, #0d6e6e 100%);
        border-radius: 16px;
        padding: 26px 30px;
        margin-bottom: 22px;
        display: flex;
        align-items: center;
        justify-content: space-between;
        position: relative;
        overflow: hidden;
    }
    .cls-hero::before {
        content: '';
        position: absolute; top: -50px; right: -30px;
        width: 200px; height: 200px;
        background: rgba(255,255,255,0.05); border-radius: 50%;
    }
    .cls-hero::after {
        content: '';
        position: absolute; bottom: -70px; right: 120px;
        width: 260px; height: 260px;
        background: rgba(255,255,255,0.03); border-radius: 50%;
    }
    .cls-hero-left { position: relative; z-index: 1; }
    .cls-hero-badge {
        display: inline-flex; align-items: center; gap: 5px;
        background: rgba(255,255,255,0.14); color: #a7f3d0;
        font-size: 0.7rem; font-weight: 700;
        text-transform: uppercase; letter-spacing: 0.1em;
        padding: 4px 11px; border-radius: 20px; margin-bottom: 8px;
    }
    .cls-hero h1 {
        color: white; font-size: 1.55rem; font-weight: 800;
        margin: 0 0 5px; line-height: 1.2;
    }
    .cls-hero p { color: rgba(255,255,255,0.6); font-size: 0.85rem; margin: 0; }

    /* ===== STAT CARDS ===== */
    .stat-row {
        display: grid;
        grid-template-columns: repeat(3, 1fr);
        gap: 14px;
        margin-bottom: 20px;
    }
    .stat-card {
        background: white;
        border-radius: 12px;
        padding: 16px 20px;
        box-shadow: 0 1px 3px rgba(0,0,0,0.06), 0 4px 12px rgba(0,0,0,0.03);
        display: flex; align-items: center; gap: 14px;
        transition: transform 0.15s, box-shadow 0.15s;
    }
    .stat-card:hover { transform: translateY(-2px); box-shadow: 0 4px 20px rgba(0,0,0,0.08); }
    .stat-icon {
        width: 44px; height: 44px; border-radius: 11px;
        display: flex; align-items: center; justify-content: center;
        font-size: 1.1rem; flex-shrink: 0;
    }
    .stat-icon.amber  { background: #fffbeb; color: #d97706; }
    .stat-icon.green  { background: #f0fdf4; color: #059669; }
    .stat-icon.blue   { background: #eff6ff; color: #2563eb; }
    .stat-num { font-size: 1.6rem; font-weight: 800; color: #111827; line-height: 1; }
    .stat-lbl { font-size: 0.75rem; color: #9ca3af; font-weight: 500; margin-top: 3px; }

    /* ===== FILTER BAR ===== */
    .filter-bar {
        background: white;
        border-radius: 12px;
        padding: 14px 18px;
        box-shadow: 0 1px 3px rgba(0,0,0,0.06);
        margin-bottom: 18px;
        display: flex; gap: 10px; flex-wrap: wrap; align-items: flex-end;
    }
    .fg { display: flex; flex-direction: column; gap: 4px; }
    .fg label {
        font-size: 0.7rem; font-weight: 700; color: #9ca3af;
        text-transform: uppercase; letter-spacing: 0.07em;
    }
    .fg input, .fg select {
        padding: 8px 12px;
        border: 1.5px solid #e5e7eb;
        border-radius: 8px;
        font-size: 0.88rem;
        font-family: 'Plus Jakarta Sans', sans-serif;
        background: #fafafa; outline: none;
        transition: border-color 0.2s, background 0.2s;
        color: #374151;
    }
    .fg input:focus, .fg select:focus {
        border-color: #0a4f8a; background: white;
        box-shadow: 0 0 0 3px rgba(10,79,138,0.08);
    }
    .fg select {
        background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='10' height='10' viewBox='0 0 10 10'%3E%3Cpath fill='%236b7280' d='M5 7L0.5 2h9z'/%3E%3C/svg%3E");
        background-repeat: no-repeat; background-position: right 11px center;
        padding-right: 30px; appearance: none;
    }
    .filter-divider { width: 1px; background: #f3f4f6; align-self: stretch; margin: 0 4px; }

    .btn-filter { padding: 8px 18px; border: none; border-radius: 8px; cursor: pointer; font-size: 0.85rem; font-weight: 600; transition: all 0.18s; text-decoration: none; display: inline-flex; align-items: center; gap: 6px; font-family: 'Plus Jakarta Sans', sans-serif; }
    .btn-filter-primary { background: #0a4f8a; color: white; }
    .btn-filter-primary:hover { background: #093e6e; color: white; }
    .btn-filter-ghost { background: #f3f4f6; color: #6b7280; border: 1.5px solid #e5e7eb; }
    .btn-filter-ghost:hover { background: #e5e7eb; color: #374151; }

    /* ===== TABLE CARD ===== */
    .table-card {
        background: white;
        border-radius: 14px;
        box-shadow: 0 1px 3px rgba(0,0,0,0.06), 0 4px 16px rgba(0,0,0,0.03);
        overflow: hidden;
    }
    .table-card-header {
        padding: 16px 22px;
        border-bottom: 1px solid #f3f4f6;
        display: flex; justify-content: space-between; align-items: center;
    }
    .table-card-header h2 {
        font-size: 0.95rem; font-weight: 700; color: #111827; margin: 0;
        display: flex; align-items: center; gap: 8px;
    }
    .count-pill {
        background: #eff6ff; color: #1d4ed8;
        padding: 3px 11px; border-radius: 20px;
        font-size: 0.75rem; font-weight: 700;
        font-family: 'JetBrains Mono', monospace;
    }
    .refresh-btn {
        width: 30px; height: 30px; border-radius: 8px;
        background: #f3f4f6; border: none; cursor: pointer;
        display: flex; align-items: center; justify-content: center;
        color: #9ca3af; font-size: 0.8rem; transition: all 0.2s;
    }
    .refresh-btn:hover { background: #e5e7eb; color: #374151; }

    /* ===== TABLE ===== */
    .cls-tbl { width: 100%; border-collapse: collapse; }
    .cls-tbl thead tr { background: #f8fafc; }
    .cls-tbl th {
        padding: 10px 16px;
        text-align: left; font-size: 0.7rem; font-weight: 700;
        color: #9ca3af; text-transform: uppercase; letter-spacing: 0.07em;
        border-bottom: 1px solid #e5e7eb;
        white-space: nowrap;
    }
    .cls-tbl td {
        padding: 13px 16px;
        font-size: 0.875rem;
        border-bottom: 1px solid #f3f4f6;
        vertical-align: middle;
        color: #374151;
    }
    .cls-tbl tr:last-child td { border-bottom: none; }
    .cls-tbl tbody tr { transition: background 0.12s; }
    .cls-tbl tbody tr:hover td { background: #f8faff; }

    /* Row number */
    .row-num {
        font-family: 'JetBrains Mono', monospace;
        font-size: 0.75rem; color: #d1d5db; font-weight: 500;
    }

    /* Patient cell */
    .patient-cell .pname { font-weight: 700; color: #111827; margin-bottom: 2px; }
    .patient-cell .pid {
        font-family: 'JetBrains Mono', monospace;
        font-size: 0.72rem; color: #6366f1; font-weight: 500;
    }

    /* Service cell */
    .service-name { font-weight: 600; color: #1f2937; }

    /* Date cell */
    .date-cell {
        font-family: 'JetBrains Mono', monospace;
        font-size: 0.78rem; color: #9ca3af;
    }

    /* Badges */
    .bdg {
        display: inline-flex; align-items: center; gap: 5px;
        padding: 4px 10px; border-radius: 20px;
        font-size: 0.73rem; font-weight: 700;
        white-space: nowrap;
    }
    .bdg::before { content: ''; width: 6px; height: 6px; border-radius: 50%; flex-shrink: 0; }
    .bdg-wait   { background: #fffbeb; color: #92400e; }
    .bdg-wait::before   { background: #f59e0b; }
    .bdg-done   { background: #ecfdf5; color: #065f46; }
    .bdg-done::before   { background: #10b981; }
    .bdg-prog   { background: #eff6ff; color: #1e40af; }
    .bdg-prog::before   { background: #3b82f6; }
    .bdg-type   { background: #f5f3ff; color: #6d28d9; border: 1px solid #ede9fe; }
    .bdg-type::before { display: none; }

    /* Result cell */
    .result-yes { display: inline-flex; align-items: center; gap: 5px; color: #059669; font-weight: 700; font-size: 0.82rem; }
    .result-yes .dot { width: 7px; height: 7px; background: #10b981; border-radius: 50%; }
    .result-no  { color: #d1d5db; font-size: 0.82rem; font-weight: 500; }

    /* Action buttons */
    .act-cell { display: flex; gap: 6px; }
    .btn-act {
        padding: 5px 13px; border: none; border-radius: 7px;
        font-size: 0.8rem; font-weight: 600; cursor: pointer;
        text-decoration: none; display: inline-flex; align-items: center; gap: 5px;
        transition: all 0.15s; font-family: 'Plus Jakarta Sans', sans-serif;
        white-space: nowrap;
    }
    .btn-act-view   { background: #f3f4f6; color: #374151; border: 1px solid #e5e7eb; }
    .btn-act-view:hover   { background: #e5e7eb; color: #111827; }
    .btn-act-enter  { background: #059669; color: white; box-shadow: 0 1px 4px rgba(5,150,105,0.3); }
    .btn-act-enter:hover  { background: #047857; color: white; box-shadow: 0 2px 8px rgba(5,150,105,0.35); }
    .btn-act-record { background: #eff6ff; color: #1d4ed8; border: 1px solid #dbeafe; }
    .btn-act-record:hover { background: #dbeafe; color: #1e40af; }

    /* Empty state */
    .empty-box {
        text-align: center; padding: 70px 20px;
    }
    .empty-icon-wrap {
        width: 72px; height: 72px;
        background: linear-gradient(135deg, #f0fdf4, #ecfdf5);
        border-radius: 20px;
        display: flex; align-items: center; justify-content: center;
        font-size: 1.8rem;
        margin: 0 auto 16px;
        box-shadow: 0 4px 12px rgba(5,150,105,0.1);
    }
    .empty-box h3 { font-size: 1rem; font-weight: 700; color: #374151; margin: 0 0 6px; }
    .empty-box p  { font-size: 0.85rem; color: #9ca3af; margin: 0; }
</style>

            <%-- ===== NỘI DUNG ===== --%>
            <div class="cls-page">

                <%-- Hero --%>
                <div class="cls-hero">
                    <div class="cls-hero-left">
                        <div class="cls-hero-badge"><i class="fas fa-flask"></i> Cận lâm sàng</div>
                        <h1>Kết Quả CLS</h1>
                        <p>Quản lý và nhập kết quả xét nghiệm, chẩn đoán hình ảnh</p>
                    </div>
                </div>

                <%-- Stat cards --%>
                <div class="stat-row">
                    <div class="stat-card">
                        <div class="stat-icon amber"><i class="fas fa-hourglass-half"></i></div>
                        <div>
                            <div class="stat-num">
                                <c:set var="socho" value="0"/>
                                <c:forEach var="yc" items="${danhSachYeuCau}">
                                    <c:if test="${yc.trangThaiYeuCau == 'cho_thuc_hien'}">
                                        <c:set var="socho" value="${socho + 1}"/>
                                    </c:if>
                                </c:forEach>
                                ${socho}
                            </div>
                            <div class="stat-lbl">Chờ thực hiện</div>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon green"><i class="fas fa-check-circle"></i></div>
                        <div>
                            <div class="stat-num">
                                <c:set var="soxong" value="0"/>
                                <c:forEach var="yc" items="${danhSachYeuCau}">
                                    <c:if test="${yc.daCoKetQua}">
                                        <c:set var="soxong" value="${soxong + 1}"/>
                                    </c:if>
                                </c:forEach>
                                ${soxong}
                            </div>
                            <div class="stat-lbl">Đã có kết quả</div>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-icon blue"><i class="fas fa-list-ul"></i></div>
                        <div>
                            <div class="stat-num">${danhSachYeuCau.size()}</div>
                            <div class="stat-lbl">Tổng yêu cầu</div>
                        </div>
                    </div>
                </div>

                <%-- Alert --%>
                <c:if test="${not empty requestScope.error}">
                    <div class="alert alert-danger mb-3">${requestScope.error}</div>
                </c:if>

                <%-- Filter bar --%>
                <div class="filter-bar">
                    <form method="get" action="KetQuaCLSServlet" style="display:flex;gap:10px;flex-wrap:wrap;align-items:flex-end;width:100%">
                        <div class="fg">
                            <label><i class="fas fa-calendar-alt" style="margin-right:4px"></i>Từ ngày</label>
                            <input type="date" name="tuNgay" value="${tuNgay}">
                        </div>
                        <div class="fg">
                            <label><i class="fas fa-calendar-alt" style="margin-right:4px"></i>Đến ngày</label>
                            <input type="date" name="denNgay" value="${denNgay}">
                        </div>
                        <div class="filter-divider"></div>
                        <div class="fg">
                            <label><i class="fas fa-filter" style="margin-right:4px"></i>Trạng thái</label>
                            <select name="trangThai">
                                <option value="cho_thuc_hien" ${trangThai == 'cho_thuc_hien' ? 'selected' : ''}>⏳ Chờ thực hiện</option>
                                <option value="hoan_thanh"    ${trangThai == 'hoan_thanh'    ? 'selected' : ''}>✅ Hoàn thành</option>
                                <option value="all"            ${trangThai == 'all'           ? 'selected' : ''}>📋 Tất cả</option>
                            </select>
                        </div>
                        <div style="display:flex;gap:8px;margin-left:auto">
                            <a href="KetQuaCLSServlet" class="btn-filter btn-filter-ghost">
                                <i class="fas fa-redo-alt"></i> Đặt lại
                            </a>
                            <button type="submit" class="btn-filter btn-filter-primary">
                                <i class="fas fa-search"></i> Lọc
                            </button>
                        </div>
                    </form>
                </div>

                <%-- Table --%>
                <div class="table-card">
                    <div class="table-card-header">
                        <h2>
                            <i class="fas fa-table" style="color:#9ca3af;font-size:0.85rem"></i>
                            Danh sách yêu cầu CLS
                        </h2>
                        <div style="display:flex;align-items:center;gap:10px">
                            <span class="count-pill">${danhSachYeuCau.size()} yêu cầu</span>
                            <button class="refresh-btn" onclick="location.reload()" title="Tải lại">
                                <i class="fas fa-sync-alt"></i>
                            </button>
                        </div>
                    </div>

                    <c:choose>
                        <c:when test="${empty danhSachYeuCau}">
                            <div class="empty-box">
                                <div class="empty-icon-wrap">🔬</div>
                                <h3>Không có yêu cầu CLS nào</h3>
                                <p>Thay đổi bộ lọc hoặc kiểm tra lại sau</p>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <table class="cls-tbl">
                                <thead>
                                    <tr>
                                        <th>#</th>
                                        <th>Bệnh nhân</th>
                                        <th>Dịch vụ</th>
                                        <th>Loại</th>
                                        <th>Ngày yêu cầu</th>
                                        <th>Trạng thái</th>
                                        <th>Kết quả</th>
                                        <th>Thao tác</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach var="yc" items="${danhSachYeuCau}" varStatus="st">
                                    <tr>
                                        <td><span class="row-num">${st.count}</span></td>
                                        <td>
                                            <div class="patient-cell">
                                                <div class="pname">${yc.hoTenBN}</div>
                                                <div class="pid">BN#${yc.maBenhNhan}</div>
                                            </div>
                                        </td>
                                        <td><span class="service-name">${yc.tenDichVu}</span></td>
                                        <td>
                                            <c:if test="${not empty yc.loaiDichVu}">
                                                <span class="bdg bdg-type">${yc.loaiDichVu}</span>
                                            </c:if>
                                        </td>
                                        <td><span class="date-cell">${yc.ngayYeuCau}</span></td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${yc.trangThaiYeuCau == 'hoan_thanh'}">
                                                    <span class="bdg bdg-done">Hoàn thành</span>
                                                </c:when>
                                                <c:when test="${yc.trangThaiYeuCau == 'dang_thuc_hien'}">
                                                    <span class="bdg bdg-prog">Đang thực hiện</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="bdg bdg-wait">Chờ thực hiện</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${yc.daCoKetQua}">
                                                    <span class="result-yes"><span class="dot"></span> Đã có</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="result-no">— Chưa có</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td>
                                            <div class="act-cell">
                                                <c:choose>
                                                    <c:when test="${yc.daCoKetQua}">
                                                        <a href="KetQuaCLSServlet?action=xem&id=${yc.maChiTietYeuCau}"
                                                           class="btn-act btn-act-view">
                                                            <i class="fas fa-eye"></i> Xem KQ
                                                        </a>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <a href="KetQuaCLSServlet?action=nhap&id=${yc.maChiTietYeuCau}"
                                                           class="btn-act btn-act-enter">
                                                            <i class="fas fa-pen"></i> Nhập KQ
                                                        </a>
                                                    </c:otherwise>
                                                </c:choose>
                                                <a href="XemPhieuKhamServlet?maPhieuKham=${yc.maPhieuKham}"
                                                   class="btn-act btn-act-record">
                                                    <i class="fas fa-file-medical"></i> Phiếu khám
                                                </a>
                                            </div>
                                        </td>
                                    </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                        </c:otherwise>
                    </c:choose>
                </div>

            </div><%-- end cls-page --%>

        </div><%-- đóng content-body --%>
    </div><%-- đóng main-wrapper --%>

</body>
</html>
