<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng nhập hệ thống | Vinmec Healthcare System</title>
    
    <link href="https://fonts.googleapis.com/css2?family=Lato:wght@300;400;700&family=Playfair+Display:wght@700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <style>
        /* --- BRAND COLORS (VINMEC PALETTE) --- */
        :root {
            --vin-blue: #0f4c81;       /* Xanh thương hiệu */
            --vin-blue-dark: #0a355c;  /* Xanh đậm hơn cho hover */
            --vin-gold: #cfa05a;       /* Vàng đồng sang trọng */
            --vin-gray: #f8f9fa;
            --text-dark: #333333;
        }

        * { box-sizing: border-box; margin: 0; padding: 0; }
        
        body {
            font-family: 'Lato', sans-serif;
            background-color: #e9ecef;
            height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            background-image: url('https://img.freepik.com/free-photo/blur-hospital_1203-7972.jpg?w=1380'); /* Ảnh nền mờ nhẹ */
            background-size: cover;
            background-position: center;
            backdrop-filter: blur(4px); /* Làm mờ nền để nổi bật form */
        }

        /* --- CONTAINER --- */
        .login-wrapper {
            display: flex;
            width: 1100px;
            height: 650px;
            background: white;
            border-radius: 4px; /* Vinmec thường dùng bo góc nhẹ hoặc vuông vức */
            box-shadow: 0 20px 50px rgba(15, 76, 129, 0.2);
            overflow: hidden;
        }

        /* --- LEFT SIDE (IMAGE & BRANDING) --- */
        .brand-side {
            flex: 1.3;
            background: linear-gradient(160deg, rgba(15, 76, 129, 0.95) 0%, rgba(10, 40, 70, 0.9) 100%), 
                        url('https://cdn.glitch.global/c6d30294-3990-488f-9a1d-720c1598502f/hospital-bg.jpg?v=1642'); /* Thay bằng ảnh thực tế của Vinmec nếu có */
            background-size: cover;
            background-position: center;
            color: white;
            padding: 60px;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            position: relative;
        }

        .brand-side::after {
            content: '';
            position: absolute;
            top: 0; left: 0; bottom: 0; width: 5px;
            background-color: var(--vin-gold); /* Viền vàng bên trái đặc trưng */
        }

        .brand-header h1 {
            font-family: 'Playfair Display', serif; /* Font có chân cho tiêu đề sang trọng */
            font-size: 42px;
            margin-bottom: 15px;
            letter-spacing: 1px;
        }
        
        .brand-header span {
            color: var(--vin-gold);
        }

        .brand-desc {
            font-size: 16px;
            line-height: 1.8;
            font-weight: 300;
            opacity: 0.9;
            border-top: 1px solid rgba(255,255,255,0.2);
            padding-top: 20px;
            margin-top: 20px;
        }

        .features { margin-top: auto; }
        .feature-item {
            display: flex; align-items: center; margin-bottom: 15px; font-size: 15px;
        }
        .feature-item i {
            color: var(--vin-gold);
            margin-right: 15px;
            font-size: 18px;
        }

        /* --- RIGHT SIDE (FORM) --- */
        .form-side {
            flex: 1;
            padding: 60px 50px;
            display: flex;
            flex-direction: column;
            justify-content: center;
            background-color: #ffffff;
        }

        .logo-area {
            text-align: center;
            margin-bottom: 40px;
        }
        
        /* Mô phỏng Logo Vinmec bằng Text và Icon */
        .logo-text {
            font-size: 28px;
            font-weight: 700;
            color: var(--vin-blue);
            letter-spacing: 2px;
            text-transform: uppercase;
        }
        .logo-sub {
            font-size: 12px;
            color: var(--vin-gold);
            letter-spacing: 4px;
            text-transform: uppercase;
            font-weight: 600;
            margin-top: 5px;
            display: block;
        }

        .form-title {
            font-size: 20px;
            color: #555;
            margin-bottom: 30px;
            text-align: center;
            font-weight: 400;
        }

        /* --- INPUTS --- */
        .floating-label {
            position: relative;
            margin-bottom: 25px;
        }

        .floating-label input {
            width: 100%;
            padding: 15px 15px 15px 45px;
            border: 1px solid #ddd;
            border-radius: 4px;
            font-size: 15px;
            outline: none;
            transition: 0.3s;
            color: var(--text-dark);
        }

        .floating-label i {
            position: absolute;
            left: 15px;
            top: 50%;
            transform: translateY(-50%);
            color: #999;
            transition: 0.3s;
        }

        .floating-label input:focus {
            border-color: var(--vin-blue);
            box-shadow: 0 0 0 3px rgba(15, 76, 129, 0.1);
        }
        
        .floating-label input:focus + i {
            color: var(--vin-blue);
        }

        /* --- BUTTON --- */
        .btn-submit {
            width: 100%;
            padding: 16px;
            background-color: var(--vin-blue);
            color: white;
            border: none;
            border-radius: 4px;
            font-size: 16px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 1px;
            cursor: pointer;
            transition: all 0.3s;
            box-shadow: 0 4px 15px rgba(15, 76, 129, 0.3);
        }

        .btn-submit:hover {
            background-color: var(--vin-blue-dark);
            transform: translateY(-2px);
        }

        /* --- EXTRAS --- */
        .form-footer {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
            font-size: 14px;
            color: #666;
        }
        
        .form-footer a {
            color: var(--vin-blue);
            text-decoration: none;
            font-weight: 600;
        }
        
        .form-footer a:hover { text-decoration: underline; color: var(--vin-gold); }

        .copyright {
            margin-top: auto;
            text-align: center;
            font-size: 12px;
            color: #aaa;
            border-top: 1px solid #eee;
            padding-top: 20px;
        }

        .error-box {
            background-color: #fff3cd;
            color: #856404;
            border: 1px solid #ffeeba;
            padding: 12px;
            border-radius: 4px;
            margin-bottom: 20px;
            font-size: 14px;
            display: flex;
            align-items: center;
        }
        .error-box i { margin-right: 10px; }

        /* --- RESPONSIVE --- */
        @media (max-width: 900px) {
            .login-wrapper { width: 90%; height: auto; flex-direction: column; }
            .brand-side { padding: 40px; flex: 0.5; }
            .form-side { padding: 40px 30px; }
            .brand-header h1 { font-size: 32px; }
        }
    </style>
