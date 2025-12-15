<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>管理员登录</title>
    <style>
        /* 保持统一的风格 */
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background-color: #f4f7f6; display: flex; justify-content: center; align-items: center; height: 100vh; margin: 0; }
        .login-container { background: white; padding: 40px; border-radius: 10px; box-shadow: 0 4px 12px rgba(0,0,0,0.15); max-width: 400px; width: 100%; }
        h1 { color: #333; text-align: center; margin-bottom: 30px; }
        label { display: block; margin-top: 15px; font-weight: bold; color: #555; }
        input[type="text"], input[type="password"] {
            width: 93%;
            padding: 12px;
            margin-top: 5px;
            margin-bottom: 20px;
            border: 1px solid #ccc;
            border-radius: 6px;
            box-sizing: border-box;
        }
        .btn-submit {
            background-color: #337ab7;
            color: white;
            padding: 12px 20px;
            border: none;
            border-radius: 6px;
            cursor: pointer;
            font-size: 16px;
            width: 100%;
            transition: background-color 0.3s;
        }
        .btn-submit:hover { background-color: #286090; }
        .error, .message { padding: 10px; border-radius: 4px; margin-bottom: 15px; text-align: center; }
        .error { background-color: #f2dede; color: #a94442; border: 1px solid #ebccd1; }
        .message { background-color: #dff0d8; color: #3c763d; border: 1px solid #d6e9c6; }
    </style>
</head>
<body>
<div class="login-container">
    <h1>管理员登录</h1>

    <c:if test="${not empty requestScope.errorMessage}">
        <p class="error"><c:out value="${requestScope.errorMessage}" /></p>
    </c:if>

    <c:if test="${param.msg == 'unauthorized'}">
        <p class="error">请先登录以访问管理功能。</p>
    </c:if>

    <c:if test="${param.msg == 'loggedout'}">
        <p class="message">您已成功退出登录。</p>
    </c:if>

    <form method="POST" action="login">
        <label for="username">用户名:</label>
        <input type="text" id="username" name="username" required>

        <label for="password">密码:</label>
        <input type="password" id="password" name="password" required>

        <button type="submit" class="btn-submit">登录</button>
        <a href="pets" style="display: block; text-align: center; margin-top: 20px; color: #337ab7;">返回宠物列表</a>
    </form>
</div>
</body>
</html>