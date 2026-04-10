<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Vinmec HIS - Quản lý bệnh viện</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
        :root {
            --vinmec-navy: #003B71;
            --vinmec-red: #BE1E2D;
            --sidebar-width: 280px;
            --sidebar-collapsed-width: 80px;
            --text-color: #ffffff;
            --hover-bg: rgba(255, 255, 255, 0.1);
            --transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
        }

        body {
            background-color: #f4f7f9;
        }

        /* --- SIDEBAR STYLE --- */
        .sidebar {
            width: var(--sidebar-width);
            height: 100vh;
            background: var(--vinmec-navy);
            color: var(--text-color);
            position: fixed;
            left: 0;
            top: 0;
            display: flex;
            flex-direction: column;
            transition: var(--transition);
            box-shadow: 4px 0 15px rgba(0,0,0,0.15);
            z-index: 1000;
        }

        .sidebar.collapsed {
            width: var(--sidebar-collapsed-width);
        }

        /* --- LOGO BOX (Đã giảm kích thước) --- */
        .brand-box {
            height: 100px; /* Chiều cao vừa phải */
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 10px;
            background: rgba(0,0,0,0.1);
            border-bottom: 1px solid rgba(255,255,255,0.05);
            white-space: nowrap;
            overflow: hidden;
            position: relative;
        }

        .logo-img {
            max-height: 50px; /* Kích thước logo nhỏ gọn */
            width: auto;
            object-fit: contain;
            transition: var(--transition);
        }

        .brand-name {
            font-size: 0.95rem;
            font-weight: 700;
            letter-spacing: 0.5px;
            margin-top: 5px;
            transition: var(--transition);
            color: #fff;
        }

        .sidebar.collapsed .brand-name {
            opacity: 0;
            transform: translateY(10px);
            pointer-events: none;
        }

        /* --- NÚT TOGGLE TRÒN (Luôn hiển thị rõ) --- */
        .toggle-btn {
            position: absolute;
            right: -1px; /* Để tâm nút nằm đúng mép */
            top: 70px;
            width: 42px;
            height: 42px;
            background: var(--vinmec-red);
            /* Màu nền trắng hoặc xanh cực nhạt */
            background: #ffffff; 
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            /* Màu icon chuyển sang xanh Navy để hài hòa với sidebar */
            color: var(--vinmec-navy); 
            box-shadow: 0 2px 8px rgba(0,0,0,0.15);
            border: 1px solid #e0e6ed; /* Viền mảnh thay vì viền dày */
            z-index: 1002;
            transition: all 0.3s ease;
        }

        .toggle-btn:hover {
            transform: scale(1.1);
            background: #a31a27;
        }

        .toggle-btn i {
            font-size: 18px;
            font-weight: 900;
            transition: transform 0.4s ease;
        }

        .sidebar.collapsed .toggle-btn i {
            transform: rotate(180deg);
        }

        /* --- MENU LIST --- */
        .menu-list {
            flex: 1;
            overflow-y: auto;
            overflow-x: hidden;
            padding-top: 10px;
        }

        .menu-list::-webkit-scrollbar { width: 4px; }
        .menu-list::-webkit-scrollbar-thumb { background: rgba(255,255,255,0.1); }

        .menu-cat {
            padding: 15px 25px 8px 25px;
            font-size: 0.7rem;
            text-transform: uppercase;
            font-weight: 700;
            color: rgba(255,255,255,0.4);
            letter-spacing: 1px;
            white-space: nowrap;
        }

        .sidebar.collapsed .menu-cat { opacity: 0; height: 0; padding: 0; }

        .nav-link {
            display: flex;
            align-items: center;
            padding: 14px 25px;
            color: rgba(255,255,255,0.75);
            text-decoration: none;
            transition: var(--transition);
            border-left: 4px solid transparent;
            margin-bottom: 2px;
            white-space: nowrap;
        }

        .nav-link i {
            min-width: 30px;
            font-size: 1.15rem;
            text-align: center;
        }

        .nav-text {
            margin-left: 15px;
            font-size: 1rem;
        }

        .sidebar.collapsed .nav-text { opacity: 0; }

        .nav-link:hover {
            background: var(--hover-bg);
            color: #fff;
            padding-left: 30px;
        }

        .sidebar.collapsed .nav-link:hover { padding-left: 25px; }

        .nav-link.active {
            background: rgba(255,255,255,0.12);
            color: #fff;
            border-left-color: var(--vinmec-red);
            font-weight: 600;
        }

        /* --- FOOTER / LOGOUT --- */
        .logout-section {
            padding: 15px 0;
            border-top: 1px solid rgba(255,255,255,0.1);
            background: rgba(0,0,0,0.1);
        }

        .logout-link { color: #ffb3b3 !important; }

        /* --- MAIN CONTENT --- */
        .main-content {
            margin-left: var(--sidebar-width);
            padding: 25px;
            transition: var(--transition);
        }

        .main-content.expanded {
            margin-left: var(--sidebar-collapsed-width);
        }
    </style>
</head>
<body>

<aside class="sidebar" id="sidebar">
    <div class="toggle-btn" onclick="toggleSidebar()">
        <i class="fas fa-angle-left"></i>
    </div>

    <div class="brand-box">
        <img src="https://cdn.haitrieu.com/wp-content/uploads/2023/06/Logo-Truong-Dai-hoc-Cuu-Long-MKU-1-635x402.png" alt="Vinmec Logo" class="logo-img">
        <span class="brand-name">MEKONGMEC <span style="font-weight: 300; font-size: 0.8rem;">HIS</span></span>
    </div>

    <div class="menu-list">
        <div class="menu-cat">Hệ thống</div>
        <a href="dashboard.jsp" class="nav-link ${param.page == 'dashboard' ? 'active' : ''}">
            <i class="fas fa-chart-line"></i>
            <span class="nav-text">Tổng quan hệ thống</span>
        </a>

        <div class="menu-cat">Lâm sàng</div>
        <a href="NhanKhamServlet" class="nav-link ${param.page == 'nhankham' ? 'active' : ''}">
            <i class="fas fa-user-plus"></i>
            <span class="nav-text">Tiếp nhận bệnh nhân</span>
        </a>
        <a href="ChoKhamServlet" class="nav-link ${param.page == 'chokham' ? 'active' : ''}">
            <i class="fas fa-clock"></i>
            <span class="nav-text">Danh sách chờ khám</span>
        </a>
        <a href="KhamBenhServlet" class="nav-link ${param.page == 'khambenh' ? 'active' : ''}">
            <i class="fas fa-stethoscope"></i>
            <span class="nav-text">Phòng khám bệnh</span>
        </a>

        <div class="menu-cat">Hồ sơ bệnh án</div>
        <a href="BenhNhanServlet" class="nav-link ${param.page == 'benhnhan' ? 'active' : ''}">
            <i class="fas fa-id-card"></i>
            <span class="nav-text">Hồ sơ bệnh nhân</span>
        </a>
        <a href="DanhSachHenKhamServlet" class="nav-link ${param.page == 'danhsachhenkham' ? 'active' : ''}">
            <i class="far fa-calendar-check"></i>
            <span class="nav-text">Lịch hẹn khám</span>
        </a>

        <div class="menu-cat">Quản lý kho</div>
        <a href="DanhMucThuocServlet" class="nav-link ${param.currentPage == 'danhmucthuoc' ? 'active' : ''}">
            <i class="fas fa-pills"></i>
            <span class="nav-text">Danh mục thuốc</span>
        </a>
        <a href="DanhMucCLSServlet" class="nav-link ${param.page == 'danhmuccls' ? 'active' : ''}">
            <i class="fas fa-flask"></i>
            <span class="nav-text">Dịch vụ cận lâm sàng</span>
        </a>

        <div class="menu-cat">Cấu hình</div>
        <a href="#" class="nav-link">
            <i class="fas fa-users-cog"></i>
            <span class="nav-text">Phân quyền người dùng</span>
        </a>
    </div>

    <div class="logout-section">
        <a href="LogoutServlet" class="nav-link logout-link">
            <i class="fas fa-sign-out-alt"></i>
            <span class="nav-text">Đăng xuất hệ thống</span>
        </a>
    </div>
</aside>


<script>
    function toggleSidebar() {
        const sidebar = document.getElementById('sidebar');
        const mainContent = document.getElementById('main-content');
        
        sidebar.classList.toggle('collapsed');
        mainContent.classList.toggle('expanded');
    }
</script>

</body>
</html>