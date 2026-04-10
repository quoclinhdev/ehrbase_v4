<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ page import="java.util.List, java.sql.Date" %>
<%
    List<Object[]> danhSachNhanVien = (List<Object[]>) request.getAttribute("danhSachNhanVien");
    List<Object[]> danhSachKhoa    = (List<Object[]>) request.getAttribute("danhSachKhoa");
    String errorMessage   = (String) request.getAttribute("errorMessage");
    String successMessage = (String) request.getAttribute("successMessage");
    String keyword        = (String) request.getAttribute("keyword");
    Object maKhoaFilter   = request.getAttribute("maKhoaFilter");

    // Dữ liệu form sửa
    Integer maNVSua     = (Integer) request.getAttribute("maNV");
    String hoTenSua     = (String)  request.getAttribute("hoTen");
    Object ngaySinhSua  = request.getAttribute("ngaySinh");
    String gioiTinhSua  = (String)  request.getAttribute("gioiTinh");
    String sdtSua       = (String)  request.getAttribute("sdt");
    Object maKhoaSua    = request.getAttribute("maKhoa");
    String chucVuSua    = (String)  request.getAttribute("chucVu");

    String[] chucVuOptions = {"Trưởng khoa","Phó khoa","Bác sĩ","Điều dưỡng","Kỹ thuật viên","Hành chính","Khác"};
%>

<jsp:include page="header.jsp">
    <jsp:param name="pageTitle" value="Quản lý Nhân Viên"/>
