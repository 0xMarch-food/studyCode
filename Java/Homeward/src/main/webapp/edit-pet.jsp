<%--
  Created by IntelliJ IDEA.
  User: ww
  Date: 2025/12/15
  Time: 20:38
  To change this template use File | Settings | File Templates.
--%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>编辑宠物信息</title>
    <style>
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background-color: #f4f7f6; margin: 0; padding: 20px; }
        .container { background: white; padding: 30px; border-radius: 10px; box-shadow: 0 4px 8px rgba(0,0,0,0.1); max-width: 600px; margin: 30px auto; }
        h1 { color: #333; border-bottom: 2px solid #337ab7; padding-bottom: 10px; margin-bottom: 20px; }
        label { display: block; margin-top: 10px; font-weight: bold; }
        input[type="text"], input[type="number"], select {
            width: 100%;
            padding: 8px;
            margin-top: 5px;
            margin-bottom: 15px;
            box-sizing: border-box;
            border: 1px solid #ccc;
            border-radius: 4px;
        }
        .btn-submit {
            background-color: #337ab7;
            color: white;
            padding: 10px 15px;
            border: none;
            border-radius: 4px;
            cursor: pointer;
            font-size: 16px;
        }
        .btn-submit:hover { background-color: #286090; }
        .back-link { margin-top: 20px; display: block; color: #5cb85c; text-decoration: none; }
    </style>
</head>
<body>
<div class="container">
    <h1>编辑宠物信息 (ID: <c:out value="${requestScope.pet.id}" />) 🖊️</h1>

    <form method="POST" action="pets?action=update" enctype="multipart/form-data">
        <input type="hidden" name="id" value="${requestScope.pet.id}">

        <label for="name">名字:</label>
        <input type="text" id="name" name="name" value="${requestScope.pet.name}" required>

        <label for="species">种类:</label>
        <select id="species" name="species" required>
            <option value="狗" <c:if test="${requestScope.pet.species eq '狗'}">selected</c:if>>狗</option>
            <option value="猫" <c:if test="${requestScope.pet.species eq '猫'}">selected</c:if>>猫</option>
            <option value="其他" <c:if test="${requestScope.pet.species eq '其他'}">selected</c:if>>其他</option>
        </select>

        <label for="breed">品种:</label>
        <input type="text" id="breed" name="breed" value="${requestScope.pet.breed}">

        <label for="age">年龄 (岁):</label>
        <input type="number" id="age" name="age" min="0" value="${requestScope.pet.age}" required>

        <label for="status">状态:</label>
        <input type="text" id="status" name="status" value="${requestScope.pet.status}" disabled>

        <%-- edit-pet.jsp --%>
        <form method="POST" action="pets?action=update" enctype="multipart/form-data"> <input type="hidden" name="id" value="${requestScope.pet.id}">
            <input type="hidden" name="currentPhotoPath" value="${requestScope.pet.photoPath}"> <label>当前图片:</label><br>
            <img src="uploads/<c:out value="${requestScope.pet.photoPath}" />" alt="宠物图片" style="max-width: 150px; height: auto; margin-bottom: 15px;"><br>

            <label for="photo">更换图片:</label>
            <input type="file" id="photo" name="photo" accept="image/*">

            <button type="submit" class="btn-submit">保存更改</button>
        </form>
    </form>

    <a href="pets" class="back-link">返回宠物列表</a>
</div>
</body>
</html>
</head>
<body>

</body>
</html>
