<%@ page pageEncoding="UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%
    if (session.getAttribute("userId") == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>

<%@ include file="header.jsp" %>

<style>
    @import url('https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700&family=JetBrains+Mono:wght@400;500&display=swap');

    /* ===== RESET & BASE ===== */
    .nhap-page * { box-sizing: border-box; }
    .nhap-page {
        font-family: 'Plus Jakarta Sans', sans-serif;
        background: #f0f4f8;
        min-height: 100%;
    }

    /* ===== LAYOUT ===== */
    .nhap-wrap {
        max-width: 920px;
        margin: 0 auto;
        padding: 0 4px;
    }

    /* ===== PAGE HEADER ===== */
    .nhap-hero {
        background: linear-gradient(135deg, #0a4f8a 0%, #0d6e6e 100%);
        border-radius: 16px;
        padding: 28px 32px;
        margin-bottom: 24px;
        display: flex;
        align-items: center;
        justify-content: space-between;
        position: relative;
        overflow: hidden;
    }
    .nhap-hero::before {
        content: '';
        position: absolute;
        top: -40px; right: -40px;
        width: 180px; height: 180px;
        background: rgba(255,255,255,0.06);
        border-radius: 50%;
    }
    .nhap-hero::after {
        content: '';
        position: absolute;
        bottom: -60px; right: 80px;
        width: 240px; height: 240px;
        background: rgba(255,255,255,0.04);
        border-radius: 50%;
    }
    .nhap-hero-left { position: relative; z-index: 1; }
    .nhap-hero-badge {
        display: inline-flex; align-items: center; gap: 6px;
        background: rgba(255,255,255,0.15);
        color: #a7f3d0;
        font-size: 0.72rem; font-weight: 600;
        text-transform: uppercase; letter-spacing: 0.1em;
        padding: 4px 12px; border-radius: 20px;
        margin-bottom: 10px;
    }
    .nhap-hero h1 {
        color: white; font-size: 1.6rem; font-weight: 700;
        margin: 0 0 6px 0; line-height: 1.2;
    }
    .nhap-hero p {
        color: rgba(255,255,255,0.65); font-size: 0.88rem; margin: 0;
    }
    .nhap-hero-back {
        position: relative; z-index: 1;
        display: inline-flex; align-items: center; gap: 8px;
        background: rgba(255,255,255,0.12);
        color: white; text-decoration: none;
        padding: 10px 18px; border-radius: 10px;
        font-size: 0.85rem; font-weight: 500;
        border: 1px solid rgba(255,255,255,0.2);
        transition: all 0.2s;
        white-space: nowrap;
    }
    .nhap-hero-back:hover {
        background: rgba(255,255,255,0.22);
        color: white;
        transform: translateX(-2px);
    }

    /* ===== INFO CARD ===== */
    .patient-card {
        background: white;
        border-radius: 14px;
        padding: 0;
        box-shadow: 0 1px 3px rgba(0,0,0,0.06), 0 4px 16px rgba(0,0,0,0.04);
        margin-bottom: 20px;
        overflow: hidden;
    }
    .patient-card-header {
        background: linear-gradient(90deg, #f0fdf4, #ecfdf5);
        padding: 14px 22px;
        display: flex; align-items: center; gap: 10px;
        border-bottom: 1px solid #d1fae5;
    }
    .patient-card-header .dot {
        width: 8px; height: 8px;
        background: #059669; border-radius: 50%;
        box-shadow: 0 0 0 3px rgba(5,150,105,0.2);
    }
    .patient-card-header span {
        font-size: 0.75rem; font-weight: 700;
        text-transform: uppercase; letter-spacing: 0.08em;
        color: #065f46;
    }
    .patient-card-body { padding: 20px 22px; }
    .patient-grid {
        display: grid;
        grid-template-columns: repeat(3, 1fr);
        gap: 16px;
    }
    @media (max-width: 640px) { .patient-grid { grid-template-columns: repeat(2, 1fr); } }
    .patient-field .pf-label {
        font-size: 0.72rem; color: #9ca3af; font-weight: 500;
        text-transform: uppercase; letter-spacing: 0.06em; margin-bottom: 4px;
    }
    .patient-field .pf-value {
        font-size: 0.92rem; font-weight: 600; color: #111827;
    }
    .patient-field .pf-value.highlight { color: #059669; }
    .patient-field .pf-value.mono {
        font-family: 'JetBrains Mono', monospace;
        font-size: 0.85rem; color: #6366f1;
    }

    /* ===== FORM CARD ===== */
    .form-main {
        background: white;
        border-radius: 14px;
        box-shadow: 0 1px 3px rgba(0,0,0,0.06), 0 4px 16px rgba(0,0,0,0.04);
        overflow: hidden;
    }

    /* Section header */
    .form-section {
        padding: 24px 28px;
        border-bottom: 1px solid #f3f4f6;
    }
    .form-section:last-child { border-bottom: none; }
    .section-title {
        display: flex; align-items: center; gap: 10px;
        margin-bottom: 18px;
    }
    .section-title .icon-box {
        width: 32px; height: 32px;
        border-radius: 8px;
        display: flex; align-items: center; justify-content: center;
        font-size: 0.95rem; flex-shrink: 0;
    }
    .icon-box.blue  { background: #eff6ff; color: #2563eb; }
    .icon-box.green { background: #f0fdf4; color: #059669; }
    .icon-box.amber { background: #fffbeb; color: #d97706; }
    .icon-box.purple{ background: #f5f3ff; color: #7c3aed; }
    .section-title h3 {
        font-size: 0.95rem; font-weight: 700; color: #111827; margin: 0;
    }
    .section-title p {
        font-size: 0.78rem; color: #9ca3af; margin: 2px 0 0 0;
    }

    /* Form fields */
    .fld { margin-bottom: 16px; }
    .fld:last-child { margin-bottom: 0; }
    .fld label {
        display: flex; align-items: center; gap: 6px;
        font-size: 0.82rem; font-weight: 600; color: #374151;
        margin-bottom: 7px;
    }
    .fld label .req { color: #ef4444; font-size: 0.9rem; }
    .fld label .tag {
        font-size: 0.68rem; font-weight: 600;
        background: #f3f4f6; color: #6b7280;
        padding: 1px 7px; border-radius: 10px;
        text-transform: uppercase; letter-spacing: 0.05em;
    }

    .fld select, .fld textarea {
        width: 100%;
        padding: 11px 14px;
        border: 1.5px solid #e5e7eb;
        border-radius: 10px;
        font-size: 0.9rem;
        font-family: 'Plus Jakarta Sans', sans-serif;
        background: #fafafa;
        color: #111827;
        outline: none;
        transition: border-color 0.2s, box-shadow 0.2s, background 0.2s;
        appearance: none;
    }
    .fld select {
        background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 12 12'%3E%3Cpath fill='%236b7280' d='M6 8L1 3h10z'/%3E%3C/svg%3E");
        background-repeat: no-repeat;
        background-position: right 14px center;
        padding-right: 36px;
    }
    .fld textarea {
        resize: vertical;
        min-height: 120px;
        line-height: 1.65;
        font-family: 'JetBrains Mono', monospace;
        font-size: 0.87rem;
    }
    .fld select:focus, .fld textarea:focus {
        border-color: #059669;
        box-shadow: 0 0 0 3px rgba(5,150,105,0.12);
        background: white;
    }

    .char-bar {
        display: flex; justify-content: space-between; align-items: center;
        margin-top: 6px;
    }
    .char-bar .hint-txt { font-size: 0.75rem; color: #9ca3af; }
    .char-count { font-size: 0.75rem; color: #9ca3af; font-family: 'JetBrains Mono', monospace; }
    .char-count.warn { color: #f59e0b; }
    .char-count.danger { color: #ef4444; }

    /* Progress bar under textarea */
    .char-progress {
        height: 2px; background: #f3f4f6; border-radius: 2px;
        margin-top: 4px; overflow: hidden;
    }
    .char-progress-bar {
        height: 100%; background: #059669;
        border-radius: 2px; transition: width 0.1s, background 0.2s;
    }

    /* ===== UPLOAD ZONE ===== */
    .upload-zone {
        border: 2px dashed #e5e7eb;
        border-radius: 12px;
        padding: 36px 24px;
        text-align: center;
        cursor: pointer;
        transition: all 0.25s;
        background: #fafafa;
        position: relative;
    }
    .upload-zone:hover {
        border-color: #059669;
        background: #f0fdf4;
    }
    .upload-zone.has-file {
        border-color: #059669;
        background: #f0fdf4;
        border-style: solid;
    }
    .upload-icon {
        width: 52px; height: 52px;
        background: linear-gradient(135deg, #d1fae5, #a7f3d0);
        border-radius: 14px;
        display: flex; align-items: center; justify-content: center;
        font-size: 1.4rem;
        margin: 0 auto 12px;
        transition: transform 0.2s;
    }
    .upload-zone:hover .upload-icon { transform: scale(1.08); }
    .upload-title { font-weight: 600; color: #374151; font-size: 0.92rem; margin-bottom: 4px; }
    .upload-sub { font-size: 0.78rem; color: #9ca3af; }
    .upload-types {
        display: flex; justify-content: center; gap: 6px; margin-top: 10px;
    }
    .upload-types span {
        font-size: 0.7rem; font-weight: 600;
        background: white; color: #6b7280;
        border: 1px solid #e5e7eb;
        padding: 2px 8px; border-radius: 6px;
    }
    #previewAnh {
        max-width: 100%; max-height: 280px;
        border-radius: 10px; margin-top: 16px;
        display: none;
        box-shadow: 0 4px 20px rgba(0,0,0,0.12);
    }

    /* ===== FOOTER ACTIONS ===== */
    .form-footer {
        padding: 20px 28px;
        background: #f8fafc;
        border-top: 1px solid #f3f4f6;
        display: flex;
        align-items: center;
        justify-content: space-between;
        gap: 12px;
    }
    .footer-note {
        font-size: 0.78rem; color: #9ca3af;
        display: flex; align-items: center; gap: 6px;
    }
    .footer-note i { color: #d1d5db; }
    .footer-btns { display: flex; gap: 10px; }

    .btn-huy {
        padding: 10px 22px;
        background: white;
        color: #374151;
        border: 1.5px solid #e5e7eb;
        border-radius: 10px;
        font-size: 0.9rem; font-weight: 600;
        cursor: pointer; text-decoration: none;
        display: inline-flex; align-items: center; gap: 7px;
        transition: all 0.2s;
        font-family: 'Plus Jakarta Sans', sans-serif;
    }
    .btn-huy:hover { background: #f9fafb; border-color: #d1d5db; color: #374151; }

    .btn-luu {
        padding: 10px 26px;
        background: linear-gradient(135deg, #059669, #0d9488);
        color: white;
        border: none;
        border-radius: 10px;
        font-size: 0.9rem; font-weight: 700;
        cursor: pointer;
        display: inline-flex; align-items: center; gap: 8px;
        transition: all 0.2s;
        box-shadow: 0 2px 8px rgba(5,150,105,0.3);
        font-family: 'Plus Jakarta Sans', sans-serif;
        position: relative; overflow: hidden;
    }
    .btn-luu::before {
        content: '';
        position: absolute; inset: 0;
        background: rgba(255,255,255,0);
        transition: background 0.2s;
    }
    .btn-luu:hover { transform: translateY(-1px); box-shadow: 0 6px 20px rgba(5,150,105,0.35); }
    .btn-luu:hover::before { background: rgba(255,255,255,0.08); }
    .btn-luu:active { transform: translateY(0); }
    .btn-luu:disabled {
        opacity: 0.7; cursor: not-allowed; transform: none;
        box-shadow: none;
    }

    /* ===== STEP INDICATOR ===== */
    .steps {
        display: flex; align-items: center; gap: 0;
        margin-bottom: 24px;
    }
    .step {
        display: flex; align-items: center; gap: 8px;
        flex: 1;
    }
    .step-circle {
        width: 28px; height: 28px;
        border-radius: 50%;
        display: flex; align-items: center; justify-content: center;
        font-size: 0.78rem; font-weight: 700;
        flex-shrink: 0;
    }
    .step.active .step-circle { background: #059669; color: white; }
    .step.done .step-circle { background: #d1fae5; color: #059669; }
    .step.todo .step-circle { background: #f3f4f6; color: #9ca3af; }
    .step-label { font-size: 0.8rem; font-weight: 600; }
    .step.active .step-label { color: #059669; }
    .step.done .step-label { color: #059669; }
    .step.todo .step-label { color: #9ca3af; }
    .step-line { flex: 1; height: 1px; background: #e5e7eb; margin: 0 8px; }
    .step-line.done { background: #059669; }
</style>

            <%-- ===== NỘI DUNG ===== --%>
            <div class="nhap-page">
            <div class="nhap-wrap">

                <%-- Hero header --%>
                <div class="nhap-hero">
                    <div class="nhap-hero-left">
                        <div class="nhap-hero-badge">
                            <i class="fas fa-flask"></i>
                            Cận lâm sàng
                        </div>
                        <h1>Nhập kết quả xét nghiệm</h1>
                        <p>Điền đầy đủ thông tin để hoàn thành yêu cầu CLS</p>
                    </div>
                    <a href="KetQuaCLSServlet" class="nhap-hero-back">
                        <i class="fas fa-arrow-left"></i> Quay lại
                    </a>
                </div>

                <%-- Step indicator --%>
                <div class="steps">
                    <div class="step done">
                        <div class="step-circle"><i class="fas fa-check" style="font-size:0.7rem"></i></div>
                        <span class="step-label">Chỉ định CLS</span>
                    </div>
                    <div class="step-line done"></div>
                    <div class="step active">
                        <div class="step-circle">2</div>
                        <span class="step-label">Nhập kết quả</span>
                    </div>
                    <div class="step-line"></div>
                    <div class="step todo">
                        <div class="step-circle">3</div>
                        <span class="step-label">Bác sĩ duyệt</span>
                    </div>
                </div>

                <%-- Thông tin bệnh nhân --%>
                <c:if test="${not empty chiTiet}">
                <div class="patient-card">
                    <div class="patient-card-header">
                        <div class="dot"></div>
                        <span>Thông tin yêu cầu CLS</span>
                    </div>
                    <div class="patient-card-body">
                        <div class="patient-grid">
                            <div class="patient-field">
                                <div class="pf-label">Bệnh nhân</div>
                                <div class="pf-value">${chiTiet.hoTenBN}</div>
                            </div>
                            <div class="patient-field">
                                <div class="pf-label">Mã bệnh nhân</div>
                                <div class="pf-value mono">BN#${chiTiet.maBenhNhan}</div>
                            </div>
                            <div class="patient-field">
                                <div class="pf-label">Dịch vụ CLS</div>
                                <div class="pf-value highlight">${chiTiet.tenDichVu}</div>
                            </div>
                            <div class="patient-field">
                                <div class="pf-label">Loại dịch vụ</div>
                                <div class="pf-value">${not empty chiTiet.loaiDichVu ? chiTiet.loaiDichVu : '—'}</div>
                            </div>
                            <div class="patient-field">
                                <div class="pf-label">Ngày yêu cầu</div>
                                <div class="pf-value">${chiTiet.ngayYeuCau}</div>
                            </div>
                            <div class="patient-field">
                                <div class="pf-label">Phiếu khám</div>
                                <div class="pf-value mono">#${chiTiet.maPhieuKham}</div>
                            </div>
                        </div>
                    </div>
                </div>
                </c:if>

                <%-- Form chính --%>
                <div class="form-main">
                    <form method="post" action="KetQuaCLSServlet" enctype="multipart/form-data" id="formNhap">
                        <input type="hidden" name="action" value="luu">
                        <input type="hidden" name="maChiTietYeuCau" value="${chiTiet.maChiTietYeuCau}">

                        <%-- Section 1: Người thực hiện --%>
                        <div class="form-section">
                            <div class="section-title">
                                <div class="icon-box blue"><i class="fas fa-user-md"></i></div>
                                <div>
                                    <h3>Người thực hiện</h3>
                                    <p>Kỹ thuật viên thực hiện xét nghiệm</p>
                                </div>
                            </div>
                            <div class="fld">
                                <label>
                                    <i class="fas fa-user-circle" style="color:#9ca3af;font-size:0.85rem"></i>
                                    Kỹ thuật viên thực hiện
                                </label>
                                <select name="kyThuatVien">
                                    <option value="">— Chọn kỹ thuật viên —</option>
                                    <c:forEach var="nv" items="${danhSachNhanVien}">
                                        <option value="${nv[0]}"
                                            ${nv[0] == sessionScope.maNhanVien.toString() ? 'selected' : ''}>
                                            ${nv[1]}
                                        </option>
                                    </c:forEach>
                                </select>
                            </div>
                        </div>

                        <%-- Section 2: Kết quả --%>
                        <div class="form-section">
                            <div class="section-title">
                                <div class="icon-box green"><i class="fas fa-microscope"></i></div>
                                <div>
                                    <h3>Kết quả xét nghiệm</h3>
                                    <p>Nhập số liệu và mô tả chi tiết</p>
                                </div>
                            </div>

                            <div class="fld">
                                <label>
                                    <i class="fas fa-file-medical" style="color:#9ca3af;font-size:0.85rem"></i>
                                    Mô tả kết quả <span class="req">*</span>
                                    <span class="tag">Bắt buộc</span>
                                </label>
                                <textarea name="ketQuaMoTa" id="ketQuaMoTa"
                                          placeholder="Ví dụ:&#10;Bạch cầu (WBC):   7.5 G/L    ✓ Bình thường (4.0–10.0)&#10;Hồng cầu (RBC):   4.8 T/L    ✓ Bình thường (4.5–5.5)&#10;Hemoglobin (Hb):  14.2 g/dL  ✓ Bình thường (12–17)&#10;Tiểu cầu (PLT):   250 G/L    ✓ Bình thường (150–400)"
                                          oninput="updateCounter(this,'counter1',2000,'prog1')"
                                          style="min-height:160px" required></textarea>
                                <div class="char-progress"><div class="char-progress-bar" id="prog1" style="width:0%"></div></div>
                                <div class="char-bar">
                                    <span class="hint-txt">Dùng dấu tab hoặc khoảng trắng để căn chỉnh bảng số liệu</span>
                                    <span class="char-count" id="counter1">0 / 2000</span>
                                </div>
                            </div>

                            <div class="fld">
                                <label>
                                    <i class="fas fa-comment-medical" style="color:#9ca3af;font-size:0.85rem"></i>
                                    Kết luận sơ bộ
                                    <span class="tag">Tùy chọn</span>
                                </label>
                                <textarea name="ketLuan" id="ketLuan" rows="3"
                                          placeholder="Ví dụ: Kết quả trong giới hạn bình thường. Không phát hiện bất thường..."
                                          oninput="updateCounter(this,'counter2',500,'prog2')"></textarea>
                                <div class="char-progress"><div class="char-progress-bar" id="prog2" style="width:0%"></div></div>
                                <div class="char-bar">
                                    <span class="hint-txt">Bác sĩ có thể bổ sung khi duyệt</span>
                                    <span class="char-count" id="counter2">0 / 500</span>
                                </div>
                            </div>
                        </div>

                        <%-- Section 3: Ảnh --%>
                        <div class="form-section">
                            <div class="section-title">
                                <div class="icon-box purple"><i class="fas fa-image"></i></div>
                                <div>
                                    <h3>Ảnh đính kèm</h3>
                                    <p>X-quang, siêu âm, hình chụp kết quả</p>
                                </div>
                            </div>

                            <div class="upload-zone" id="uploadZone"
                                 onclick="document.getElementById('anhKetQua').click()">
                                <div class="upload-icon">📎</div>
                                <div class="upload-title" id="uploadText">Nhấn để chọn ảnh hoặc kéo thả vào đây</div>
                                <div class="upload-sub">Tối đa 16MB mỗi file</div>
                                <div class="upload-types">
                                    <span>JPG</span><span>PNG</span><span>GIF</span><span>WEBP</span>
                                </div>
                                <img id="previewAnh" alt="Preview">
                            </div>
                            <input type="file" name="anhKetQua" id="anhKetQua"
                                   accept="image/*" style="display:none"
                                   onchange="previewImage(this)">
                        </div>

                        <%-- Footer actions --%>
                        <div class="form-footer">
                            <div class="footer-note">
                                <i class="fas fa-lock"></i>
                                Dữ liệu được lưu bảo mật theo chuẩn y tế
                            </div>
                            <div class="footer-btns">
                                <a href="KetQuaCLSServlet" class="btn-huy">
                                    <i class="fas fa-times"></i> Hủy
                                </a>
                                <button type="submit" class="btn-luu" id="btnLuu">
                                    <i class="fas fa-save"></i> Lưu kết quả
                                </button>
                            </div>
                        </div>

                    </form>
                </div>

            </div><%-- end nhap-wrap --%>
            </div><%-- end nhap-page --%>

        </div><%-- đóng content-body --%>
    </div><%-- đóng main-wrapper --%>

<script>
    function updateCounter(el, counterId, max, progId) {
        const len = el.value.length;
        const pct = (len / max) * 100;
        const counter = document.getElementById(counterId);
        const prog = document.getElementById(progId);

        if (len > max) el.value = el.value.substring(0, max);
        counter.textContent = len + ' / ' + max;
        counter.className = 'char-count' + (pct > 90 ? ' danger' : pct > 75 ? ' warn' : '');
        if (prog) {
            prog.style.width = Math.min(pct, 100) + '%';
            prog.style.background = pct > 90 ? '#ef4444' : pct > 75 ? '#f59e0b' : '#059669';
        }
    }

    function previewImage(input) {
        const zone = document.getElementById('uploadZone');
        const img  = document.getElementById('previewAnh');
        const text = document.getElementById('uploadText');
        if (input.files && input.files[0]) {
            const reader = new FileReader();
            reader.onload = e => {
                img.src = e.target.result;
                img.style.display = 'block';
                zone.classList.add('has-file');
                text.textContent = '✓ ' + input.files[0].name;
            };
            reader.readAsDataURL(input.files[0]);
        }
    }

    // Drag & drop
    const zone = document.getElementById('uploadZone');
    zone.addEventListener('dragover', e => { e.preventDefault(); zone.style.borderColor = '#059669'; });
    zone.addEventListener('dragleave', () => { zone.style.borderColor = ''; });
    zone.addEventListener('drop', e => {
        e.preventDefault();
        const fi = document.getElementById('anhKetQua');
        fi.files = e.dataTransfer.files;
        previewImage(fi);
    });

    // Disable submit
    document.getElementById('formNhap').addEventListener('submit', function() {
        const btn = document.getElementById('btnLuu');
        btn.disabled = true;
        btn.innerHTML = '<i class="fas fa-spinner fa-spin"></i> Đang lưu...';
    });
</script>

</body>
</html>
