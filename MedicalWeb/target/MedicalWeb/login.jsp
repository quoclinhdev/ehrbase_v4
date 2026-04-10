<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
    <title>Đăng Nhập</title>
</head>
<body>

<h2>Đăng Nhập</h2>

<form action="LoginServlet" method="post">
    <input type="text" name="username" placeholder="Tên đăng nhập" required><br><br>
    <input type="password" name="password" placeholder="Mật khẩu" required><br><br>
    <button type="submit">Đăng nhập</button>
</form>

<p style="color:red;">
    ${error}
</p>

</body>
</html>
