<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<html>
<head>
    <title>Đăng ký tài khoản bệnh nhân</title>
</head>
<body>

<h2>Đăng ký tài khoản bệnh nhân</h2>

<form action="register-patient" method="post">
    Họ tên:<br>
    <input type="text" name="fullname" required><br><br>

    Tên đăng nhập:<br>
    <input type="text" name="username" required><br><br>

    Mật khẩu:<br>
    <input type="password" name="password" required><br><br>

    <button type="submit">Đăng ký</button>
</form>

<p style="color:red">
    ${mess}
</p>

</body>
</html>
