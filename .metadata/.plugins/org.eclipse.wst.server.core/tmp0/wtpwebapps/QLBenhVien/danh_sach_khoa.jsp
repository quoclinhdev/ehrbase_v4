<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ page import="java.util.List" %>
<%
    List<Object[]> danhSachKhoa = (List<Object[]>) request.getAttribute("danhSachKhoa");
    String errorMessage   = (String) request.getAttribute("errorMessage");
    String successMessage = (String) request.getAttribute("successMessage");

    // Dữ liệu form sửa (nếu có)
    Integer maKhoaSua  = (Integer) request.getAttribute("maKhoa");
    String tenKhoaSua  = (String)  request.getAttribute("tenKhoa");
    String loaiKhoaSua = (String)  request.getAttribute("loaiKhoa");

    String[] loaiKhoaOptions = {"kham_benh","can_lam_sang","noi_tru","ngoai_tru","ke_hoach","khac"};
    String[] loaiKhoaLabels  = {"Khám bệnh","Cận lâm sàng","Nội trú","Ngoại trú","Kế hoạch","Khác"};
%>

<jsp:include page="header.jsp">
    <jsp:param name="pageTitle" value="Quản lý Khoa Phòng"/>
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

        /* ── Header ── */
        .page-header {
            background: var(--primary);
            color: #fff;
            padding: 18px 32px;
            display: flex;
            align-items: center;
            gap: 12px;
            box-shadow: 0 2px 8px rgba(0,0,0,.15);
        }
        .page-header .icon { font-size: 26px; }
        .page-header h1 { font-size: 20px; font-weight: 700; }
        .page-header .breadcrumb { font-size: 13px; opacity: .75; margin-top: 2px; }

        /* ── Layout ── */
        .container { max-width: 1100px; margin: 0 auto; padding: 28px 20px; display: grid; grid-template-columns: 340px 1fr; gap: 24px; align-items: start; }

        /* ── Card ── */
        .card { background: var(--card); border-radius: var(--radius); box-shadow: var(--shadow); overflow: hidden; }
        .card-header { padding: 16px 20px; border-bottom: 1px solid var(--border); display: flex; align-items: center; gap: 8px; }
        .card-header h2 { font-size: 15px; font-weight: 600; }
        .card-header .badge { background: var(--primary-lt); color: var(--primary); font-size: 12px; padding: 2px 8px; border-radius: 20px; font-weight: 600; }
        .card-body { padding: 20px; }

        /* ── Alert ── */
        .alert { padding: 11px 16px; border-radius: 8px; font-size: 13.5px; margin-bottom: 16px; display: flex; align-items: center; gap: 8px; }
        .alert-success { background: #d1fae5; color: #065f46; border: 1px solid #6ee7b7; }
        .alert-danger  { background: #fee2e2; color: #991b1b; border: 1px solid #fca5a5; }

        /* ── Form ── */
        .form-group { margin-bottom: 14px; }
        .form-group label { display: block; font-size: 13px; font-weight: 600; color: var(--muted); margin-bottom: 5px; }
        .form-control {
            width: 100%; padding: 9px 12px; border: 1.5px solid var(--border);
            border-radius: 7px; font-size: 14px; font-family: inherit;
            transition: border-color .2s;
        }
        .form-control:focus { outline: none; border-color: var(--primary); }
        select.form-control { background: #fff; cursor: pointer; }

        .btn { display: inline-flex; align-items: center; gap: 6px; padding: 9px 18px; border-radius: 7px; font-size: 13.5px; font-weight: 600; cursor: pointer; border: none; font-family: inherit; transition: all .2s; text-decoration: none; }
        .btn-primary { background: var(--primary); color: #fff; }
        .btn-primary:hover { background: #154d8c; }
        .btn-success { background: var(--accent); color: #fff; }
        .btn-success:hover { background: #0b8a5f; }
        .btn-secondary { background: #e2e8f0; color: #475569; }
        .btn-secondary:hover { background: #cbd5e1; }
        .btn-sm { padding: 5px 11px; font-size: 12.5px; }
        .btn-danger  { background: var(--danger); color: #fff; }
        .btn-danger:hover { opacity: .87; }
        .btn-warn    { background: var(--warn); color: #fff; }
        .btn-warn:hover { opacity: .87; }
        .btn-full { width: 100%; justify-content: center; margin-top: 4px; }
        .btn-group { display: flex; gap: 6px; flex-wrap: wrap; }

        /* ── Table ── */
        .table-wrap { overflow-x: auto; }
        table { width: 100%; border-collapse: collapse; font-size: 14px; }
        thead th { background: #f0f4fb; color: var(--primary); font-weight: 700; padding: 11px 14px; text-align: left; border-bottom: 2px solid var(--border); white-space: nowrap; }
        tbody td { padding: 11px 14px; border-bottom: 1px solid var(--border); vertical-align: middle; }
        tbody tr:last-child td { border-bottom: none; }
        tbody tr:hover { background: #f8faff; }

        /* ── Badge loại khoa ── */
        .tag { display: inline-block; padding: 3px 9px; border-radius: 20px; font-size: 12px; font-weight: 600; }
        .tag-kham_benh    { background: #dbeafe; color: #1d4ed8; }
        .tag-can_lam_sang { background: #fef9c3; color: #854d0e; }
        .tag-noi_tru      { background: #ede9fe; color: #6d28d9; }
        .tag-ngoai_tru    { background: #dcfce7; color: #166534; }
        .tag-ke_hoach     { background: #fce7f3; color: #9d174d; }
        .tag-khac         { background: #f1f5f9; color: #475569; }

        .empty-state { text-align: center; padding: 40px 20px; color: var(--muted); }
        .empty-state .icon { font-size: 36px; margin-bottom: 10px; }

        /* ── Divider ── */
        .divider { border: none; border-top: 1px solid var(--border); margin: 16px 0; }

        @media (max-width: 768px) {
            .container { grid-template-columns: 1fr; }
        }
    </style>

<div class="page-header">
    <span class="icon">🏥</span>
    <div>
        <h1>Quản lý Khoa Phòng</h1>
        <div class="breadcrumb">Quản trị hệ thống › Khoa phòng</div>
    </div>
</div>

<div class="container">

    <!-- ════ PANEL TRÁI: Form thêm / sửa ════ -->
    <div>
        <% if (maKhoaSua != null) { %>
        <!-- Form sửa -->
        <div class="card">
            <div class="card-header">
                <span>✏️</span>
                <h2>Chỉnh sửa khoa phòng</h2>
            </div>
            <div class="card-body">
                <form action="${pageContext.request.contextPath}/khoa-phong" method="post">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="maKhoa" value="<%= maKhoaSua %>">

                    <div class="form-group">
                        <label>Tên khoa <span style="color:red">*</span></label>
                        <input type="text" name="tenKhoa" class="form-control"
                               value="<%= tenKhoaSua != null ? tenKhoaSua : "" %>" required>
                    </div>
                    <div class="form-group">
                        <label>Loại khoa</label>
                        <select name="loaiKhoa" class="form-control">
                            <% for (int i = 0; i < loaiKhoaOptions.length; i++) {
                                String sel = loaiKhoaOptions[i].equals(loaiKhoaSua) ? "selected" : ""; %>
                            <option value="<%= loaiKhoaOptions[i] %>" <%= sel %>><%= loaiKhoaLabels[i] %></option>
                            <% } %>
                        </select>
                    </div>
                    <div class="btn-group">
                        <button type="submit" class="btn btn-success">💾 Lưu thay đổi</button>
                        <a href="${pageContext.request.contextPath}/khoa-phong" class="btn btn-secondary">Hủy</a>
                    </div>
                </form>
            </div>
        </div>
        <% } else { %>
        <!-- Form thêm mới -->
        <div class="card">
            <div class="card-header">
                <span>➕</span>
                <h2>Thêm khoa phòng mới</h2>
            </div>
            <div class="card-body">
                <% if (errorMessage != null) { %>
                <div class="alert alert-danger">⚠️ <%= errorMessage %></div>
                <% } %>
                <% if (successMessage != null) { %>
                <div class="alert alert-success">✅ <%= successMessage %></div>
                <% } %>
                <form action="${pageContext.request.contextPath}/khoa-phong" method="post">
                    <input type="hidden" name="action" value="insert">
                    <div class="form-group">
                        <label>Tên khoa <span style="color:red">*</span></label>
                        <input type="text" name="tenKhoa" class="form-control" placeholder="VD: Khoa Nhi" required>
                    </div>
                    <div class="form-group">
                        <label>Loại khoa</label>
                        <select name="loaiKhoa" class="form-control">
                            <% for (int i = 0; i < loaiKhoaOptions.length; i++) { %>
                            <option value="<%= loaiKhoaOptions[i] %>"><%= loaiKhoaLabels[i] %></option>
                            <% } %>
                        </select>
                    </div>
                    <button type="submit" class="btn btn-primary btn-full">➕ Thêm khoa phòng</button>
                </form>
            </div>
        </div>
        <% } %>
    </div>

    <!-- ════ PANEL PHẢI: Danh sách ════ -->
    <div class="card">
        <div class="card-header">
            <span>📋</span>
            <h2>Danh sách khoa phòng</h2>
            <% if (danhSachKhoa != null) { %>
            <span class="badge"><%= danhSachKhoa.size() %> khoa</span>
            <% } %>
        </div>
        <div class="card-body" style="padding:0">
            <% if (danhSachKhoa == null || danhSachKhoa.isEmpty()) { %>
            <div class="empty-state">
                <div class="icon">🏥</div>
                <p>Chưa có khoa phòng nào</p>
            </div>
            <% } else { %>
            <div class="table-wrap">
                <table>
                    <thead>
                    <tr>
                        <th>Mã</th>
                        <th>Tên khoa</th>
                        <th>Loại khoa</th>
                        <th style="text-align:center">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <% for (Object[] row : danhSachKhoa) {
                        int    ma    = (Integer) row[0];
                        String ten   = (String)  row[1];
                        String loai  = (String)  row[2];
                        String loaiLabel = loai != null ? loai : "khac";
                        String displayLabel = loai != null ? loai.replace("_", " ") : "—";
                    %>
                    <tr>
                        <td><strong style="color:var(--primary)">#<%= ma %></strong></td>
                        <td><%= ten %></td>
                        <td><span class="tag tag-<%= loaiLabel %>"><%= displayLabel %></span></td>
                        <td style="text-align:center">
                            <div class="btn-group" style="justify-content:center">
                                <a href="${pageContext.request.contextPath}/khoa-phong?action=edit&maKhoa=<%= ma %>"
                                   class="btn btn-warn btn-sm">✏️ Sửa</a>
                                <a href="${pageContext.request.contextPath}/khoa-phong?action=delete&maKhoa=<%= ma %>"
                                   class="btn btn-danger btn-sm"
                                   onclick="return confirm('Xóa khoa \'<%= ten %>\'?')">🗑️ Xóa</a>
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
