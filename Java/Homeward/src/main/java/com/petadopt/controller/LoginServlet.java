package com.petadopt.controller;

import com.petadopt.dao.UserDAO;
import com.petadopt.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {
    private UserDAO userDAO;

    public void init() {
        userDAO = new UserDAO();
    }

    // GET 请求：显示登录页
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("login.jsp").forward(request, response);
    }

    // POST 请求：处理登录表单
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String username = request.getParameter("username");
        String password = request.getParameter("password");

        try {
            User user = userDAO.validateUser(username, password);

            if (user != null) {
                // 登录成功：创建 Session
                HttpSession session = request.getSession();
                session.setAttribute("currentUser", user.getUsername());
                session.setAttribute("isAdmin", true); // 设置权限标识

                // 重定向到宠物列表页
                response.sendRedirect("pets");
            } else {
                // 登录失败
                request.setAttribute("errorMessage", "用户名或密码错误！");
                request.getRequestDispatcher("login.jsp").forward(request, response);
            }
        } catch (SQLException ex) {
            request.setAttribute("errorMessage", "数据库连接错误: " + ex.getMessage());
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    }
}