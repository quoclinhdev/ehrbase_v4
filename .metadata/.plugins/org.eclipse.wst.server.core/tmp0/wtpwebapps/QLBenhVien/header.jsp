<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="util.PermissionHelper" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%
    if (session.getAttribute("hoTen") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    String fullName   = (String) session.getAttribute("hoTen");
    String role       = (String) session.getAttribute("vaiTro");
    String avatarChar = (fullName != null && !fullName.isEmpty())
                        ? fullName.substring(0,1).toUpperCase() : "U";
    String cur        = request.getParameter("page")      != null ? request.getParameter("page")      : "";
    String pageTitle  = request.getParameter("pageTitle") != null ? request.getParameter("pageTitle") : "Hệ thống";
    String ctx        = request.getContextPath();
%>
<%!
    /* ── Helpers tạo class và href cho từng mục menu ── */

    // Dựa vào permission code (TIEP_NHAN, KHAM_BENH, ...)
    private String cls(jakarta.servlet.http.HttpSession s, String perm, String page, String cur) {
        boolean ok = util.PermissionHelper.canAccess(s, perm);
        return (ok ? "nav-link" : "nav-link nav-disabled") + (page.equals(cur) ? " active" : "");
    }
    private String href(jakarta.servlet.http.HttpSession s, String perm, String url) {
        return util.PermissionHelper.canAccess(s, perm) ? url : "#";
    }
    private String tip(jakarta.servlet.http.HttpSession s, String perm) {
        return util.PermissionHelper.canAccess(s, perm) ? "" : "Không có quyền truy cập";
    }

    // Dựa vào isAdmin (nhóm Quản Trị Hệ Thống)
    private String clsA(jakarta.servlet.http.HttpSession s, String page, String cur) {
        boolean ok = util.PermissionHelper.isAdmin(s);
        return (ok ? "nav-link" : "nav-link nav-disabled") + (page.equals(cur) ? " active" : "");
    }
    private String hrefA(jakarta.servlet.http.HttpSession s, String url) {
        return util.PermissionHelper.isAdmin(s) ? url : "#";
    }
    private String tipA(jakarta.servlet.http.HttpSession s) {
        return util.PermissionHelper.isAdmin(s) ? "" : "Chỉ Quản Trị Hệ Thống được truy cập";
    }
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MekongMec HIS | <%= pageTitle %></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css" rel="stylesheet">
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <style>
        :root {
            --blue:     #0f4c81;
            --blue-dk:  #093155;
            --gold:     #cfa05a;
            --sb-w:     260px;
            --sb-col:   72px;
            --hh:       68px;
            --sh:       0 4px 20px rgba(0,0,0,.07);
            --tr:       all .3s cubic-bezier(.4,0,.2,1);
        }
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
        body { font-family: 'Inter', sans-serif; background: #f3f6f9; overflow-x: hidden; }

        /* ═══════════════ SIDEBAR ═══════════════ */
        .sidebar {
            width: var(--sb-w); position: fixed; top: 0; left: 0; bottom: 0; z-index: 1000;
            background: linear-gradient(160deg, var(--blue) 0%, var(--blue-dk) 100%);
            display: flex; flex-direction: column;
            transition: var(--tr); box-shadow: 4px 0 16px rgba(0,0,0,.12);
        }
        .sidebar.collapsed { width: var(--sb-col); }

        .brand-box {
            height: 100px; position: relative;
            display: flex; flex-direction: column; align-items: center; justify-content: center;
            padding: 10px; overflow: hidden; white-space: nowrap;
            background: rgba(0,0,0,.12); border-bottom: 1px solid rgba(255,255,255,.06);
        }
        .logo-img   { max-height: 46px; object-fit: contain; }
        .brand-name { font-size: .87rem; font-weight: 700; color: #fff; margin-top: 5px; transition: var(--tr); }
        .sidebar.collapsed .brand-name { opacity: 0; pointer-events: none; transform: translateY(8px); }

        /* Nút toggle */
        .tog {
            position: absolute; right: -1px; top: 70px;
            width: 36px; height: 36px; border-radius: 50%; z-index: 1002;
            background: #fff; color: var(--blue); cursor: pointer;
            display: flex; align-items: center; justify-content: center;
            box-shadow: 0 2px 8px rgba(0,0,0,.15); border: 1px solid #e0e6ed;
            transition: var(--tr);
        }
        .tog:hover { transform: scale(1.1); background: #f0f4fb; }
        .tog i { font-size: 14px; transition: transform .4s; }
        .sidebar.collapsed .tog i { transform: rotate(180deg); }

        /* Menu scroll */
        .menu-list { flex: 1; overflow-y: auto; overflow-x: hidden; padding-top: 8px; }
        .menu-list::-webkit-scrollbar { width: 3px; }
        .menu-list::-webkit-scrollbar-thumb { background: rgba(255,255,255,.1); border-radius: 2px; }

        .menu-cat {
            padding: 14px 22px 5px; font-size: 10px; font-weight: 700;
            letter-spacing: 1.2px; text-transform: uppercase;
            color: rgba(255,255,255,.4); white-space: nowrap; transition: var(--tr);
        }
        .sidebar.collapsed .menu-cat { opacity: 0; height: 0; padding: 0; overflow: hidden; }

        /* ── Nav link bình thường ── */
        .nav-link {
            display: flex; align-items: center; padding: 11px 22px;
            color: rgba(255,255,255,.78) !important; text-decoration: none !important;
            border-left: 4px solid transparent; margin-bottom: 2px; white-space: nowrap;
            transition: var(--tr); border-radius: 0 6px 6px 0; position: relative;
        }
        .nav-link i { min-width: 26px; font-size: .93rem; text-align: center; }
        .nav-text   { margin-left: 13px; font-size: .84rem; font-weight: 500; transition: var(--tr); }
        .sidebar.collapsed .nav-text { opacity: 0; pointer-events: none; }

        .nav-link:hover { background: rgba(255,255,255,.13); color: #fff !important; padding-left: 27px; }
        .sidebar.collapsed .nav-link:hover { padding-left: 22px; }
        .nav-link.active {
            background: rgba(255,255,255,.14); color: #fff !important;
            border-left-color: var(--gold); font-weight: 600;
        }

        /* ════════════════════════════════════════
           NAV-DISABLED: mờ + không click được
        ════════════════════════════════════════ */
        .nav-link.nav-disabled {
            opacity: .28;
            cursor: not-allowed !important;
            filter: grayscale(60%);
            /* pointer-events: none bị bỏ để title tooltip vẫn hiện */
        }
        /* Icon khóa nhỏ khi sidebar mở */
        .sidebar:not(.collapsed) .nav-link.nav-disabled::after {
            content: '\f023';
            font-family: 'Font Awesome 6 Free'; font-weight: 900;
            font-size: 9px; position: absolute; right: 10px;
            top: 50%; transform: translateY(-50%);
            color: rgba(255,255,255,.5);
        }
        /* Hover: không đổi màu, không dịch chuyển */
        .nav-link.nav-disabled:hover {
            background: transparent !important;
            padding-left: 22px !important;
            color: rgba(255,255,255,.78) !important;
        }

        /* Logout */
        .logout-section { padding: 10px 0; border-top: 1px solid rgba(255,255,255,.08); background: rgba(0,0,0,.1); }
        .logout-link { color: #ffb3b3 !important; }

        /* ═══════════════ MAIN WRAPPER ═══════════════ */
        .main-wrapper { margin-left: var(--sb-w); min-height: 100vh; display: flex; flex-direction: column; transition: var(--tr); }
        .main-wrapper.expanded { margin-left: var(--sb-col); }

        /* ═══════════════ TOP HEADER ═══════════════ */
        .top-header {
            height: var(--hh); background: #fff;
            display: flex; justify-content: space-between; align-items: center;
            padding: 0 28px; box-shadow: var(--sh); position: sticky; top: 0; z-index: 900;
        }
        .burger { font-size: 20px; color: var(--blue); cursor: pointer; display: none; }

        .user-profile { display: flex; align-items: center; gap: 12px; }
        .user-info    { text-align: right; line-height: 1.3; }
        .u-name { font-weight: 600; color: var(--blue); font-size: 13.5px; }
        .u-role { font-size: 10.5px; color: #64748b; text-transform: uppercase; letter-spacing: .5px; }
        .u-avatar {
            width: 40px; height: 40px; border-radius: 50%;
            background: linear-gradient(135deg, var(--gold), #e0b46a);
            color: #fff; font-weight: 700; font-size: 17px;
            display: flex; align-items: center; justify-content: center;
            box-shadow: 0 2px 6px rgba(207,160,90,.4);
        }

        /* ═══════════════ CONTENT ═══════════════ */
        .content-body { padding: 26px; flex: 1; }

        .alert { border: none; border-radius: 8px; box-shadow: 0 2px 5px rgba(0,0,0,.05); font-size: 13.5px; }
        .alert-success { background: #f0fdf4; color: #15803d; border-left: 4px solid #15803d; }
        .alert-danger  { background: #fef2f2; color: #b91c1c; border-left: 4px solid #b91c1c; }

        .overlay { position: fixed; inset: 0; background: rgba(0,0,0,.5); z-index: 950; display: none; }

        @media (max-width: 991.98px) {
            .sidebar { transform: translateX(-100%); }
            .sidebar.mobile-open { transform: translateX(0); }
            .main-wrapper { margin-left: 0 !important; }
            .burger { display: block; }
            .overlay.active { display: block; }
            .u-name, .u-role { display: none; }
        }
    </style>
</head>
<body>

<div class="overlay" id="sbOverlay"></div>

<aside class="sidebar" id="sidebar">

    <div class="tog" onclick="toggleSB()" title="Thu gọn / Mở rộng">
        <i class="fas fa-angle-left"></i>
    </div>

    <div class="brand-box">
        <img src="https://cdn.haitrieu.com/wp-content/uploads/2023/06/Logo-Truong-Dai-hoc-Cuu-Long-MKU-1-635x402.png"
             alt="Logo" class="logo-img">
        <span class="brand-name">MEKONGMEC <span style="font-weight:300;font-size:.7rem">HIS</span></span>
    </div>

    <div class="menu-list">

        <%-- ══ Hệ thống (tất cả vào được) ══ --%>
        <div class="menu-cat">Hệ thống</div>
        <a href="<%= ctx %>/dashboard.jsp"
           class="nav-link <%= "dashboard".equals(cur)?"active":"" %>">
            <i class="fas fa-chart-line"></i>
            <span class="nav-text">Tổng quan hệ thống</span>
        </a>

        <%-- ══ Lâm sàng ══
             Quan Tri (1,5): tất cả
             Bac Si    (3,7): CHO_KHAM, KHAM_BENH, BENH_NHAN, HEN_KHAM
             Dieu Duong(4,8): TIEP_NHAN, CHO_KHAM, BENH_NHAN, HEN_KHAM
             Ban GD    (2,6): CHO_KHAM, BENH_NHAN
        --%>
        <div class="menu-cat">Lâm sàng</div>

        <a href="<%= href(session,"TIEP_NHAN", ctx+"/NhanKhamServlet?page=nhankham") %>"
           class="<%= cls(session,"TIEP_NHAN","nhankham",cur) %>"
           title="<%= tip(session,"TIEP_NHAN") %>">
            <i class="fas fa-user-plus"></i>
            <span class="nav-text">Tiếp nhận bệnh nhân</span>
        </a>

        <a href="<%= href(session,"CHO_KHAM", ctx+"/ChoKhamServlet?page=chokham") %>"
           class="<%= cls(session,"CHO_KHAM","chokham",cur) %>"
           title="<%= tip(session,"CHO_KHAM") %>">
            <i class="fas fa-clock"></i>
            <span class="nav-text">Danh sách chờ khám</span>
        </a>

        <a href="<%= href(session,"KHAM_BENH", ctx+"/KhamBenhServlet?page=khambenh") %>"
           class="<%= cls(session,"KHAM_BENH","khambenh",cur) %>"
           title="<%= tip(session,"KHAM_BENH") %>">
            <i class="fas fa-stethoscope"></i>
            <span class="nav-text">Phòng khám bệnh</span>
        </a>

        <a href="<%= href(session,"BENH_NHAN", ctx+"/BenhNhanServlet?page=benhnhan") %>"
           class="<%= cls(session,"BENH_NHAN","benhnhan",cur) %>"
           title="<%= tip(session,"BENH_NHAN") %>">
            <i class="fas fa-id-card"></i>
            <span class="nav-text">Hồ sơ bệnh nhân</span>
        </a>

        <a href="<%= href(session,"HEN_KHAM", ctx+"/DanhSachHenKhamServlet?page=henkham") %>"
           class="<%= cls(session,"HEN_KHAM","henkham",cur) %>"
           title="<%= tip(session,"HEN_KHAM") %>">
            <i class="far fa-calendar-check"></i>
            <span class="nav-text">Lịch hẹn khám</span>
        </a>

        <%-- ══ Cận lâm sàng & Thuốc ══
             Quan Tri: tất cả
             Bac Si:   THUOC (xem), CLS, KET_QUA_CLS
        --%>
        <div class="menu-cat">Cận lâm sàng &amp; Thuốc</div>

        <a href="<%= href(session,"THUOC", ctx+"/DanhMucThuocServlet?page=thuoc") %>"
           class="<%= cls(session,"THUOC","thuoc",cur) %>"
           title="<%= tip(session,"THUOC") %>">
            <i class="fas fa-pills"></i>
            <span class="nav-text">Danh mục thuốc</span>
        </a>

        <a href="<%= href(session,"CLS", ctx+"/DanhMucCLSServlet?page=cls") %>"
           class="<%= cls(session,"CLS","cls",cur) %>"
           title="<%= tip(session,"CLS") %>">
            <i class="fas fa-flask"></i>
            <span class="nav-text">Dịch vụ cận lâm sàng</span>
        </a>

        <a href="<%= href(session,"KET_QUA_CLS", ctx+"/KetQuaCLSServlet?page=ketquacls") %>"
           class="<%= cls(session,"KET_QUA_CLS","ketquacls",cur) %>"
           title="<%= tip(session,"KET_QUA_CLS") %>">
            <i class="fas fa-microscope"></i>
            <span class="nav-text">Kết quả CLS</span>
        </a>

        <%-- ══ Báo cáo ══
             Quan Tri, Bac Si, Ban GD, Dieu Duong: đều thấy (xem)
        --%>
        <div class="menu-cat">Báo cáo</div>

        <a href="<%= href(session,"BAO_CAO", ctx+"/BaoCaoServlet?page=baocao") %>"
           class="<%= cls(session,"BAO_CAO","baocao",cur) %>"
           title="<%= tip(session,"BAO_CAO") %>">
            <i class="fas fa-chart-bar"></i>
            <span class="nav-text">Báo cáo thống kê</span>
        </a>

        <%-- ══ Quản trị hệ thống ══
             CHỈ nhóm Quan Tri He Thong (ma_nhom 1, 5)
             Nhóm khác: hiện mờ + icon khóa
        --%>
        <div class="menu-cat">Quản trị hệ thống</div>

        <a href="<%= hrefA(session, ctx+"/khoa-phong?page=khoaphong") %>"
           class="<%= clsA(session,"khoaphong",cur) %>"
           title="<%= tipA(session) %>">
            <i class="fas fa-hospital"></i>
            <span class="nav-text">Quản lý Khoa/Phòng</span>
        </a>

        <a href="<%= hrefA(session, ctx+"/nhan-vien?page=nhanvien") %>"
           class="<%= clsA(session,"nhanvien",cur) %>"
           title="<%= tipA(session) %>">
            <i class="fas fa-user-md"></i>
            <span class="nav-text">Quản lý Nhân viên</span>
        </a>

        <a href="<%= hrefA(session, ctx+"/tai-khoan?page=taikhoan") %>"
           class="<%= clsA(session,"taikhoan",cur) %>"
           title="<%= tipA(session) %>">
            <i class="fas fa-user-shield"></i>
            <span class="nav-text">Quản lý Tài khoản</span>
        </a>

   <%--     <a href="<%= hrefA(session, ctx+"/phan-quyen?page=phanquyen") %>"
           class="<%= clsA(session,"phanquyen",cur) %>"
           title="<%= tipA(session) %>">
            <i class="fas fa-shield-alt"></i>
            <span class="nav-text">Phân quyền hệ thống</span>
        </a>
        --%> 

    </div><%-- /menu-list --%>

    <div class="logout-section">
        <a href="${pageContext.request.contextPath}/LogoutServlet" class="nav-link logout-link">
            <i class="fas fa-sign-out-alt"></i>
            <span class="nav-text">Đăng xuất hệ thống</span>
        </a>
    </div>

</aside>

<%-- ═══════════════ MAIN WRAPPER ═══════════════ --%>
<div class="main-wrapper" id="mainWrapper">

    <header class="top-header">
        <div class="d-flex align-items-center gap-3">
            <i class="fas fa-bars burger" id="burgerBtn"></i>
            <h6 class="m-0 fw-bold d-none d-md-block"
                style="color:var(--blue);font-size:13px;letter-spacing:.3px">
                HỆ THỐNG QUẢN LÝ THÔNG TIN BỆNH VIỆN
            </h6>
        </div>
        <div class="user-profile">
            <div class="user-info">
                <div class="u-name"><%= fullName %></div>
                <div class="u-role"><%= role %></div>
            </div>
            <div class="u-avatar"><%= avatarChar %></div>
        </div>
    </header>

    <div class="content-body">

        <c:if test="${not empty sessionScope.success}">
            <div class="alert alert-success alert-dismissible fade show mb-4" role="alert">
                <i class="fas fa-check-circle me-2"></i>${sessionScope.success}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <% session.removeAttribute("success"); %>
        </c:if>
        <c:if test="${not empty sessionScope.error}">
            <div class="alert alert-danger alert-dismissible fade show mb-4" role="alert">
                <i class="fas fa-exclamation-triangle me-2"></i>${sessionScope.error}
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <% session.removeAttribute("error"); %>
        </c:if>

    <%-- content-body & main-wrapper đóng trong footer.jsp --%>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
<script>
(function(){
    const sb      = document.getElementById('sidebar');
    const mw      = document.getElementById('mainWrapper');
    const overlay = document.getElementById('sbOverlay');
    const burger  = document.getElementById('burgerBtn');

    /* Desktop collapse */
    window.toggleSB = function(){
        sb.classList.toggle('collapsed');
        mw.classList.toggle('expanded');
        localStorage.setItem('sb_col', sb.classList.contains('collapsed') ? '1':'0');
    };
    if(localStorage.getItem('sb_col')==='1'){
        sb.classList.add('collapsed'); mw.classList.add('expanded');
    }

    /* Mobile burger */
    if(burger){
        burger.addEventListener('click',()=>{
            sb.classList.toggle('mobile-open');
            overlay.classList.toggle('active');
        });
    }
    overlay.addEventListener('click',()=>{
        sb.classList.remove('mobile-open');
        overlay.classList.remove('active');
    });

    /* Chặn click nav-disabled (phòng thủ bổ sung) */
    document.querySelectorAll('.nav-disabled').forEach(el=>{
        el.addEventListener('click', e=>{ e.preventDefault(); e.stopPropagation(); });
    });
})();
</script>
