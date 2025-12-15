<%--
  Created by IntelliJ IDEA.
  User: ww
  Date: 2025/12/15
  Time: 20:20
  To change this template use File | Settings | File Templates.
--%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>领养宠物申请表</title>
    <style>
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background-color: #f4f7f6; margin: 0; padding: 20px; }
        .container { background: white; padding: 30px; border-radius: 10px; box-shadow: 0 4px 8px rgba(0,0,0,0.1); max-width: 600px; margin: 30px auto; }
        h1 { color: #333; border-bottom: 2px solid #f0ad4e; padding-bottom: 10px; margin-bottom: 20px; }
        p.pet-info { background-color: #fffbe6; border-left: 5px solid #ffcc00; padding: 10px; margin-bottom: 20px; font-size: 1.1em; }
        label { display: block; margin-top: 10px; font-weight: bold; }
        input[type="text"], input[type="email"] {
            width: 100%;
            padding: 8px;
            margin-top: 5px;
            margin-bottom: 15px;
            box-sizing: border-box;
            border: 1px solid #ccc;
            border-radius: 4px;
        }
        .btn-submit {
            background-color: #f0ad4e;
            color: white;
            padding: 10px 15px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 16px;
        }
        .btn-submit:hover { background-color: #ec971f; }
        .back-link { margin-top: 20px; display: block; color: #5cb85c; text-decoration: none; }
    </style>
</head>
<body>
<div class="container">
    <h1>申请领养宠物: ${requestScope.petName}</h1>

    <c:if test="${requestScope.petId == null}">
        <p class="fail">错误：未指定要领养的宠物ID。</p>
        <a href="pets" class="back-link">返回宠物列表</a>
    </c:if>

    <c:if test="${requestScope.petId != null}">
        <form method="POST" action="pets?action=completeAdopt&id=${requestScope.petId}">

            <p class="pet-info">您正在申请领养 ID 为 <strong>${requestScope.petId}</strong> 的宠物。</p>

            <label for="firstName">姓:</label>
            <input type="text" id="firstName" name="firstName" required>

            <label for="lastName">名:</label>
            <input type="text" id="lastName" name="lastName" required>

            <label for="email">邮箱 (Email):</label>
            <input type="email" id="email" name="email" required>

            <label for="phone">电话号码:</label>
            <input type="text" id="phone" name="phone" required>

            <label for="address">住址:</label>
            <input type="text" id="address" name="address" required>

            <button type="submit" class="btn-submit">确认提交领养申请</button>
        </form>
    </c:if>

    <a href="pets" class="back-link">返回宠物列表</a>
</div>
</body>
</html>
