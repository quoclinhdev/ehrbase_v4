<%@ page pageEncoding="UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="util.DBConnection" %>
<%@ page import="controller.BenhNhanServlet.HenKhamDTO" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>

<%
    // Kiểm tra đăng nhập — header.jsp cũng kiểm tra, nhưng cần sớm để lấy data
    if (session.getAttribute("hoTen") == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    // Dùng tên khác để tránh trùng với biến fullName trong header.jsp
    String dbFullName = (String) session.getAttribute("hoTen");
    String[] dbNameParts = (dbFullName != null ? dbFullName : "").split(" ");
    String dbFirstName = dbNameParts.length > 0 ? dbNameParts[dbNameParts.length - 1] : "Admin";

    int totalPatients = 0, appointmentsToday = 0, pendingAppointments = 0, totalDone = 0;
    List<HenKhamDTO> listHenKham = new ArrayList<>();
    String chartLabels = "", chartData = "";

    Connection dbConn = null;
    try {
        dbConn = DBConnection.getConnection();

        PreparedStatement ps1 = dbConn.prepareStatement("SELECT COUNT(*) FROM ext.benh_nhan");
        ResultSet rs1 = ps1.executeQuery();
        if (rs1.next()) totalPatients = rs1.getInt(1);
        rs1.close(); ps1.close();

        PreparedStatement ps2 = dbConn.prepareStatement("SELECT COUNT(*) FROM ext.hen_kham WHERE ngay_hen = CURRENT_DATE");
        ResultSet rs2 = ps2.executeQuery();
        if (rs2.next()) appointmentsToday = rs2.getInt(1);
        rs2.close(); ps2.close();

        PreparedStatement ps3 = dbConn.prepareStatement("SELECT COUNT(*) FROM ext.hen_kham WHERE ngay_hen = CURRENT_DATE AND (trang_thai = 'moi' OR trang_thai IS NULL)");
        ResultSet rs3 = ps3.executeQuery();
        if (rs3.next()) pendingAppointments = rs3.getInt(1);
        rs3.close(); ps3.close();

        PreparedStatement ps3b = dbConn.prepareStatement("SELECT COUNT(*) FROM ext.tiep_nhan WHERE ngay_tiep_nhan::date = CURRENT_DATE");
        ResultSet rs3b = ps3b.executeQuery();
        if (rs3b.next()) totalDone = rs3b.getInt(1);
        rs3b.close(); ps3b.close();

        String sqlList = "SELECT hk.ma_cuoc_hen, hk.ma_benh_nhan, bn.ho_ten, bn.ngay_sinh::text, bn.gioi_tinh, " +
                         "hk.ngay_hen::text, hk.thoi_gian_hen::text, kp.ten_khoa, nv.ho_ten AS ten_bs, " +
                         "hk.muc_dich_kham, hk.trang_thai " +
                         "FROM ext.hen_kham hk " +
                         "JOIN ext.benh_nhan bn ON hk.ma_benh_nhan = bn.ma_benh_nhan " +
                         "LEFT JOIN ext.khoa_phong kp ON hk.ma_khoa = kp.ma_khoa " +
                         "LEFT JOIN ext.nhan_vien nv ON hk.ma_bac_si = nv.ma_nhan_vien " +
                         "WHERE hk.ngay_hen = CURRENT_DATE ORDER BY hk.thoi_gian_hen LIMIT 8";
        PreparedStatement ps4 = dbConn.prepareStatement(sqlList);
        ResultSet rs4 = ps4.executeQuery();
        while (rs4.next()) {
            listHenKham.add(new HenKhamDTO(
                rs4.getInt("ma_cuoc_hen"), rs4.getInt("ma_benh_nhan"), rs4.getString("ho_ten"),
                rs4.getString("ngay_sinh"), rs4.getString("gioi_tinh"), rs4.getString("ngay_hen"),
                rs4.getString("thoi_gian_hen"), rs4.getString("ten_khoa"), rs4.getString("ten_bs"),
                rs4.getString("muc_dich_kham"), rs4.getString("trang_thai")
            ));
        }
        rs4.close(); ps4.close();

        String sqlChart = "SELECT to_char(d, 'DD/MM') as day, COUNT(bn.ma_benh_nhan) as count " +
                          "FROM generate_series(CURRENT_DATE - INTERVAL '6 days', CURRENT_DATE, '1 day') d " +
                          "LEFT JOIN ext.benh_nhan bn ON bn.ngay_dang_ky::date = d::date " +
                          "GROUP BY d ORDER BY d";
        PreparedStatement ps5 = dbConn.prepareStatement(sqlChart);
        ResultSet rs5 = ps5.executeQuery();
        List<String> dbLabels = new ArrayList<>(), dbData = new ArrayList<>();
        while (rs5.next()) {
            dbLabels.add("'" + rs5.getString("day") + "'");
            dbData.add(rs5.getString("count"));
        }
        chartLabels = String.join(",", dbLabels);
        chartData   = String.join(",", dbData);
        rs5.close(); ps5.close();

    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        if (dbConn != null) try { dbConn.close(); } catch (Exception ignored) {}
    }

    request.setAttribute("listHenKham", listHenKham);

    int dbHour = java.util.Calendar.getInstance().get(java.util.Calendar.HOUR_OF_DAY);
    String dbGreeting = dbHour < 12 ? "Chào buổi sáng" : dbHour < 18 ? "Chào buổi chiều" : "Chào buổi tối";
    String dbTodayStr = new SimpleDateFormat("EEEE, dd/MM/yyyy", new java.util.Locale("vi","VN")).format(new java.util.Date());
%>

<%@ include file="header.jsp" %>

<style>
    @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=JetBrains+Mono:wght@400;500&display=swap');

    .db-page { font-family: 'Plus Jakarta Sans', sans-serif; }

    /* ===== WELCOME BANNER ===== */
    .welcome-banner {
        background: linear-gradient(135deg, #0a3d62 0%, #0a4f8a 50%, #1565a0 100%);
        border-radius: 18px; padding: 28px 32px; margin-bottom: 22px;
        display: flex; align-items: center; justify-content: space-between;
        position: relative; overflow: hidden;
    }
    .welcome-banner::before {
        content: ''; position: absolute; top: -60px; right: -40px;
        width: 240px; height: 240px; background: rgba(255,255,255,0.04); border-radius: 50%;
    }
    .welcome-banner::after {
        content: ''; position: absolute; bottom: -80px; right: 140px;
        width: 280px; height: 280px; background: rgba(255,255,255,0.03); border-radius: 50%;
    }
    .wb-left { position: relative; z-index: 1; }
    .wb-greeting { color: rgba(255,255,255,0.65); font-size: 0.88rem; font-weight: 500; margin-bottom: 5px; }
    .wb-name { color: white; font-size: 1.7rem; font-weight: 800; margin-bottom: 5px; line-height: 1.2; }
    .wb-date { color: rgba(255,255,255,0.5); font-size: 0.82rem; }
    .wb-right {
        position: relative; z-index: 1;
        display: grid; grid-template-columns: repeat(2, 1fr); gap: 10px; flex-shrink: 0;
    }
    .wb-mini {
        background: rgba(255,255,255,0.1); border: 1px solid rgba(255,255,255,0.15);
        border-radius: 12px; padding: 12px 16px; text-align: center; min-width: 100px;
    }
    .wb-mini-num { color: white; font-size: 1.4rem; font-weight: 800; line-height: 1; font-family: 'JetBrains Mono', monospace; }
    .wb-mini-lbl { color: rgba(255,255,255,0.6); font-size: 0.68rem; font-weight: 600; text-transform: uppercase; letter-spacing: 0.07em; margin-top: 4px; }

    /* ===== STAT CARDS ===== */
    .stat-grid { display: grid; grid-template-columns: repeat(4, 1fr); gap: 14px; margin-bottom: 20px; }
    .sc {
        background: white; border-radius: 14px; padding: 18px 20px;
        box-shadow: 0 1px 3px rgba(0,0,0,0.06), 0 4px 12px rgba(0,0,0,0.03);
        display: flex; flex-direction: column; gap: 10px;
        transition: transform 0.15s, box-shadow 0.15s;
        position: relative; overflow: hidden;
    }
    .sc:hover { transform: translateY(-3px); box-shadow: 0 6px 24px rgba(0,0,0,0.08); }
    .sc::after {
        content: ''; position: absolute; bottom: 0; left: 0; right: 0;
        height: 3px; border-radius: 0 0 14px 14px;
    }
    .sc-blue::after  { background: linear-gradient(90deg, #0a4f8a, #2563eb); }
    .sc-gold::after  { background: linear-gradient(90deg, #d97706, #f59e0b); }
    .sc-red::after   { background: linear-gradient(90deg, #dc2626, #ef4444); }
    .sc-green::after { background: linear-gradient(90deg, #059669, #10b981); }

    .sc-top { display: flex; align-items: center; justify-content: space-between; }
    .sc-ico { width: 42px; height: 42px; border-radius: 11px; display: flex; align-items: center; justify-content: center; font-size: 1rem; }
    .sc-blue  .sc-ico { background: #eff6ff; color: #2563eb; }
    .sc-gold  .sc-ico { background: #fffbeb; color: #d97706; }
    .sc-red   .sc-ico { background: #fef2f2; color: #dc2626; }
    .sc-green .sc-ico { background: #f0fdf4; color: #059669; }
    .sc-trend { font-size: 0.7rem; font-weight: 700; padding: 3px 8px; border-radius: 6px; }
    .trend-up   { background: #f0fdf4; color: #059669; }
    .trend-warn { background: #fef2f2; color: #dc2626; }
    .trend-info { background: #eff6ff; color: #2563eb; }
    .sc-num { font-size: 2rem; font-weight: 800; color: #111827; line-height: 1; font-family: 'JetBrains Mono', monospace; }
    .sc-lbl { font-size: 0.78rem; color: #9ca3af; font-weight: 600; text-transform: uppercase; letter-spacing: 0.05em; }

    /* ===== TWO-COL LAYOUT ===== */
    .db-grid { display: grid; grid-template-columns: 1fr 380px; gap: 16px; }

    /* ===== PANEL ===== */
    .panel {
        background: white; border-radius: 14px; padding: 22px;
        box-shadow: 0 1px 3px rgba(0,0,0,0.06), 0 4px 16px rgba(0,0,0,0.03);
    }
    .panel-head {
        display: flex; align-items: center; justify-content: space-between;
        margin-bottom: 18px; padding-bottom: 14px; border-bottom: 1px solid #f3f4f6;
    }
    .panel-title { display: flex; align-items: center; gap: 9px; font-size: 0.9rem; font-weight: 800; color: #111827; }
    .pt-icon { width: 28px; height: 28px; border-radius: 7px; display: flex; align-items: center; justify-content: center; font-size: 0.8rem; }
    .pt-icon.blue   { background: #eff6ff; color: #2563eb; }
    .pt-icon.teal   { background: #f0fdfa; color: #0d9488; }
    .panel-badge { background: #f3f4f6; color: #6b7280; padding: 3px 10px; border-radius: 20px; font-size: 0.72rem; font-weight: 700; font-family: 'JetBrains Mono', monospace; }

    /* ===== CHART ===== */
    .chart-wrap { position: relative; height: 260px; }

    /* ===== QUICK LINKS ===== */
    .quick-links { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin-top: 16px; padding-top: 16px; border-top: 1px solid #f3f4f6; }
    .ql-btn { display: flex; align-items: center; gap: 8px; padding: 10px 14px; border-radius: 10px; text-decoration: none; font-size: 0.82rem; font-weight: 600; transition: all 0.18s; border: 1.5px solid transparent; }
    .ql-btn .ql-ico { width: 28px; height: 28px; border-radius: 7px; display: flex; align-items: center; justify-content: center; font-size: 0.78rem; flex-shrink: 0; }
    .ql-1 { background: #eff6ff; color: #1d4ed8; border-color: #dbeafe; }
    .ql-1:hover { background: #dbeafe; color: #1e40af; }
    .ql-1 .ql-ico { background: #dbeafe; color: #1d4ed8; }
    .ql-2 { background: #f0fdf4; color: #065f46; border-color: #d1fae5; }
    .ql-2:hover { background: #dcfce7; color: #14532d; }
    .ql-2 .ql-ico { background: #dcfce7; color: #059669; }
    .ql-3 { background: #fff7ed; color: #9a3412; border-color: #fed7aa; }
    .ql-3:hover { background: #ffedd5; color: #7c2d12; }
    .ql-3 .ql-ico { background: #ffedd5; color: #ea580c; }
    .ql-4 { background: #f5f3ff; color: #5b21b6; border-color: #ddd6fe; }
    .ql-4:hover { background: #ede9fe; color: #4c1d95; }
    .ql-4 .ql-ico { background: #ede9fe; color: #7c3aed; }

    /* ===== APPOINTMENT LIST ===== */
    .appt-list { display: flex; flex-direction: column; gap: 7px; }
    .appt-item {
        display: flex; align-items: center; gap: 10px;
        padding: 10px 12px; border-radius: 10px;
        background: #f8fafc; border: 1px solid #f3f4f6; transition: all 0.12s;
    }
    .appt-item:hover { background: #f0f9ff; border-color: #bae6fd; }
    .appt-time-col {
        font-family: 'JetBrains Mono', monospace; font-size: 0.8rem; font-weight: 700;
        color: #0a4f8a; min-width: 46px; text-align: center;
        background: #eff6ff; padding: 4px 7px; border-radius: 7px; flex-shrink: 0;
    }
    .appt-info { flex: 1; min-width: 0; }
    .appt-name { font-weight: 700; color: #111827; font-size: 0.86rem; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
    .appt-dept { font-size: 0.72rem; color: #9ca3af; margin-top: 1px; }
    .appt-bdg { display: inline-flex; align-items: center; gap: 4px; padding: 3px 8px; border-radius: 20px; font-size: 0.68rem; font-weight: 700; white-space: nowrap; flex-shrink: 0; }
    .appt-bdg::before { content: ''; width: 5px; height: 5px; border-radius: 50%; flex-shrink: 0; }
    .bdg-wait { background: #fffbeb; color: #92400e; }
    .bdg-wait::before { background: #f59e0b; }
    .bdg-recv { background: #ecfdf5; color: #065f46; }
    .bdg-recv::before { background: #10b981; }
    .bdg-done { background: #fff7ed; color: #9a3412; }
    .bdg-done::before { background: #f97316; }
    .appt-btn {
        padding: 5px 10px; background: #0a4f8a; color: white; border: none; border-radius: 7px;
        font-size: 0.74rem; font-weight: 700; text-decoration: none; white-space: nowrap; flex-shrink: 0;
        font-family: 'Plus Jakarta Sans', sans-serif; cursor: pointer; transition: background 0.15s;
    }
    .appt-btn:hover { background: #093e6e; color: white; }
    .appt-btn-done { background: #f3f4f6; color: #9ca3af; cursor: default; }
    .appt-btn-done:hover { background: #f3f4f6; color: #9ca3af; }
    .empty-appt { text-align: center; padding: 36px 20px; }
    .empty-appt .ea-icon { font-size: 2rem; margin-bottom: 10px; opacity: 0.35; }
    .empty-appt p { font-size: 0.85rem; color: #9ca3af; margin: 0; }
</style>

            <div class="db-page">

                <%-- Welcome banner --%>
                <div class="welcome-banner">
                    <div class="wb-left">
                        <div class="wb-greeting"><%= dbGreeting %>,</div>
                        <div class="wb-name"><%= dbFirstName %>!</div>
                        <div class="wb-date"><i class="fas fa-calendar-day me-1"></i><%= dbTodayStr %></div>
                    </div>
                    <div class="wb-right">
                        <div class="wb-mini">
                            <div class="wb-mini-num"><%= appointmentsToday %></div>
                            <div class="wb-mini-lbl">Lịch hẹn HN</div>
                        </div>
                        <div class="wb-mini">
                            <div class="wb-mini-num"><%= pendingAppointments %></div>
                            <div class="wb-mini-lbl">Chờ tiếp nhận</div>
                        </div>
                        <div class="wb-mini">
                            <div class="wb-mini-num"><%= totalDone %></div>
                            <div class="wb-mini-lbl">Đã nhận HN</div>
                        </div>
                        <div class="wb-mini">
                            <div class="wb-mini-num"><%= totalPatients %></div>
                            <div class="wb-mini-lbl">Tổng BN</div>
                        </div>
                    </div>
                </div>

                <%-- Stat cards --%>
                <div class="stat-grid">
                    <div class="sc sc-blue">
                        <div class="sc-top">
                            <div class="sc-ico"><i class="fas fa-users"></i></div>
                            <span class="sc-trend trend-up"><i class="fas fa-arrow-up"></i> Toàn HT</span>
                        </div>
                        <div class="sc-num"><%= totalPatients %></div>
                        <div class="sc-lbl">Tổng bệnh nhân</div>
                    </div>
                    <div class="sc sc-gold">
                        <div class="sc-top">
                            <div class="sc-ico"><i class="fas fa-calendar-check"></i></div>
                            <span class="sc-trend trend-info"><i class="fas fa-clock"></i> Hôm nay</span>
                        </div>
                        <div class="sc-num"><%= appointmentsToday %></div>
                        <div class="sc-lbl">Lịch hẹn hôm nay</div>
                    </div>
                    <div class="sc sc-red">
                        <div class="sc-top">
                            <div class="sc-ico"><i class="fas fa-exclamation-circle"></i></div>
                            <span class="sc-trend trend-warn"><i class="fas fa-bell"></i> Cần xử lý</span>
                        </div>
                        <div class="sc-num"><%= pendingAppointments %></div>
                        <div class="sc-lbl">Chờ tiếp nhận</div>
                    </div>
                    <div class="sc sc-green">
                        <div class="sc-top">
                            <div class="sc-ico"><i class="fas fa-clipboard-check"></i></div>
                            <span class="sc-trend trend-up"><i class="fas fa-check"></i> Hôm nay</span>
                        </div>
                        <div class="sc-num"><%= totalDone %></div>
                        <div class="sc-lbl">Đã tiếp nhận HN</div>
                    </div>
                </div>

                <%-- Main grid --%>
                <div class="db-grid">

                    <div class="panel">
                        <div class="panel-head">
                            <div class="panel-title">
                                <div class="pt-icon blue"><i class="fas fa-chart-line"></i></div>
                                Xu hướng đăng ký bệnh nhân (7 ngày)
                            </div>
                        </div>
                        <div class="chart-wrap">
                            <canvas id="vinChart"></canvas>
                        </div>
                        <div class="quick-links">
                            <a href="BenhNhanServlet" class="ql-btn ql-1">
                                <div class="ql-ico"><i class="fas fa-id-card"></i></div>Hồ sơ bệnh nhân
                            </a>
                            <a href="NhanKhamServlet" class="ql-btn ql-2">
                                <div class="ql-ico"><i class="fas fa-user-plus"></i></div>Tiếp nhận mới
                            </a>
                            <a href="DanhSachHenKhamServlet" class="ql-btn ql-3">
                                <div class="ql-ico"><i class="fas fa-calendar-alt"></i></div>Tất cả lịch hẹn
                            </a>
                            <a href="KetQuaCLSServlet" class="ql-btn ql-4">
                                <div class="ql-ico"><i class="fas fa-microscope"></i></div>Kết quả CLS
                            </a>
                        </div>
                    </div>

                    <div class="panel">
                        <div class="panel-head">
                            <div class="panel-title">
                                <div class="pt-icon teal"><i class="fas fa-clipboard-list"></i></div>
                                Lịch hẹn hôm nay
                            </div>
                            <span class="panel-badge">${listHenKham.size()} hẹn</span>
                        </div>
                        <div class="appt-list">
                            <c:choose>
                                <c:when test="${empty listHenKham}">
                                    <div class="empty-appt">
                                        <div class="ea-icon">📅</div>
                                        <p>Không có lịch hẹn nào hôm nay</p>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <c:forEach var="hk" items="${listHenKham}">
                                    <div class="appt-item">
                                        <div class="appt-time-col">${not empty hk.thoiGianHen ? hk.thoiGianHen : '--:--'}</div>
                                        <div class="appt-info">
                                            <div class="appt-name">${hk.hoTen}</div>
                                            <div class="appt-dept">${not empty hk.tenKhoa ? hk.tenKhoa : 'Chưa chọn khoa'}</div>
                                        </div>
                                        <c:choose>
                                            <c:when test="${hk.trangThai == 'DaNhan'}"><span class="appt-bdg bdg-recv">Đã nhận</span></c:when>
                                            <c:when test="${hk.trangThai == 'DaKham'}"><span class="appt-bdg bdg-done">Đã khám</span></c:when>
                                            <c:otherwise><span class="appt-bdg bdg-wait">Chờ</span></c:otherwise>
                                        </c:choose>
                                        <c:choose>
                                            <c:when test="${hk.trangThai == 'moi'}">
                                                <a href="NhanKhamServlet?maBN=${hk.maBenhNhan}&maHen=${hk.maCuocHen}" class="appt-btn">
                                                    <i class="fas fa-sign-in-alt"></i> Nhận
                                                </a>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="appt-btn appt-btn-done"><i class="fas fa-check"></i> Xong</span>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                    </c:forEach>
                                </c:otherwise>
                            </c:choose>
                        </div>
                    </div>

                </div><%-- end db-grid --%>

            </div><%-- end db-page --%>

        </div><%-- đóng content-body --%>
    </div><%-- đóng main-wrapper --%>

<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<script>
    const ctx = document.getElementById('vinChart').getContext('2d');
    const chartDataValues   = [<%= chartData.isEmpty()   ? "0"    : chartData   %>];
    const chartLabelsValues = [<%= chartLabels.isEmpty() ? "'--'" : chartLabels %>];

    const gradient = ctx.createLinearGradient(0, 0, 0, 260);
    gradient.addColorStop(0, 'rgba(10, 79, 138, 0.18)');
    gradient.addColorStop(1, 'rgba(10, 79, 138, 0.01)');

    new Chart(ctx, {
        type: 'line',
        data: {
            labels: chartLabelsValues,
            datasets: [{
                label: 'Bệnh nhân đăng ký',
                data: chartDataValues,
                borderColor: '#0a4f8a', backgroundColor: gradient,
                fill: true, tension: 0.45, borderWidth: 2.5,
                pointBackgroundColor: '#cfa05a', pointBorderColor: '#fff',
                pointBorderWidth: 2, pointRadius: 5, pointHoverRadius: 7
            }]
        },
        options: {
            responsive: true, maintainAspectRatio: false,
            plugins: {
                legend: { display: false },
                tooltip: {
                    backgroundColor: '#111827', titleColor: '#f9fafb',
                    bodyColor: '#d1d5db', padding: 10, cornerRadius: 8,
                    callbacks: { label: ctx => ' ' + ctx.parsed.y + ' bệnh nhân' }
                }
            },
            scales: {
                y: { beginAtZero: true, ticks: { stepSize: 1, color: '#9ca3af', font: { size: 11 } }, grid: { color: '#f3f4f6', drawBorder: false } },
                x: { ticks: { color: '#9ca3af', font: { size: 11 } }, grid: { display: false, drawBorder: false } }
            }
        }
    });
</script>

</body>
</html>
