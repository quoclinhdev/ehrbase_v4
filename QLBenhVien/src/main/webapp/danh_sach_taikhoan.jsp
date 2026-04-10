<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<%@ page import="java.util.List" %>
<%
    List<Object[]> danhSachTaiKhoan  = (List<Object[]>) request.getAttribute("danhSachTaiKhoan");
    List<Object[]> danhSachNhanVien  = (List<Object[]>) request.getAttribute("danhSachNhanVien");
    List<Object[]> danhSachNhomQuyen = (List<Object[]>) request.getAttribute("danhSachNhomQuyen");
    String errorMessage   = (String) request.getAttribute("errorMessage");
    String successMessage = (String) request.getAttribute("successMessage");

    Integer idSua        = (Integer) request.getAttribute("idTaiKhoan");
    String  tenDNSua     = (String)  request.getAttribute("tenDangNhap");
    Integer trangThaiSua = (Integer) request.getAttribute("trangThai");
    Integer maNhomSua    = (Integer) request.getAttribute("maNhom");
    String  hoTenNVSua   = (String)  request.getAttribute("hoTenNhanVien");
%>

<jsp:include page="header.jsp">
    <jsp:param name="pageTitle" value="Quản lý Tài Khoản"/>
</jsp:include>

<style>
    *, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }
    :root {
        --primary:    #1a5fa8;
        --primary-lt: #e8f1fb;
        --accent:     #0ea572;
        --danger:     #dc3545;
        --warn:       #f59e0b;
        --info:       #0891b2;
        --bg:         #f4f6fa;
        --card:       #ffffff;
        --border:     #dde3ee;
        --text:       #1e2535;
        --muted:      #6b7a99;
        --radius:     10px;
        --shadow:     0 2px 12px rgba(0,0,0,.07);
    }
    body { font-family: 'Inter', sans-serif; background: var(--bg); color: var(--text); min-height: 100vh; }

    .page-header { background: var(--primary); color: #fff; padding: 18px 32px; display: flex; align-items: center; gap: 12px; box-shadow: 0 2px 8px rgba(0,0,0,.15); }
    .page-header .icon { font-size: 26px; }
    .page-header h1 { font-size: 20px; font-weight: 700; }
    .page-header .breadcrumb { font-size: 13px; opacity: .75; margin-top: 2px; }

    .container { max-width: 1300px; margin: 0 auto; padding: 28px 20px; display: grid; grid-template-columns: 340px 1fr; gap: 24px; align-items: start; }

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
    .btn-info      { background: var(--info); color: #fff; }
    .btn-info:hover      { opacity: .87; }
    .btn-dark      { background: #374151; color: #fff; }
    .btn-dark:hover      { background: #1f2937; }
    .btn-sm  { padding: 5px 11px; font-size: 12px; }
    .btn-full { width: 100%; justify-content: center; margin-top: 4px; }
    .btn-group { display: flex; gap: 5px; flex-wrap: wrap; }

    table { width: 100%; border-collapse: collapse; font-size: 13.5px; }
    thead th { background: #f0f4fb; color: var(--primary); font-weight: 700; padding: 11px 14px; text-align: left; border-bottom: 2px solid var(--border); white-space: nowrap; }
    tbody td { padding: 10px 14px; border-bottom: 1px solid var(--border); vertical-align: middle; }
    tbody tr:last-child td { border-bottom: none; }
    tbody tr:hover { background: #f8faff; }

    .status-badge { display: inline-flex; align-items: center; gap: 5px; padding: 3px 10px; border-radius: 20px; font-size: 12px; font-weight: 600; }
    .status-active { background: #d1fae5; color: #065f46; }
    .status-locked { background: #fee2e2; color: #991b1b; }

    .nhom-badge { display: inline-block; padding: 3px 9px; border-radius: 20px; font-size: 12px; font-weight: 600; background: var(--primary-lt); color: var(--primary); }

    .avatar { width: 34px; height: 34px; border-radius: 50%; background: var(--primary-lt); color: var(--primary); display: inline-flex; align-items: center; justify-content: center; font-weight: 700; font-size: 13px; flex-shrink: 0; }
    .name-cell { display: flex; align-items: center; gap: 8px; }

    .table-wrap { overflow-x: auto; }
    .empty-state { text-align: center; padding: 40px 20px; color: var(--muted); }
    .empty-state .icon { font-size: 36px; margin-bottom: 10px; }

    .info-box { background: #fffbeb; border: 1px solid #fde68a; border-radius: 8px; padding: 10px 14px; font-size: 13px; color: #92400e; margin-bottom: 16px; }

    hr.divider { border: none; border-top: 1px solid var(--border); margin: 16px 0; }

    @media (max-width: 900px) { .container { grid-template-columns: 1fr; } }
</style>

<div class="page-header">
    <span class="icon">🔐</span>
    <div>
        <h1>Quản lý Tài Khoản</h1>
        <div class="breadcrumb">Quản trị hệ thống › Tài khoản</div>
    </div>
</div>

<div class="container">

    <!-- ════ PANEL TRÁI ════ -->
    <div>
        <% if (idSua != null) { %>

        <!-- ── Form sửa ── -->
        <div class="card">
            <div class="card-header"><span>✏️</span><h2>Chỉnh sửa tài khoản</h2></div>
            <div class="card-body">
                <% if (errorMessage != null) { %>
                <div class="alert alert-danger">⚠️ <%= errorMessage %></div>
                <% } %>
                <% if (successMessage != null) { %>
                <div class="alert alert-success">✅ <%= successMessage %></div>
                <% } %>

                <div class="info-box">
                    📌 Đang sửa: <strong><%= hoTenNVSua != null ? hoTenNVSua : "" %></strong><br>
                    Tên đăng nhập: <code><%= tenDNSua != null ? tenDNSua : "" %></code><br>
                    Trạng thái hiện tại:
                    <% if (trangThaiSua != null && trangThaiSua == 1) { %>
                        <span style="color:#065f46;font-weight:600">✅ Hoạt động</span>
                    <% } else { %>
                        <span style="color:#991b1b;font-weight:600">🔒 Đã khóa</span>
                    <% } %>
                </div>

                <!-- Đổi nhóm quyền -->
                <form action="${pageContext.request.contextPath}/tai-khoan" method="post"
                      style="margin-bottom:16px">
                    <input type="hidden" name="action" value="update">
                    <input type="hidden" name="idTaiKhoan" value="<%= idSua %>">
                    <div class="form-group">
                        <label>Nhóm quyền</label>
                        <select name="maNhom" class="form-control">
                            <% if (danhSachNhomQuyen != null) for (Object[] nq : danhSachNhomQuyen) {
                                String sel = (maNhomSua != null && maNhomSua.equals(nq[0])) ? "selected" : ""; %>
                            <option value="<%= nq[0] %>" <%= sel %>><%= nq[1] %></option>
                            <% } %>
                        </select>
                    </div>
                    <button type="submit" class="btn btn-success btn-full">💾 Lưu nhóm quyền</button>
                </form>

                <hr class="divider">

                <!-- Đổi mật khẩu -->
                <form action="${pageContext.request.contextPath}/tai-khoan" method="post"
                      style="margin-bottom:16px">
                    <input type="hidden" name="action" value="doiMatKhau">
                    <input type="hidden" name="idTaiKhoan" value="<%= idSua %>">
                    <div class="form-group">
                        <label>Mật khẩu mới</label>
                        <input type="password" name="matKhauMoi" class="form-control"
                               placeholder="Nhập mật khẩu mới" required minlength="6">
                    </div>
                    <button type="submit" class="btn btn-warn btn-full">🔑 Đổi mật khẩu</button>
                </form>

                <hr class="divider">

                <!-- Khóa / Mở tài khoản -->
                <a href="${pageContext.request.contextPath}/tai-khoan?action=toggleStatus&id=<%= idSua %>"
                   class="btn btn-full <%= (trangThaiSua != null && trangThaiSua == 1) ? "btn-danger" : "btn-success" %>"
                   onclick="return confirm('<%= (trangThaiSua != null && trangThaiSua == 1)
                       ? "Khóa tài khoản " + tenDNSua + "?"
                       : "Kích hoạt tài khoản " + tenDNSua + "?" %>')">
                    <%= (trangThaiSua != null && trangThaiSua == 1) ? "🔒 Khóa tài khoản" : "🔓 Kích hoạt tài khoản" %>
                </a>

                <hr class="divider">

                <a href="${pageContext.request.contextPath}/tai-khoan" class="btn btn-secondary btn-full">
                    ← Quay lại
                </a>
            </div>
        </div>

        <% } else { %>

        <!-- ── Form thêm mới ── -->
        <div class="card">
            <div class="card-header"><span>➕</span><h2>Tạo tài khoản mới</h2></div>
            <div class="card-body">
                <% if (errorMessage != null) { %>
                <div class="alert alert-danger">⚠️ <%= errorMessage %></div>
                <% } %>
                <% if (successMessage != null) { %>
                <div class="alert alert-success">✅ <%= successMessage %></div>
                <% } %>

                <form action="${pageContext.request.contextPath}/tai-khoan" method="post">
                    <input type="hidden" name="action" value="insert">

                    <div class="form-group">
                        <label>Nhân viên <span style="color:red">*</span></label>
                        <select name="maNhanVien" class="form-control" required>
                            <option value="">-- Chọn nhân viên --</option>
                            <% if (danhSachNhanVien != null) for (Object[] nv : danhSachNhanVien) { %>
                            <option value="<%= nv[0] %>">
                                <%= nv[1] %><%= nv[2] != null ? " (" + nv[2] + ")" : "" %>
                            </option>
                            <% } %>
                        </select>
                        <% if (danhSachNhanVien != null && danhSachNhanVien.isEmpty()) { %>
                        <small style="color:var(--muted)">Tất cả nhân viên đã có tài khoản</small>
                        <% } %>
                    </div>

                    <div class="form-group">
                        <label>Tên đăng nhập <span style="color:red">*</span></label>
                        <input type="text" name="tenDangNhap" class="form-control"
                               placeholder="VD: bs_nguyena" required>
                    </div>

                    <div class="form-group">
                        <label>Mật khẩu <span style="color:red">*</span></label>
                        <input type="password" name="matKhau" class="form-control"
                               placeholder="Tối thiểu 6 ký tự" required minlength="6">
                    </div>

                    <div class="form-group">
                        <label>Nhóm quyền <span style="color:red">*</span></label>
                        <select name="maNhom" class="form-control" required>
                            <option value="">-- Chọn nhóm --</option>
                            <% if (danhSachNhomQuyen != null) for (Object[] nq : danhSachNhomQuyen) { %>
                            <option value="<%= nq[0] %>"><%= nq[1] %></option>
                            <% } %>
                        </select>
                    </div>

                    <button type="submit" class="btn btn-primary btn-full">➕ Tạo tài khoản</button>
                </form>
            </div>
        </div>

        <% } %>
    </div>

    <!-- ════ PANEL PHẢI: Danh sách ════ -->
    <div class="card">
        <div class="card-header">
            <span>📋</span>
            <h2>Danh sách tài khoản</h2>
            <% if (danhSachTaiKhoan != null) { %>
            <span class="badge"><%= danhSachTaiKhoan.size() %> tài khoản</span>
            <% } %>
        </div>

        <div class="card-body" style="padding:0">
            <% if (danhSachTaiKhoan == null || danhSachTaiKhoan.isEmpty()) { %>
            <div class="empty-state">
                <div class="icon">🔐</div>
                <p>Chưa có tài khoản nào</p>
            </div>
            <% } else { %>
            <div class="table-wrap">
                <table>
                    <thead>
                    <tr>
                        <th>#</th>
                        <th>Họ tên</th>
                        <th>Tên đăng nhập</th>
                        <th>Nhóm quyền</th>
                        <th style="text-align:center">Trạng thái</th>
                        <th style="text-align:center">Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <%
                    int stt = 0;
                    for (Object[] row : danhSachTaiKhoan) {
                        stt++;
                        int     id      = (Integer) row[0];
                        String  tenDN   = (String)  row[1];
                        int     tt      = (Integer) row[2];
                        String  hoTen   = (String)  row[3];
                        String  tenNhom = (String)  row[5];
                        boolean active  = (tt == 1);
                        String  init    = (hoTen != null && !hoTen.isEmpty())
                                         ? String.valueOf(hoTen.charAt(0)).toUpperCase() : "?";
                    %>
                    <tr>
                        <td style="color:var(--muted);font-size:12px"><%= stt %></td>
                        <td>
                            <div class="name-cell">
                                <div class="avatar"><%= init %></div>
                                <strong><%= hoTen != null ? hoTen : "" %></strong>
                            </div>
                        </td>
                        <td>
                            <code style="background:#f1f5f9;padding:2px 8px;border-radius:5px;font-size:13px">
                                <%= tenDN %>
                            </code>
                        </td>
                        <td><span class="nhom-badge"><%= tenNhom %></span></td>
                        <td style="text-align:center">
                            <span class="status-badge <%= active ? "status-active" : "status-locked" %>">
                                <%= active ? "✅ Hoạt động" : "🔒 Đã khóa" %>
                            </span>
                        </td>
                        <td>
                            <div class="btn-group" style="justify-content:center">

                                <!-- Sửa -->
                                <a href="${pageContext.request.contextPath}/tai-khoan?action=edit&id=<%= id %>"
                                   class="btn btn-warn btn-sm" title="Chỉnh sửa">✏️</a>

                                <!-- Khóa / Mở -->
                                <a href="${pageContext.request.contextPath}/tai-khoan?action=toggleStatus&id=<%= id %>"
                                   class="btn btn-sm <%= active ? "btn-secondary" : "btn-success" %>"
                                   title="<%= active ? "Khóa tài khoản" : "Kích hoạt tài khoản" %>"
                                   onclick="return confirm('<%= active
                                       ? "Khóa tài khoản [" + tenDN + "]?"
                                       : "Kích hoạt tài khoản [" + tenDN + "]?" %>')">
                                    <%= active ? "🔒" : "🔓" %>
                                </a>

                                <!-- Reset mật khẩu -->
                                <a href="${pageContext.request.contextPath}/tai-khoan?action=resetPassword&id=<%= id %>"
                                   class="btn btn-info btn-sm" title="Reset mật khẩu về 123456"
                                   onclick="return confirm('Reset mật khẩu về 123456 cho [<%= tenDN %>]?')">
                                    🔑
                                </a>

                                <!-- Xóa -->
                                <a href="${pageContext.request.contextPath}/tai-khoan?action=delete&id=<%= id %>"
                                   class="btn btn-danger btn-sm" title="Xóa tài khoản"
                                   onclick="return confirm('Xóa tài khoản [<%= tenDN %>]? Không thể hoàn tác!')">
                                    🗑️
                                </a>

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