</head>
<body>

    <div class="login-wrapper">
        <div class="brand-side">
            <div class="brand-header">
                <h1>MEKONG<span> MEC</span></h1>
                <p style="font-size: 18px; font-weight: 300; margin-top: -10px;">Healthcare System</p>
                
                <div class="brand-desc">
                    Kết nối tinh hoa, tận tâm chăm sóc.<br>
                    Hệ thống quản lý bệnh viện thông minh tiêu chuẩn quốc tế JCI.
                </div>
            </div>

            <div class="features">
                <div class="feature-item">
                    <i class="fas fa-star"></i> Tiêu chuẩn an toàn quốc tế
                </div>
                <div class="feature-item">
                    <i class="fas fa-shield-alt"></i> Bảo mật thông tin tuyệt đối
                </div>
                <div class="feature-item">
                    <i class="fas fa-user-md"></i> Dành riêng cho cán bộ nhân viên
                </div>
            </div>
        </div>

        <div class="form-side">
            <div class="logo-area">
                <i class="fas fa-hospital-user fa-3x" style="color: var(--vin-blue); margin-bottom: 10px;"></i>
                <div class="logo-text">ĐĂNG NHẬP</div>
                <span class="logo-sub">Hệ thống thông tin bệnh viện</span>
            </div>

            <% if (request.getAttribute("error") != null) { %>
                <div class="error-box">
                    <i class="fas fa-exclamation-triangle"></i>
                    ${error}
                </div>
            <% } %>

            <form action="LoginServlet" method="post">
                <div class="floating-label">
                    <input type="text" name="username" placeholder="Mã nhân viên / Email" required autofocus>
                    <i class="fas fa-user-tie"></i>
                </div>

                <div class="floating-label">
                    <input type="password" name="password" placeholder="Mật khẩu" required>
                    <i class="fas fa-key"></i>
                </div>

                <div class="form-footer">
                    <label style="cursor: pointer; display: flex; align-items: center;">
                        <input type="checkbox" style="margin-right: 8px;"> Ghi nhớ tài khoản
                    </label>
                    <a href="#">Quên mật khẩu?</a>
                </div>

                <button type="submit" class="btn-submit">
                    Truy cập hệ thống <i class="fas fa-arrow-right" style="margin-left: 10px; font-size: 14px;"></i>
                </button>
            </form>

            <div class="copyright">
                &copy; 2024 <strong>Mekong Healthcare System</strong>. All rights reserved.<br>
                Hỗ trợ kỹ thuật: IT Helpdesk (Ext: 1080)
            </div>
        </div>
    </div>

</body>
</html>