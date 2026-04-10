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

    .hen-page { font-family: 'Plus Jakarta Sans', sans-serif; }
    .hen-wrap  { /* uses content-body padding from header */ }

    /* ===== HERO ===== */
    .hen-hero {
        background: linear-gradient(135deg, #0a4f8a 0%, #1e6b8a 100%);
        border-radius: 16px; padding: 24px 28px; margin-bottom: 20px;
        display: flex; align-items: center; justify-content: space-between;
        position: relative; overflow: hidden;
    }
    .hen-hero::before {
        content: ''; position: absolute; top: -40px; right: -30px;
        width: 180px; height: 180px; background: rgba(255,255,255,0.05); border-radius: 50%;
    }
    .hen-hero::after {
        content: ''; position: absolute; bottom: -60px; right: 100px;
        width: 220px; height: 220px; background: rgba(255,255,255,0.03); border-radius: 50%;
    }
    .hen-hero-left { position: relative; z-index: 1; }
    .hen-hero-badge {
        display: inline-flex; align-items: center; gap: 5px;
        background: rgba(255,255,255,0.14); color: #bae6fd;
        font-size: 0.7rem; font-weight: 700; text-transform: uppercase;
        letter-spacing: 0.1em; padding: 4px 11px; border-radius: 20px; margin-bottom: 8px;
    }
    .hen-hero h1 { color: white; font-size: 1.5rem; font-weight: 800; margin: 0 0 4px; }
    .hen-hero p  { color: rgba(255,255,255,0.6); font-size: 0.84rem; margin: 0; }
    .hen-hero-right { position: relative; z-index: 1; flex-shrink: 0; }
    .btn-back-hero {
        display: inline-flex; align-items: center; gap: 7px;
        background: rgba(255,255,255,0.12); color: white;
        padding: 9px 18px; border-radius: 10px; font-size: 0.85rem; font-weight: 600;
        text-decoration: none; border: 1px solid rgba(255,255,255,0.2); transition: all 0.2s;
    }
    .btn-back-hero:hover { background: rgba(255,255,255,0.22); color: white; transform: translateX(-2px); }

    /* ===== STAT ROW ===== */
    .stat-row { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; margin-bottom: 18px; }
    .stat-card {
        background: white; border-radius: 12px; padding: 14px 18px;
        box-shadow: 0 1px 3px rgba(0,0,0,0.06), 0 4px 12px rgba(0,0,0,0.03);
        display: flex; align-items: center; gap: 12px;
        transition: transform 0.15s;
    }
    .stat-card:hover { transform: translateY(-2px); }
    .stat-ico { width: 40px; height: 40px; border-radius: 10px; display: flex; align-items: center; justify-content: center; font-size: 1rem; flex-shrink: 0; }
    .stat-ico.blue   { background: #eff6ff; color: #2563eb; }
    .stat-ico.green  { background: #f0fdf4; color: #059669; }
    .stat-ico.orange { background: #fff7ed; color: #ea580c; }
    .stat-ico.gray   { background: #f8fafc; color: #64748b; }
    .stat-num { font-size: 1.5rem; font-weight: 800; color: #111827; line-height: 1; }
    .stat-lbl { font-size: 0.72rem; color: #9ca3af; font-weight: 500; margin-top: 2px; }

    /* ===== FILTER CARD ===== */
    .filter-card {
        background: white; border-radius: 12px; padding: 16px 20px;
        box-shadow: 0 1px 3px rgba(0,0,0,0.06); margin-bottom: 16px;
    }
    .filter-inner { display: flex; gap: 10px; flex-wrap: wrap; align-items: flex-end; }
    .fg { display: flex; flex-direction: column; gap: 4px; }
    .fg label { font-size: 0.7rem; font-weight: 700; color: #9ca3af; text-transform: uppercase; letter-spacing: 0.07em; }
    .fg input, .fg select {
        padding: 8px 12px; border: 1.5px solid #e5e7eb; border-radius: 8px;
        font-size: 0.88rem; font-family: 'Plus Jakarta Sans', sans-serif;
        background: #fafafa; outline: none; color: #374151;
        transition: border-color 0.2s, background 0.2s;
    }
    .fg input:focus, .fg select:focus { border-color: #0a4f8a; background: white; box-shadow: 0 0 0 3px rgba(10,79,138,0.08); }
    .fg input[type="text"] { min-width: 220px; }
    .fg-divider { width: 1px; background: #f3f4f6; align-self: stretch; }
    .btn-f { padding: 8px 18px; border: none; border-radius: 8px; cursor: pointer; font-size: 0.85rem; font-weight: 600; transition: all 0.18s; text-decoration: none; display: inline-flex; align-items: center; gap: 6px; font-family: 'Plus Jakarta Sans', sans-serif; }
    .btn-f-primary { background: #0a4f8a; color: white; }
    .btn-f-primary:hover { background: #093e6e; color: white; }
    .btn-f-ghost { background: #f3f4f6; color: #6b7280; border: 1.5px solid #e5e7eb; }
    .btn-f-ghost:hover { background: #e5e7eb; color: #374151; }

    /* ===== TABLE CARD ===== */
    .tbl-card {
        background: white; border-radius: 14px;
        box-shadow: 0 1px 3px rgba(0,0,0,0.06), 0 4px 16px rgba(0,0,0,0.03);
        overflow: hidden;
    }
    .tbl-head-bar {
        padding: 14px 20px; border-bottom: 1px solid #f3f4f6;
        display: flex; justify-content: space-between; align-items: center;
    }
    .tbl-head-bar h2 { font-size: 0.92rem; font-weight: 700; color: #111827; margin: 0; display: flex; align-items: center; gap: 8px; }
    .count-pill { background: #eff6ff; color: #1d4ed8; padding: 3px 11px; border-radius: 20px; font-size: 0.73rem; font-weight: 700; font-family: 'JetBrains Mono', monospace; }

    /* ===== TABLE ===== */
    .hen-tbl { width: 100%; border-collapse: collapse; }
    .hen-tbl thead tr { background: #f8fafc; }
    .hen-tbl th { padding: 10px 14px; text-align: left; font-size: 0.68rem; font-weight: 700; color: #9ca3af; text-transform: uppercase; letter-spacing: 0.07em; border-bottom: 1px solid #e5e7eb; white-space: nowrap; }
    .hen-tbl td { padding: 13px 14px; border-bottom: 1px solid #f3f4f6; vertical-align: middle; font-size: 0.875rem; }
    .hen-tbl tr:last-child td { border-bottom: none; }
    .hen-tbl tbody tr { transition: background 0.1s; }
    .hen-tbl tbody tr:hover td { background: #f8faff; }

    /* ===== TIME CELL ===== */
    .time-cell .t-time {
        font-family: 'JetBrains Mono', monospace;
        font-size: 1.05rem; font-weight: 700; color: #0a4f8a;
        display: flex; align-items: center; gap: 6px;
    }
    .time-cell .t-date { font-size: 0.75rem; color: #9ca3af; margin-top: 3px; }
    .time-dot { width: 8px; height: 8px; border-radius: 50%; background: #0a4f8a; flex-shrink: 0; }

    /* ===== PATIENT CELL ===== */
    .pt-cell .pt-name { font-weight: 700; color: #111827; }
    .pt-cell .pt-meta { display: flex; align-items: center; gap: 6px; margin-top: 3px; }
    .pt-id { font-family: 'JetBrains Mono', monospace; font-size: 0.72rem; background: #f5f3ff; color: #6d28d9; padding: 2px 7px; border-radius: 6px; font-weight: 600; }
    .pt-info { font-size: 0.75rem; color: #9ca3af; }

    /* ===== SERVICE CELL ===== */
    .svc-cell .svc-dept { font-weight: 700; color: #0a4f8a; font-size: 0.88rem; }
    .svc-cell .svc-doc  { font-size: 0.75rem; color: #9ca3af; margin-top: 2px; font-style: italic; }

    /* ===== PURPOSE CELL ===== */
    .purpose-txt { font-size: 0.82rem; color: #6b7280; max-width: 180px; }

    /* ===== BADGE CELL ===== */
    .badge-chips { display: flex; flex-direction: column; gap: 4px; }
    .chip { display: inline-block; padding: 3px 9px; border-radius: 20px; font-size: 0.7rem; font-weight: 700; }
    .chip-group  { background: #f5f3ff; color: #6d28d9; }
    .chip-type   { background: #f0fdfa; color: #0d9488; }

    /* ===== STATUS BADGES ===== */
    .bdg { display: inline-flex; align-items: center; gap: 5px; padding: 4px 11px; border-radius: 20px; font-size: 0.72rem; font-weight: 700; white-space: nowrap; }
    .bdg::before { content: ''; width: 6px; height: 6px; border-radius: 50%; flex-shrink: 0; }
    .bdg-new    { background: #eff6ff; color: #1d4ed8; }
    .bdg-new::before    { background: #3b82f6; }
    .bdg-recv   { background: #ecfdf5; color: #065f46; }
    .bdg-recv::before   { background: #10b981; }
    .bdg-done   { background: #fff7ed; color: #9a3412; }
    .bdg-done::before   { background: #f97316; }
    .bdg-other  { background: #f8fafc; color: #64748b; }
    .bdg-other::before  { background: #94a3b8; }

    /* ===== ACTION BUTTONS ===== */
    .act-cell { display: flex; gap: 6px; align-items: center; }
    .btn-recv {
        display: inline-flex; align-items: center; gap: 5px;
        padding: 6px 14px; background: #0a4f8a; color: white;
        border: none; border-radius: 8px; font-size: 0.8rem; font-weight: 700;
        text-decoration: none; cursor: pointer; transition: all 0.18s;
        font-family: 'Plus Jakarta Sans', sans-serif;
        box-shadow: 0 2px 6px rgba(10,79,138,0.25);
    }
    .btn-recv:hover { background: #093e6e; color: white; transform: translateY(-1px); box-shadow: 0 4px 12px rgba(10,79,138,0.3); }
    .btn-done {
        display: inline-flex; align-items: center; gap: 5px;
        padding: 6px 14px; background: #f3f4f6; color: #9ca3af;
        border: 1px solid #e5e7eb; border-radius: 8px; font-size: 0.8rem; font-weight: 600;
        cursor: not-allowed; font-family: 'Plus Jakarta Sans', sans-serif;
    }
    .btn-print {
        width: 30px; height: 30px; border-radius: 8px;
        background: #f8fafc; color: #9ca3af; border: 1px solid #e5e7eb;
        display: flex; align-items: center; justify-content: center;
        font-size: 0.78rem; text-decoration: none; transition: all 0.18s;
    }
    .btn-print:hover { background: #0a4f8a; color: white; border-color: #0a4f8a; }

    /* ===== EMPTY STATE ===== */
    .empty-box { text-align: center; padding: 70px 20px; }
    .empty-ico { width: 70px; height: 70px; background: #f1f5f9; border-radius: 18px; display: flex; align-items: center; justify-content: center; font-size: 1.8rem; margin: 0 auto 14px; }
    .empty-box h3 { font-size: 0.95rem; font-weight: 700; color: #374151; margin: 0 0 5px; }
    .empty-box p  { font-size: 0.82rem; color: #9ca3af; margin: 0; }
</style>

            <%-- ===== NỘI DUNG ===== --%>
            <div class="hen-page">

                <%-- Hero --%>
                <div class="hen-hero">
                    <div class="hen-hero-left">
                        <div class="hen-hero-badge"><i class="fas fa-calendar-check"></i> Lịch hẹn</div>
                        <h1>Quản Lý Lịch Hẹn Khám</h1>
                        <p>Theo dõi và xử lý các cuộc hẹn khám bệnh</p>
                    </div>
                    <div class="hen-hero-right">
                        <a href="BenhNhanServlet" class="btn-back-hero">
                            <i class="fas fa-arrow-left"></i> Quay lại tiếp nhận
                        </a>
                    </div>
                </div>

                <%-- Stat cards --%>
                <div class="stat-row">
                    <div class="stat-card">
                        <div class="stat-ico blue"><i class="fas fa-calendar-alt"></i></div>
                        <div>
                            <div class="stat-num">${danhSachHen.size()}</div>
                            <div class="stat-lbl">Tổng lịch hẹn</div>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-ico orange"><i class="fas fa-hourglass-half"></i></div>
                        <div>
                            <div class="stat-num">
                                <c:set var="soMoi" value="0"/>
                                <c:forEach var="hk" items="${danhSachHen}">
                                    <c:if test="${hk.trangThai == 'moi'}"><c:set var="soMoi" value="${soMoi + 1}"/></c:if>
                                </c:forEach>
                                ${soMoi}
                            </div>
                            <div class="stat-lbl">Chờ tiếp nhận</div>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-ico green"><i class="fas fa-check-circle"></i></div>
                        <div>
                            <div class="stat-num">
                                <c:set var="soDone" value="0"/>
                                <c:forEach var="hk" items="${danhSachHen}">
                                    <c:if test="${hk.trangThai == 'DaNhan' or hk.trangThai == 'DaKham'}">
                                        <c:set var="soDone" value="${soDone + 1}"/>
                                    </c:if>
                                </c:forEach>
                                ${soDone}
                            </div>
                            <div class="stat-lbl">Đã xử lý</div>
                        </div>
                    </div>
                    <div class="stat-card">
                        <div class="stat-ico gray"><i class="fas fa-filter"></i></div>
                        <div>
                            <div class="stat-num" style="font-size:0.9rem;color:#9ca3af;font-weight:600;padding-top:4px">
                                <c:choose>
                                    <c:when test="${not empty tuNgay}">${tuNgay}</c:when>
                                    <c:otherwise>Tất cả</c:otherwise>
                                </c:choose>
                            </div>
                            <div class="stat-lbl">Bộ lọc ngày</div>
                        </div>
                    </div>
                </div>

                <%-- Filter --%>
                <div class="filter-card">
                    <form method="get" action="DanhSachHenKhamServlet">
                        <div class="filter-inner">
                            <div class="fg">
                                <label><i class="fas fa-calendar-alt" style="margin-right:3px"></i>Từ ngày</label>
                                <input type="date" name="tuNgay" value="${tuNgay}">
                            </div>
                            <div class="fg">
                                <label><i class="fas fa-calendar-alt" style="margin-right:3px"></i>Đến ngày</label>
                                <input type="date" name="denNgay" value="${denNgay}">
                            </div>
                            <div class="fg-divider"></div>
                            <div class="fg" style="flex:1;min-width:200px">
                                <label><i class="fas fa-search" style="margin-right:3px"></i>Tìm kiếm</label>
                                <input type="text" name="keyword"
                                       placeholder="Tên bệnh nhân hoặc mã hẹn..."
                                       value="${keyword}"
                                       style="width:100%">
                            </div>
                            <div style="display:flex;gap:8px;margin-left:auto">
                                <a href="DanhSachHenKhamServlet" class="btn-f btn-f-ghost">
                                    <i class="fas fa-redo-alt"></i> Đặt lại
                                </a>
                                <button type="submit" class="btn-f btn-f-primary">
                                    <i class="fas fa-search"></i> Lọc
                                </button>
                            </div>
                        </div>
                    </form>
                </div>

                <%-- Table --%>
                <div class="tbl-card">
                    <div class="tbl-head-bar">
                        <h2>
                            <i class="fas fa-list-ul" style="color:#9ca3af;font-size:0.85rem"></i>
                            Danh sách cuộc hẹn
                        </h2>
                        <span class="count-pill">${danhSachHen.size()} hẹn</span>
                    </div>

                    <c:choose>
                        <c:when test="${empty danhSachHen}">
                            <div class="empty-box">
                                <div class="empty-ico">📅</div>
                                <h3>Không tìm thấy lịch hẹn nào</h3>
                                <p>Thay đổi bộ lọc hoặc kiểm tra lại ngày</p>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div style="overflow-x:auto">
                            <table class="hen-tbl">
                                <thead>
                                    <tr>
                                        <th style="padding-left:18px">#</th>
                                        <th>Thời gian</th>
                                        <th>Bệnh nhân</th>
                                        <th>Khoa / Bác sĩ</th>
                                        <th>Mục đích khám</th>
                                        <th>Nhóm / Hình thức</th>
                                        <th>Trạng thái</th>
                                        <th class="text-center">In</th>
                                        <th>Thao tác</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <c:forEach items="${danhSachHen}" var="hk" varStatus="stt">
                                    <tr>
                                        <td style="padding-left:18px;color:#d1d5db;font-family:'JetBrains Mono',monospace;font-size:0.75rem">
                                            ${stt.index + 1}
                                        </td>

                                        <%-- Thời gian --%>
                                        <td>
                                            <div class="time-cell">
                                                <div class="t-time">
                                                    <span class="time-dot"></span>
                                                    ${hk.thoiGianHen != null ? hk.thoiGianHen : '--:--'}
                                                </div>
                                                <div class="t-date">
                                                    <i class="fas fa-calendar me-1"></i>${hk.ngayHen}
                                                </div>
                                            </div>
                                        </td>

                                        <%-- Bệnh nhân --%>
                                        <td>
                                            <div class="pt-cell">
                                                <div class="pt-name">${hk.hoTen}</div>
                                                <div class="pt-meta">
                                                    <span class="pt-id">BN#${hk.maBenhNhan}</span>
                                                    <span class="pt-info">${hk.gioiTinh} · ${hk.ngaySinh}</span>
                                                </div>
                                            </div>
                                        </td>

                                        <%-- Khoa / Bác sĩ --%>
                                        <td>
                                            <div class="svc-cell">
                                                <div class="svc-dept">
                                                    <i class="fas fa-hospital-alt me-1" style="font-size:0.75rem"></i>
                                                    ${not empty hk.tenKhoa ? hk.tenKhoa : 'Chưa chọn khoa'}
                                                </div>
                                                <div class="svc-doc">
                                                    BS: ${not empty hk.tenBacSi ? hk.tenBacSi : 'Chỉ định sau'}
                                                </div>
                                            </div>
                                        </td>

                                        <%-- Mục đích --%>
                                        <td>
                                            <div class="purpose-txt">
                                                <c:choose>
                                                    <c:when test="${not empty hk.mucDichKham and hk.mucDichKham.length() > 35}">
                                                        ${hk.mucDichKham.substring(0, 35)}…
                                                    </c:when>
                                                    <c:when test="${not empty hk.mucDichKham}">
                                                        ${hk.mucDichKham}
                                                    </c:when>
                                                    <c:otherwise><span style="color:#d1d5db">—</span></c:otherwise>
                                                </c:choose>
                                            </div>
                                        </td>

                                        <%-- Nhóm / Hình thức --%>
                                        <td>
                                            <div class="badge-chips">
                                                <span class="chip chip-group">
                                                    ${not empty hk.nhomBenhNhan ? hk.nhomBenhNhan : 'Thường'}
                                                </span>
                                                <span class="chip chip-type">
                                                    ${not empty hk.hinhThuc ? hk.hinhThuc : 'Ngoại trú'}
                                                </span>
                                            </div>
                                        </td>

                                        <%-- Trạng thái --%>
                                        <td>
                                            <c:choose>
                                                <c:when test="${hk.trangThai == 'moi'}">
                                                    <span class="bdg bdg-new">Mới tạo</span>
                                                </c:when>
                                                <c:when test="${hk.trangThai == 'DaNhan'}">
                                                    <span class="bdg bdg-recv">Đã tiếp nhận</span>
                                                </c:when>
                                                <c:when test="${hk.trangThai == 'DaKham'}">
                                                    <span class="bdg bdg-done">Đã khám</span>
                                                </c:when>
                                                <c:otherwise>
                                                    <span class="bdg bdg-other">${hk.trangThai}</span>
                                                </c:otherwise>
                                            </c:choose>
                                        </td>

                                        <%-- In phiếu --%>
                                        <td style="text-align:center">
                                            <a href="in_phieu_hen.jsp?maHen=${hk.maCuocHen}"
                                               target="_blank" class="btn-print" title="In phiếu hẹn">
                                                <i class="fas fa-print"></i>
                                            </a>
                                        </td>

                                        <%-- Thao tác --%>
                                        <td>
                                            <div class="act-cell">
                                                <c:choose>
                                                    <c:when test="${hk.trangThai == 'moi'}">
                                                        <a href="NhanKhamServlet?maBN=${hk.maBenhNhan}&maHen=${hk.maCuocHen}"
                                                           class="btn-recv">
                                                            <i class="fas fa-sign-in-alt"></i> Tiếp nhận
                                                        </a>
                                                    </c:when>
                                                    <c:otherwise>
                                                        <span class="btn-done">
                                                            <i class="fas fa-check-double"></i> Xong
                                                        </span>
                                                    </c:otherwise>
                                                </c:choose>
                                            </div>
                                        </td>
                                    </tr>
                                    </c:forEach>
                                </tbody>
                            </table>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>

            </div><%-- end hen-page --%>

        </div><%-- đóng content-body --%>
    </div><%-- đóng main-wrapper --%>

</body>
</html>
