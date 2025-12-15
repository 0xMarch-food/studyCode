<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="false" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>宠物领养中心</title>
    <style>
        body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background-color: #f4f7f6; margin: 0; padding: 20px; }
        .container { background: white; padding: 30px; border-radius: 10px; box-shadow: 0 4px 8px rgba(0,0,0,0.1); max-width: 1200px; margin: 30px auto; }
        h1 { color: #333; border-bottom: 2px solid #5cb85c; padding-bottom: 10px; margin-bottom: 20px; }
        table { width: 100%; border-collapse: collapse; margin-top: 20px; }
        th, td { border: 1px solid #ddd; padding: 12px; text-align: left; }
        th { background-color: #5cb85c; color: white; }
        tr:nth-child(even) { background-color: #f9f9f9; }
        .success { color: #3c763d; background-color: #dff0d8; border: 1px solid #d6e9c6; padding: 10px; margin-bottom: 15px; border-radius: 4px; }
        .fail { color: #a94442; background-color: #f2dede; border: 1px solid #ebccd1; padding: 10px; margin-bottom: 15px; border-radius: 4px; }

        /* 领养链接样式 */
        .adopt-link {
            color: white;
            background-color: #f0ad4e;
            padding: 5px 10px;
            border-radius: 5px;
            text-decoration: none;
            display: inline-block;
        }
        .adopt-link:hover { background-color: #ec971f; }

        /* 管理员按钮样式 */
        .admin-btn {
            text-decoration: none;
            color: white;
            padding: 10px;
            border-radius: 5px;
            float: right;
            margin-left: 10px;
        }
    </style>
</head>
<body>
<div class="container">
    <h1>待领养宠物列表 🐾</h1>

    <%-- ★★★ 权限控制：顶部按钮区 START ★★★ --%>
    <c:choose>
        <c:when test="${sessionScope.isAdmin == true}">
            <a href="pets?action=new" class="admin-btn" style="background-color: #5cb85c;">+ 添加新宠物</a>
            <a href="logout" class="admin-btn" style="background-color: #d9534f;">退出登录 (${sessionScope.currentUser})</a>
        </c:when>
        <c:otherwise>
            <a href="login" class="admin-btn" style="background-color: #337ab7;">管理员登录</a>
        </c:otherwise>
    </c:choose>
    <div style="clear: both; margin-bottom: 20px;"></div>
    <%-- ★★★ 权限控制：顶部按钮区 END ★★★ --%>

    <c:if test="${param.msg == 'success'}">
        <p class="success">🎉 领养操作成功！</p>
    </c:if>
    <c:if test="${param.msg == 'fail'}">
        <p class="fail">😭 领养操作失败，该宠物可能已被领养或不存在。</p>
    </c:if>

    <table>
        <thead>
        <tr>
            <th>ID</th>
            <th>图片</th>
            <th>名字</th>
            <th>种类</th>
            <th>品种</th>
            <th>年龄 (岁)</th>
            <th>状态</th>
            <th>操作</th>
        </tr>
        </thead>
        <tbody>
        <c:forEach var="pet" items="${requestScope.listPet}">
            <tr>
                <td><c:out value="${pet.id}" /></td>
                <td>
                        <%-- 图片渲染 --%>
                    <c:set var="imagePath" value="${pet.photoPath != null && pet.photoPath != '' ? pet.photoPath : 'default.png'}" />
                    <img src="uploads/<c:out value="${imagePath}" />"
                         alt="${pet.name}"
                         style="width: 50px; height: 50px; object-fit: cover; border-radius: 5px;">
                </td>
                <td><c:out value="${pet.name}" /></td>
                <td><c:out value="${pet.species}" /></td>
                <td><c:out value="${pet.breed}" /></td>
                <td><c:out value="${pet.age}" /></td>
                <td><c:out value="${pet.status}" /></td>
                <td>
                        <%-- 1. 领养链接 (对所有用户可见) --%>
                    <a href="pets?action=adopt&id=<c:out value='${pet.id}' />"
                       class="adopt-link"
                       onclick="return confirm('您即将申请领养 ${pet.name}，是否继续填写信息？');">
                        领养它
                    </a>

                        <%-- ★★★ 权限控制：编辑和删除链接仅对管理员可见 START ★★★ --%>
                    <c:if test="${sessionScope.isAdmin == true}">
                        <%-- 2. 编辑链接 --%>
                        <a href="pets?action=edit&id=<c:out value='${pet.id}' />"
                           style="background-color: #337ab7; color: white; padding: 5px 10px; border-radius: 5px; text-decoration: none; margin-left: 5px;">
                            编辑
                        </a>

                        <%-- 3. 删除链接 --%>
                        <a href="pets?action=delete&id=<c:out value='${pet.id}' />"
                           style="background-color: #d9534f; color: white; padding: 5px 10px; border-radius: 5px; text-decoration: none; margin-left: 5px;"
                           onclick="return confirm('警告：您确定要永久删除宠物 ${pet.name} 吗？');">
                            删除
                        </a>
                    </c:if>
                        <%-- ★★★ 权限控制：编辑和删除链接仅对管理员可见 END ★★★ --%>
                </td>
            </tr>
        </c:forEach>
        </tbody>
    </table>
</div>

</body>
</html>