</jsp:include>

    <style>
        *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
        :root {
            --primary:    #1a5fa8;
            --primary-lt: #e8f1fb;
            --accent:     #0ea572;
            --danger:     #dc3545;
            --warn:       #f59e0b;
            --bg:         #f4f6fa;
            --card:       #ffffff;
            --border:     #dde3ee;
            --text:       #1e2535;
            --muted:      #6b7a99;
            --radius:     10px;
            --shadow:     0 2px 12px rgba(0,0,0,.07);
        }
        body { font-family: 'Be Vietnam Pro', sans-serif; background: var(--bg); color: var(--text); min-height: 100vh; }

        .page-header { background: var(--primary); color: #fff; padding: 18px 32px; display: flex; align-items: center; gap: 12px; box-shadow: 0 2px 8px rgba(0,0,0,.15); }
        .page-header .icon { font-size: 26px; }
        .page-header h1 { font-size: 20px; font-weight: 700; }
        .page-header .breadcrumb { font-size: 13px; opacity: .75; margin-top: 2px; }

        .container { max-width: 1200px; margin: 0 auto; padding: 28px 20px; display: grid; grid-template-columns: 320px 1fr; gap: 24px; align-items: start; }

        .card { background: var(--card); border-radius: var(--radius); box-shadow: var(--shadow); overflow: hidden; }
        .card-header { padding: 16px 20px; border-bottom: 1px solid var(--border); display: flex; align-items: center; gap: 8px; flex-wrap: wrap; }
        .card-header h2 { font-size: 15px; font-weight: 600; }
        .card-header .badge { background: var(--primary-lt); color: var(--primary); font-size: 12px; padding: 2px 8px; border-radius: 20px; font-weight: 600; }
        .card-body { padding: 20px; }

        .alert { padding: 11px 16px; border-radius: 8px; font-size: 13.5px; margin-bottom: 16px; display: flex; align-items: center; gap: 8px; }
        .alert-success { background: #d1fae5; color: #065f46; border: 1px solid #6ee7b7; }
        .alert-danger  { background: #fee2e2; color: #991b1b; border: 1px solid #fca5a5; }

        .form-group { margin-bottom: 14px; }
        .form-group label { display: block; font-size: 13px; font-weight: 600; color: var(--muted); margin-bottom: 5px; }
        .form-control { width: 100%; padding: 9px 12px; border: 1.5px solid var(--border); border-radius: 7px; font-size: 14px; font-family: inherit; transition: border-color .2s; }
        .form-control:focus { outline: none; border-color: var(--primary); }
        select.form-control { background: #fff; cursor: pointer; }
        .form-row { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; }

        .btn { display: inline-flex; align-items: center; gap: 6px; padding: 9px 18px; border-radius: 7px; font-size: 13.5px; font-weight: 600; cursor: pointer; border: none; font-family: inherit; transition: all .2s; text-decoration: none; }
        .btn-primary   { background: var(--primary); color: #fff; }
        .btn-primary:hover   { background: #154d8c; }
        .btn-success   { background: var(--accent); color: #fff; }
        .btn-success:hover   { background: #0b8a5f; }
        .btn-secondary { background: #e2e8f0; color: #475569; }
        .btn-secondary:hover { background: #cbd5e1; }
        .btn-danger    { background: var(--danger); color: #fff; }
        .btn-danger:hover    { opacity: .87; }
        .btn-warn      { background: var(--warn); color: #fff; }
        .btn-warn:hover      { opacity: .87; }
        .btn-sm  { padding: 5px 11px; font-size: 12.5px; }
        .btn-full { width: 100%; justify-content: center; margin-top: 4px; }
        .btn-group { display: flex; gap: 6px; flex-wrap: wrap; }

        /* Search bar */
        .search-bar { display: flex; gap: 8px; padding: 14px 16px; background: #f8faff; border-bottom: 1px solid var(--border); flex-wrap: wrap; }
        .search-bar .form-control { flex: 1; min-width: 160px; }
        .search-bar select { width: 170px; flex-shrink: 0; }

        table { width: 100%; border-collapse: collapse; font-size: 13.5px; }
        thead th { background: #f0f4fb; color: var(--primary); font-weight: 700; padding: 11px 14px; text-align: left; border-bottom: 2px solid var(--border); white-space: nowrap; }
        tbody td { padding: 10px 14px; border-bottom: 1px solid var(--border); vertical-align: middle; }
        tbody tr:last-child td { border-bottom: none; }
        tbody tr:hover { background: #f8faff; }

        .tag { display: inline-block; padding: 3px 9px; border-radius: 20px; font-size: 12px; font-weight: 600; }
        .tag-bs  { background: #dbeafe; color: #1d4ed8; }
        .tag-yta { background: #dcfce7; color: #166534; }
        .tag-ktv { background: #fef9c3; color: #854d0e; }
        .tag-hc  { background: #f1f5f9; color: #475569; }
        .tag-qt  { background: #ede9fe; color: #6d28d9; }

        .avatar { width: 34px; height: 34px; border-radius: 50%; background: var(--primary-lt); color: var(--primary); display: inline-flex; align-items: center; justify-content: center; font-weight: 700; font-size: 14px; flex-shrink: 0; }

        .name-cell { display: flex; align-items: center; gap: 10px; }

        .empty-state { text-align: center; padding: 40px 20px; color: var(--muted); }
        .empty-state .icon { font-size: 36px; margin-bottom: 10px; }

        .table-wrap { overflow-x: auto; }

        @media (max-width: 900px) {
            .container { grid-template-columns: 1fr; }
        }
    </style>

<div class="page-header">
    <span class="icon">👥</span>
    <div>
        <h1>Quản lý Nhân Viên</h1>
        <div class="breadcrumb">Quản trị hệ thống › Nhân viên</div>
    </div>
</div>

<div class="container">

    <!-- ════ PANEL TRÁI ════ -->
    <div>
        <% if (maNVSua != null) { %>
        <!-- Form sửa -->
        <div class="card">
            <div class="card-header"><span>✏️</span><h2>Chỉnh sửa nhân viên</h2></div>
            <div class="card-body">
                <form action="${pageContext.request.contextPath}/nhan-vien" method="post">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="maNV" value="<%= maNVSua %>">

                    <div class="form-group">
                        <label>Họ và tên <span style="color:red">*</span></label>
                        <input type="text" name="hoTen" class="form-control" value="<%= hoTenSua != null ? hoTenSua : "" %>" required>
                    </div>
                    <div class="form-row">
                        <div class="form-group">
                            <label>Ngày sinh</label>
                            <input type="date" name="ngaySinh" class="form-control"
                                   value="<%= ngaySinhSua != null ? ngaySinhSua.toString() : "" %>">
                        </div>
                        <div class="form-group">
                            <label>Giới tính</label>
                            <select name="gioiTinh" class="form-control">
                                <option value="">-- Chọn --</option>
                                <option value="Nam"  <%= "Nam".equals(gioiTinhSua)  ? "selected" : "" %>>Nam</option>
                                <option value="Nữ"   <%= "Nữ".equals(gioiTinhSua)   ? "selected" : "" %>>Nữ</option>
                                <option value="Khác" <%= "Khác".equals(gioiTinhSua) ? "selected" : "" %>>Khác</option>
                            </select>
                        </div>
                    </div>
                    <div class="form-group">
                        <label>Số điện thoại</label>
                        <input type="text" name="sdt" class="form-control" value="<%= sdtSua != null ? sdtSua : "" %>">
                    </div>
                    <div class="form-group">
                        <label>Khoa phòng</label>
                        <select name="maKhoa" class="form-control">
                            <option value="">-- Không thuộc khoa --</option>
                            <% if (danhSachKhoa != null) for (Object[] k : danhSachKhoa) {
                                String sel = (maKhoaSua != null && maKhoaSua.equals(k[0])) ? "selected" : ""; %>
                            <option value="<%= k[0] %>" <%= sel %>><%= k[1] %></option>
                            <% } %>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Chức vụ</label>
                        <select name="chucVu" class="form-control">
                            <option value="">-- Chọn --</option>
                            <% for (String cv : chucVuOptions) {
                                String sel = cv.equals(chucVuSua) ? "selected" : ""; %>
                            <option value="<%= cv %>" <%= sel %>><%= cv %></option>
                            <% } %>
                        </select>
                    </div>
                    <div class="btn-group">
                        <button type="submit" class="btn btn-success">💾 Lưu</button>
                        <a href="${pageContext.request.contextPath}/nhan-vien" class="btn btn-secondary">Hủy</a>
                    </div>
                </form>
            </div>
        </div>
        <% } else { %>
        <!-- Form thêm -->
        <div class="card">
            <div class="card-header"><span>➕</span><h2>Thêm nhân viên mới</h2></div>
            <div class="card-body">
                <% if (errorMessage != null) { %><div class="alert alert-danger">⚠️ <%= errorMessage %></div><% } %>
                <% if (successMessage != null) { %><div class="alert alert-success">✅ <%= successMessage %></div><% } %>
                <form action="${pageContext.request.contextPath}/nhan-vien" method="post">
                    <input type="hidden" name="action" value="insert">
                    <div class="form-group">
                        <label>Họ và tên <span style="color:red">*</span></label>
                        <input type="text" name="hoTen" class="form-control" placeholder="Nguyễn Văn A" required>
                    </div>
                    <div class="form-row">
                        <div class="form-group">
                            <label>Ngày sinh</label>
                            <input type="date" name="ngaySinh" class="form-control">
                        </div>
                        <div class="form-group">
                            <label>Giới tính</label>
                            <select name="gioiTinh" class="form-control">
                                <option value="">-- Chọn --</option>
                                <option value="Nam">Nam</option>
                                <option value="Nữ">Nữ</option>
                                <option value="Khác">Khác</option>
                            </select>
                        </div>
                    </div>
                    <div class="form-group">
                        <label>Số điện thoại</label>
                        <input type="text" name="sdt" class="form-control" placeholder="0901234567">
                    </div>
                    <div class="form-group">
                        <label>Khoa phòng</label>
                        <select name="maKhoa" class="form-control">
                            <option value="">-- Không thuộc khoa --</option>
                            <% if (danhSachKhoa != null) for (Object[] k : danhSachKhoa) { %>
                            <option value="<%= k[0] %>"><%= k[1] %></option>
                            <% } %>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Chức vụ</label>
                        <select name="chucVu" class="form-control">
                            <option value="">-- Chọn --</option>
                            <% for (String cv : chucVuOptions) { %>
                            <option value="<%= cv %>"><%= cv %></option>
                            <% } %>
                        </select>
                    </div>
                    <button type="submit" class="btn btn-primary btn-full">➕ Thêm nhân viên</button>
                </form>
            </div>
        </div>
        <% } %>
    </div>

    <!-- ════ PANEL PHẢI: Danh sách ════ -->
    <div class="card">
        <div class="card-header">
            <span>📋</span>
            <h2>Danh sách nhân viên</h2>
            <% if (danhSachNhanVien != null) { %>
            <span class="badge"><%= danhSachNhanVien.size() %> người</span>
            <% } %>
        </div>

        <!-- Search -->
        <form action="${pageContext.request.contextPath}/nhan-vien" method="get" class="search-bar">
            <input type="hidden" name="action" value="timkiem">
            <input type="text" name="keyword" class="form-control"
                   placeholder="🔍 Tìm theo tên, SĐT..."
                   value="<%= keyword != null ? keyword : "" %>">
            <select name="maKhoa" class="form-control">
                <option value="">-- Tất cả khoa --</option>
                <% if (danhSachKhoa != null) for (Object[] k : danhSachKhoa) {
                    String sel = (maKhoaFilter != null && maKhoaFilter.toString().equals(k[0].toString())) ? "selected" : ""; %>
                <option value="<%= k[0] %>" <%= sel %>><%= k[1] %></option>
                <% } %>
            </select>
            <button type="submit" class="btn btn-primary">Tìm</button>
            <a href="${pageContext.request.contextPath}/nhan-vien" class="btn btn-secondary">Đặt lại</a>
        </form>

        <div class="card-body" style="padding:0">
            <% if (danhSachNhanVien == null || danhSachNhanVien.isEmpty()) { %>
            <div class="empty-state">
                <div class="icon">👥</div>
                <p>Không có nhân viên nào</p>
            </div>
            <% } else { %>
            <div class="table-wrap">
                <table>
                    <thead>
                    <tr>
                        <th>Nhân viên</th>
                        <th>Chức vụ</th>
                        <th>Khoa</th>
                        <th>SĐT</th>
                        <th style="text-align:center">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <% for (Object[] row : danhSachNhanVien) {
                        int    maNV    = (Integer) row[0];
                        String hoTen   = (String)  row[1];
                        Object ns      = row[2];
                        String gt      = (String)  row[3];
                        String sdt     = (String)  row[4];
                        String chucVu  = (String)  row[5];
                        String tenKhoa = (String)  row[6];
                        String initials = hoTen != null && hoTen.length() > 0
                            ? String.valueOf(hoTen.charAt(0)).toUpperCase() : "?";

                        // tag css theo chức vụ
                        String tagClass = "tag-hc";
                        if (chucVu != null) {
                            if (chucVu.contains("Bác sĩ") || chucVu.contains("Trưởng") || chucVu.contains("Phó")) tagClass = "tag-bs";
                            else if (chucVu.contains("Điều dưỡng")) tagClass = "tag-yta";
                            else if (chucVu.contains("Kỹ thuật")) tagClass = "tag-ktv";
                            else if (chucVu.contains("Quản trị")) tagClass = "tag-qt";
                        }
                    %>
                    <tr>
                        <td>
                            <div class="name-cell">
                                <div class="avatar"><%= initials %></div>
                                <div>
                                    <strong><%= hoTen %></strong><br>
                                    <small style="color:var(--muted)">#<%= maNV %> · <%= gt != null ? gt : "—" %></small>
                                </div>
                            </div>
                        </td>
                        <td><span class="tag <%= tagClass %>"><%= chucVu != null ? chucVu : "—" %></span></td>
                        <td><%= tenKhoa != null ? tenKhoa : "<span style='color:var(--muted)'>—</span>" %></td>
                        <td><%= sdt != null ? sdt : "—" %></td>
                        <td style="text-align:center">
                            <div class="btn-group" style="justify-content:center">
                                <a href="${pageContext.request.contextPath}/nhan-vien?action=edit&maNV=<%= maNV %>"
                                   class="btn btn-warn btn-sm">✏️ Sửa</a>
                                <a href="${pageContext.request.contextPath}/nhan-vien?action=delete&maNV=<%= maNV %>"
                                   class="btn btn-danger btn-sm"
                                   onclick="return confirm('Xóa nhân viên \'<%= hoTen %>\'?')">🗑️ Xóa</a>
                            </div>
                        </td>
                    </tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
            <% } %>
        </div>
    </div>

</div>

<jsp:include page="footer.jsp"/>
