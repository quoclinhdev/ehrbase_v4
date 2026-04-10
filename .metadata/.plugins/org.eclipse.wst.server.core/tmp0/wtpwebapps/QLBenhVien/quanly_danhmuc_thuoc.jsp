<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>

<jsp:include page="header.jsp">
    <jsp:param name="pageTitle" value="Quản lý Danh mục Thuốc" />
    <jsp:param name="currentPage" value="danhmucthuoc" />
</jsp:include>

<!-- ── PAGE-LEVEL STYLES ────────────────────────────── -->
<style>
    /* ── tokens ── */
    :root {
        --vin-indigo:       #2D3A8C;   /* Vinmec-style deep blue-indigo */
        --vin-indigo-dark:  #1E2764;
        --vin-indigo-mid:   #4655B5;
        --vin-violet:       #7B61FF;
        --vin-violet-soft:  #EAE8FF;
        --vin-teal:         #00B5AD;
        --vin-teal-soft:    #E0F7F6;
        --vin-amber:        #F59E0B;
        --vin-amber-soft:   #FEF3C7;
        --vin-red:          #EF4444;
        --vin-red-soft:     #FEE2E2;
        --vin-green:        #10B981;
        --vin-green-soft:   #D1FAE5;

        --bg-page:          #F0F2FA;
        --bg-card:          #FFFFFF;
        --border-soft:      #E5E7F0;
        --text-head:        #1A1D3A;
        --text-body:        #4B4F6B;
        --text-muted:       #9196B3;

        --radius-xl: 18px;
        --radius-lg: 12px;
        --radius-md: 8px;
        --shadow-sm: 0 1px 6px rgba(45,58,140,.06);
        --shadow-md: 0 4px 20px rgba(45,58,140,.10);
        --shadow-lg: 0 8px 40px rgba(45,58,140,.14);
        --transition: all .25s cubic-bezier(.4,0,.2,1);
    }

    /* ── base ── */
    .page-wrap { animation: fadeUp .4s ease both; }
    @keyframes fadeUp { from { opacity:0; transform:translateY(18px); } to { opacity:1; transform:none; } }

    /* ── PAGE HEADER BANNER ── */
    .page-banner {
        background: linear-gradient(118deg, var(--vin-indigo-dark) 0%, var(--vin-indigo) 45%, var(--vin-indigo-mid) 100%);
        border-radius: var(--radius-xl);
        padding: 28px 32px;
        margin-bottom: 24px;
        display: flex; align-items: center; justify-content: space-between;
        position: relative; overflow: hidden;
        box-shadow: var(--shadow-lg);
    }
    /* Decorative circles */
    .page-banner::before {
        content: '';
        position: absolute; right: -40px; top: -40px;
        width: 220px; height: 220px; border-radius: 50%;
        background: rgba(255,255,255,.05);
    }
    .page-banner::after {
        content: '';
        position: absolute; right: 60px; bottom: -70px;
        width: 160px; height: 160px; border-radius: 50%;
        background: rgba(123,97,255,.2);
    }
    .banner-left { position: relative; z-index: 1; }
    .banner-icon-wrap {
        width: 54px; height: 54px;
        background: rgba(255,255,255,.12);
        border: 1px solid rgba(255,255,255,.18);
        border-radius: 14px;
        display: flex; align-items: center; justify-content: center;
        font-size: 22px; color: #fff;
        margin-bottom: 12px;
        backdrop-filter: blur(4px);
    }
    .banner-title {
        font-family: 'Plus Jakarta Sans', sans-serif;
        font-size: 22px; font-weight: 800;
        color: #fff; letter-spacing: -.2px;
        margin: 0 0 4px;
    }
    .banner-sub { font-size: 13px; color: rgba(255,255,255,.6); margin: 0; }

    .banner-stats { display: flex; gap: 16px; position: relative; z-index: 1; }
    .stat-pill {
        background: rgba(255,255,255,.1);
        border: 1px solid rgba(255,255,255,.15);
        backdrop-filter: blur(6px);
        border-radius: 40px;
        padding: 10px 18px;
        text-align: center; white-space: nowrap;
    }
    .stat-pill-num {
        font-family: 'Plus Jakarta Sans', sans-serif;
        font-size: 22px; font-weight: 800; color: #fff; line-height: 1;
    }
    .stat-pill-label { font-size: 11px; color: rgba(255,255,255,.55); margin-top: 2px; }

    /* ── FORM CARD ── */
    .form-card {
        background: var(--bg-card);
        border: 1px solid var(--border-soft);
        border-radius: var(--radius-xl);
        box-shadow: var(--shadow-md);
        margin-bottom: 24px;
        overflow: hidden;
    }
    .form-card-header {
        background: linear-gradient(to right, var(--vin-violet-soft), #F8F8FF);
        padding: 18px 26px;
        border-bottom: 1px solid var(--border-soft);
        display: flex; align-items: center; gap: 12px;
    }
    .form-card-icon {
        width: 36px; height: 36px;
        background: linear-gradient(135deg, var(--vin-indigo-mid), var(--vin-violet));
        border-radius: 10px;
        display: flex; align-items: center; justify-content: center;
        font-size: 14px; color: #fff;
        box-shadow: 0 4px 12px rgba(70,85,181,.3);
        flex-shrink: 0;
    }
    .form-card-title {
        font-family: 'Plus Jakarta Sans', sans-serif;
        font-size: 15px; font-weight: 700;
        color: var(--vin-indigo); margin: 0;
    }
    .form-card-body { padding: 26px; }

    /* ── FORM CONTROLS ── */
    .form-label-vin {
        font-size: 12px; font-weight: 700;
        text-transform: uppercase; letter-spacing: .6px;
        color: var(--text-body); margin-bottom: 7px; display: block;
    }
    .form-control-vin {
        width: 100%; height: 44px;
        background: #FAFAFE;
        border: 1.5px solid var(--border-soft);
        border-radius: var(--radius-md);
        padding: 0 14px;
        font-size: 14px; color: var(--text-head);
        transition: var(--transition);
        outline: none;
    }
    .form-control-vin:focus {
        border-color: var(--vin-violet);
        background: #fff;
        box-shadow: 0 0 0 3px rgba(123,97,255,.12);
    }
    .form-control-vin::placeholder { color: var(--text-muted); }
    .form-control-vin.required-field { border-color: rgba(70,85,181,.3); }

    .field-required { color: var(--vin-red); margin-left: 2px; }

    .btn-add {
        background: linear-gradient(135deg, var(--vin-indigo-mid) 0%, var(--vin-violet) 100%);
        border: none; color: #fff;
        height: 44px; padding: 0 28px;
        font-weight: 700; font-size: 14px;
        border-radius: var(--radius-md);
        display: inline-flex; align-items: center; gap: 8px;
        box-shadow: 0 4px 16px rgba(123,97,255,.35);
        transition: var(--transition); cursor: pointer;
    }
    .btn-add:hover {
        transform: translateY(-2px);
        box-shadow: 0 8px 24px rgba(123,97,255,.45);
        color: #fff;
    }
    .btn-add:active { transform: translateY(0); }

    /* ── TABLE CARD ── */
    .table-card {
        background: var(--bg-card);
        border: 1px solid var(--border-soft);
        border-radius: var(--radius-xl);
        box-shadow: var(--shadow-md);
        overflow: hidden;
    }
    .table-card-header {
        padding: 18px 26px;
        border-bottom: 1px solid var(--border-soft);
        display: flex; align-items: center; justify-content: space-between;
        flex-wrap: wrap; gap: 12px;
    }
    .table-title-row { display: flex; align-items: center; gap: 10px; }
    .table-title-icon {
        width: 36px; height: 36px;
        background: var(--vin-teal-soft);
        color: var(--vin-teal);
        border-radius: 10px;
        display: flex; align-items: center; justify-content: center; font-size: 15px;
    }
    .table-card-title {
        font-family: 'Plus Jakarta Sans', sans-serif;
        font-size: 15px; font-weight: 700; color: var(--vin-indigo); margin: 0;
    }
    .table-count-badge {
        background: var(--vin-violet-soft);
        color: var(--vin-violet);
        font-size: 12px; font-weight: 700;
        padding: 4px 12px; border-radius: 20px;
    }

    /* Search box */
    .search-wrap {
        display: flex; align-items: center; gap: 8px;
    }
    .search-box {
        height: 38px; padding: 0 14px 0 38px;
        border: 1.5px solid var(--border-soft);
        border-radius: var(--radius-md);
        font-size: 13.5px; color: var(--text-head);
        background: #FAFAFE url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='14' height='14' viewBox='0 0 24 24' fill='none' stroke='%239196B3' stroke-width='2.5'%3E%3Ccircle cx='11' cy='11' r='8'/%3E%3Cpath d='m21 21-4.35-4.35'/%3E%3C/svg%3E") 12px center no-repeat;
        transition: var(--transition); outline: none; width: 220px;
    }
    .search-box:focus { border-color: var(--vin-violet); background-color: #fff; box-shadow: 0 0 0 3px rgba(123,97,255,.10); }

    /* ── TABLE ── */
    .vin-table { width: 100%; border-collapse: collapse; }
    .vin-table thead tr {
        background: linear-gradient(to right, #F4F5FC, #FAFBFF);
    }
    .vin-table thead th {
        padding: 13px 16px;
        font-size: 11px; font-weight: 700;
        text-transform: uppercase; letter-spacing: .8px;
        color: var(--text-muted); white-space: nowrap;
        border-bottom: 1px solid var(--border-soft);
    }
    .vin-table thead th:first-child { padding-left: 24px; }
    .vin-table thead th:last-child { padding-right: 24px; }

    .vin-table tbody tr {
        border-bottom: 1px solid var(--border-soft);
        transition: var(--transition);
        animation: rowIn .3s ease both;
    }
    @keyframes rowIn { from { opacity:0; transform:translateX(-8px); } to { opacity:1; transform:none; } }
    .vin-table tbody tr:nth-child(1)  { animation-delay: .05s; }
    .vin-table tbody tr:nth-child(2)  { animation-delay: .10s; }
    .vin-table tbody tr:nth-child(3)  { animation-delay: .15s; }
    .vin-table tbody tr:nth-child(4)  { animation-delay: .20s; }
    .vin-table tbody tr:nth-child(5)  { animation-delay: .25s; }

    .vin-table tbody tr:hover { background: var(--vin-violet-soft); }
    .vin-table tbody tr:last-child { border-bottom: none; }

    .vin-table td {
        padding: 14px 16px;
        font-size: 13.5px; color: var(--text-body);
        vertical-align: middle;
    }
    .vin-table td:first-child { padding-left: 24px; }
    .vin-table td:last-child { padding-right: 24px; }

    /* Col: ID */
    .col-id {
        font-family: 'Plus Jakarta Sans', sans-serif;
        font-weight: 700; font-size: 12px;
        color: var(--text-muted);
        background: var(--bg-page);
        border-radius: 6px; padding: 4px 10px;
        display: inline-block;
    }

    /* Col: Drug Name */
    .drug-name {
        font-family: 'Plus Jakarta Sans', sans-serif;
        font-weight: 700; font-size: 14px;
        color: var(--vin-indigo);
    }
    .drug-sub { font-size: 12px; color: var(--text-muted); margin-top: 2px; }

    /* Col: Price */
    .price-val {
        font-family: 'Plus Jakarta Sans', sans-serif;
        font-weight: 700; font-size: 14px; color: var(--vin-indigo-mid);
    }
    .price-unit { font-size: 11px; color: var(--text-muted); }

    /* Col: Stock Badge */
    .stock-badge {
        display: inline-flex; align-items: center; gap: 5px;
        font-size: 12px; font-weight: 700;
        padding: 5px 12px; border-radius: 20px;
    }
    .stock-ok  { background: var(--vin-green-soft);  color: #065F46; }
    .stock-low { background: var(--vin-amber-soft);  color: #92400E; }
    .stock-out { background: var(--vin-red-soft);    color: #991B1B; }

    /* Action Buttons */
    .action-group { display: flex; gap: 6px; }
    .btn-action {
        height: 32px; padding: 0 14px;
        border-radius: var(--radius-md);
        font-size: 12px; font-weight: 600;
        display: inline-flex; align-items: center; gap: 5px;
        border: 1.5px solid transparent;
        transition: var(--transition); cursor: pointer; text-decoration: none;
        white-space: nowrap;
    }
    .btn-edit {
        background: var(--vin-amber-soft); color: #92400E;
        border-color: rgba(245,158,11,.25);
    }
    .btn-edit:hover {
        background: var(--vin-amber); color: #fff;
        border-color: var(--vin-amber);
        transform: translateY(-1px);
        box-shadow: 0 3px 10px rgba(245,158,11,.3);
    }
    .btn-del {
        background: var(--vin-red-soft); color: #991B1B;
        border-color: rgba(239,68,68,.2);
    }
    .btn-del:hover {
        background: var(--vin-red); color: #fff;
        border-color: var(--vin-red);
        transform: translateY(-1px);
        box-shadow: 0 3px 10px rgba(239,68,68,.3);
    }

    /* ── EMPTY STATE ── */
    .empty-state {
        padding: 60px 20px; text-align: center;
    }
    .empty-icon {
        width: 72px; height: 72px;
        background: var(--vin-violet-soft);
        border-radius: 50%;
        display: flex; align-items: center; justify-content: center;
        font-size: 28px; color: var(--vin-violet);
        margin: 0 auto 16px;
    }
    .empty-title { font-family: 'Plus Jakarta Sans', sans-serif; font-weight: 700; font-size: 16px; color: var(--text-head); margin-bottom: 6px; }
    .empty-sub { font-size: 13.5px; color: var(--text-muted); }

    /* ── ALERTS ── */
    .alert-vin {
        display: flex; align-items: flex-start; gap: 12px;
        border: none; border-radius: var(--radius-lg);
        padding: 14px 18px; margin-bottom: 20px;
        animation: fadeUp .3s ease;
    }
    .alert-vin .alert-ico { font-size: 16px; flex-shrink: 0; margin-top: 1px; }
    .alert-vin-success { background: var(--vin-green-soft); color: #065F46; border-left: 4px solid var(--vin-green); }
    .alert-vin-danger  { background: var(--vin-red-soft);   color: #991B1B; border-left: 4px solid var(--vin-red); }
    .alert-vin strong { font-weight: 700; }

    /* Unit tag */
    .unit-tag {
        background: var(--vin-teal-soft);
        color: var(--vin-teal);
        font-size: 11px; font-weight: 700;
        padding: 3px 10px; border-radius: 6px;
        white-space: nowrap;
    }

    /* Responsive */
    @media (max-width: 768px) {
        .page-banner { flex-direction: column; gap: 16px; }
        .banner-stats { flex-wrap: wrap; }
        .stat-pill { flex: 1 1 120px; }
        .search-box { width: 100%; }
        .table-card-header { flex-direction: column; align-items: flex-start; }
    }
</style>

<div class="content-body">
<div class="container-fluid page-wrap">

    <!-- ── ALERTS ──────────────────────────────── -->
    <c:if test="${not empty sessionScope.success}">
        <div class="alert-vin alert-vin-success alert-dismissible fade show" role="alert">
            <span class="alert-ico"><i class="fas fa-check-circle"></i></span>
            <div><strong>Thành công!</strong> ${sessionScope.success}</div>
            <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
        </div>
        <c:remove var="success" scope="session"/>
    </c:if>
    <c:if test="${not empty requestScope.error}">
        <div class="alert-vin alert-vin-danger alert-dismissible fade show" role="alert">
            <span class="alert-ico"><i class="fas fa-exclamation-triangle"></i></span>
            <div><strong>Lỗi!</strong> ${requestScope.error}</div>
            <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
        </div>
    </c:if>

    <!-- ── PAGE BANNER ──────────────────────────── -->
    <div class="page-banner">
        <div class="banner-left">
            <div class="banner-icon-wrap"><i class="fas fa-pills"></i></div>
            <h1 class="banner-title">Danh mục Thuốc</h1>
            <p class="banner-sub">Quản lý toàn bộ thuốc & vật tư y tế trong hệ thống</p>
        </div>
        <div class="banner-stats">
            <div class="stat-pill">
                <div class="stat-pill-num">${danhSachThuoc.size()}</div>
                <div class="stat-pill-label">Tổng thuốc</div>
            </div>
            <div class="stat-pill">
                <div class="stat-pill-num" id="inStockCount">—</div>
                <div class="stat-pill-label">Còn hàng</div>
            </div>
            <div class="stat-pill">
                <div class="stat-pill-num" id="outStockCount">—</div>
                <div class="stat-pill-label">Hết hàng</div>
            </div>
        </div>
    </div>

    <!-- ── FORM THÊM THUỐC ──────────────────────── -->
    <div class="form-card">
        <div class="form-card-header">
            <div class="form-card-icon"><i class="fas fa-plus"></i></div>
            <h5 class="form-card-title">Thêm thuốc mới vào danh mục</h5>
        </div>
        <div class="form-card-body">
            <form action="DanhMucThuocServlet" method="post" id="formThuoc">
                <input type="hidden" name="action" value="insert">

                <div class="row g-3 align-items-end">
                    <!-- Tên thuốc -->
                    <div class="col-xl-4 col-lg-4 col-md-6">
                        <label class="form-label-vin">Tên thuốc <span class="field-required">*</span></label>
                        <input type="text" name="tenThuoc" class="form-control-vin required-field"
                               required placeholder="VD: Paracetamol 500mg">
                    </div>

                    <!-- Hoạt chất -->
                    <div class="col-xl-3 col-lg-3 col-md-6">
                        <label class="form-label-vin">Hoạt chất</label>
                        <input type="text" name="hoatChat" class="form-control-vin"
                               placeholder="VD: Paracetamol">
                    </div>

                    <!-- Đơn vị -->
                    <div class="col-xl-1 col-lg-2 col-md-4">
                        <label class="form-label-vin">Đơn vị</label>
                        <input type="text" name="donViTinh" class="form-control-vin"
                               placeholder="Viên">
                    </div>

                    <!-- Đơn giá -->
                    <div class="col-xl-2 col-lg-2 col-md-4">
                        <label class="form-label-vin">Đơn giá (VNĐ) <span class="field-required">*</span></label>
                        <input type="number" name="donGia" class="form-control-vin required-field"
                               min="0" step="500" required placeholder="0">
                    </div>

                    <!-- Tồn kho -->
                    <div class="col-xl-1 col-lg-1 col-md-4">
                        <label class="form-label-vin">Tồn kho</label>
                        <input type="number" name="soLuongTon" class="form-control-vin"
                               min="0" value="0">
                    </div>

                    <!-- Submit -->
                    <div class="col-xl-1 col-lg-12">
                        <button type="submit" class="btn-add w-100" style="white-space:nowrap">
                            <i class="fas fa-save"></i> Lưu thuốc
                        </button>
                    </div>
                </div>
            </form>
        </div>
    </div>

    <!-- ── DANH SÁCH THUỐC ──────────────────────── -->
    <div class="table-card">
        <div class="table-card-header">
            <div class="table-title-row">
                <div class="table-title-icon"><i class="fas fa-list-ul"></i></div>
                <h5 class="table-card-title">Danh sách thuốc</h5>
                <span class="table-count-badge">${danhSachThuoc.size()} thuốc</span>
            </div>

            <div class="search-wrap">
                <input type="text" id="searchInput" class="search-box"
                       placeholder="Tìm tên thuốc, hoạt chất…" oninput="filterTable(this.value)">
            </div>
        </div>

        <div class="table-responsive">
            <table class="vin-table" id="drugTable">
                <thead>
                    <tr>
                        <th>Mã</th>
                        <th>Tên thuốc / Hoạt chất</th>
                        <th>Đơn vị</th>
                        <th class="text-end">Đơn giá</th>
                        <th class="text-center">Tồn kho</th>
                        <th class="text-center">Thao tác</th>
                    </tr>
                </thead>
                <tbody id="tableBody">
                    <c:forEach var="thuoc" items="${danhSachThuoc}" varStatus="st">
                        <tr class="drug-row"
                            data-name="${thuoc.tenThuoc}"
                            data-chat="${thuoc.hoatChat}"
                            data-stock="${thuoc.soLuongTon}">

                            <td><span class="col-id">#${thuoc.maThuoc}</span></td>

                            <td>
                                <div class="drug-name">${thuoc.tenThuoc}</div>
                                <c:if test="${not empty thuoc.hoatChat}">
                                    <div class="drug-sub"><i class="fas fa-atom" style="font-size:10px;margin-right:4px;opacity:.5"></i>${thuoc.hoatChat}</div>
                                </c:if>
                            </td>

                            <td>
                                <c:choose>
                                    <c:when test="${not empty thuoc.donViTinh}">
                                        <span class="unit-tag">${thuoc.donViTinh}</span>
                                    </c:when>
                                    <c:otherwise><span style="color:var(--text-muted)">—</span></c:otherwise>
                                </c:choose>
                            </td>

                            <td class="text-end">
                                <div class="price-val">
                                    <fmt:formatNumber value="${thuoc.donGia}" type="number" groupingUsed="true"/>
                                </div>
                                <div class="price-unit">đồng</div>
                            </td>

                            <td class="text-center">
                                <c:choose>
                                    <c:when test="${thuoc.soLuongTon == 0}">
                                        <span class="stock-badge stock-out">
                                            <i class="fas fa-times-circle"></i> Hết hàng
                                        </span>
                                    </c:when>
                                    <c:when test="${thuoc.soLuongTon < 20}">
                                        <span class="stock-badge stock-low">
                                            <i class="fas fa-exclamation-circle"></i> ${thuoc.soLuongTon}
                                        </span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="stock-badge stock-ok">
                                            <i class="fas fa-check-circle"></i> ${thuoc.soLuongTon}
                                        </span>
                                    </c:otherwise>
                                </c:choose>
                            </td>

                            <td class="text-center">
                                <div class="action-group" style="justify-content:center">
                                    <a href="DanhMucThuocServlet?action=edit&maThuoc=${thuoc.maThuoc}"
                                       class="btn-action btn-edit">
                                        <i class="fas fa-pen"></i> Sửa
                                    </a>
                                    <a href="DanhMucThuocServlet?action=delete&maThuoc=${thuoc.maThuoc}"
                                       class="btn-action btn-del"
                                       onclick="return confirmDelete('${thuoc.tenThuoc}')">
                                        <i class="fas fa-trash"></i> Xóa
                                    </a>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>

                    <c:if test="${empty danhSachThuoc}">
                        <tr id="emptyRow">
                            <td colspan="6">
                                <div class="empty-state">
                                    <div class="empty-icon"><i class="fas fa-prescription-bottle-alt"></i></div>
                                    <div class="empty-title">Chưa có thuốc nào trong danh mục</div>
                                    <div class="empty-sub">Hãy thêm thuốc mới bằng form bên trên để bắt đầu.</div>
                                </div>
                            </td>
                        </tr>
                    </c:if>
                </tbody>
            </table>
        </div>
    </div>

</div><!-- /.container-fluid -->
</div><!-- /.content-body -->

<script>
    // ── Confirm delete ──
    function confirmDelete(name) {
        return confirm(`Bạn có chắc muốn xóa thuốc "${name}" không?\nHành động này không thể hoàn tác.`);
    }

    // ── Live search ──
    function filterTable(q) {
        const rows = document.querySelectorAll('.drug-row');
        const kw = q.toLowerCase().trim();
        let visible = 0;
        rows.forEach(r => {
            const match = r.dataset.name.toLowerCase().includes(kw) ||
                          r.dataset.chat.toLowerCase().includes(kw);
            r.style.display = match ? '' : 'none';
            if (match) visible++;
        });
        // Show empty row if no results
        let noResult = document.getElementById('noResultRow');
        if (visible === 0 && kw) {
            if (!noResult) {
                noResult = document.createElement('tr');
                noResult.id = 'noResultRow';
                noResult.innerHTML = `<td colspan="6"><div class="empty-state">
                    <div class="empty-icon" style="background:var(--vin-amber-soft);color:var(--vin-amber)"><i class="fas fa-search"></i></div>
                    <div class="empty-title">Không tìm thấy thuốc phù hợp</div>
                    <div class="empty-sub">Thử từ khóa khác hoặc kiểm tra chính tả.</div>
                </div></td>`;
                document.getElementById('tableBody').appendChild(noResult);
            }
        } else if (noResult) {
            noResult.remove();
        }
    }

    // ── Count in-stock / out-of-stock ──
    document.addEventListener('DOMContentLoaded', () => {
        const rows = document.querySelectorAll('.drug-row');
        let inStock = 0, outStock = 0;
        rows.forEach(r => {
            const s = parseInt(r.dataset.stock) || 0;
            s > 0 ? inStock++ : outStock++;
        });
        document.getElementById('inStockCount').textContent = inStock;
        document.getElementById('outStockCount').textContent = outStock;
    });

    // ── Form validation micro-UX ──
    document.getElementById('formThuoc').addEventListener('submit', function(e) {
        const required = this.querySelectorAll('[required]');
        let ok = true;
        required.forEach(f => {
            if (!f.value.trim()) {
                f.style.borderColor = 'var(--vin-red)';
                f.style.boxShadow = '0 0 0 3px rgba(239,68,68,.12)';
                ok = false;
            } else {
                f.style.borderColor = '';
                f.style.boxShadow = '';
            }
        });
        if (!ok) e.preventDefault();
    });
</script>

<jsp:include page="footer.jsp" />
