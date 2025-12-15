package com.petadopt.dao;

import com.petadopt.model.User;
import java.sql.*;

public class UserDAO {


    private static final String JDBC_URL = "jdbc:mysql://localhost:3306/pet_db?useSSL=false&serverTimezone=UTC&useUnicode=true&characterEncoding=UTF-8";
    private static final String JDBC_USER = "root";
    private static final String JDBC_PASSWORD = "Mo775190";

    static {
        try {
            // MySQL 8.x 及以上版本的驱动类名
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            System.err.println("FATAL ERROR: MySQL JDBC Driver not found!");
            e.printStackTrace();
        }
    }

    public UserDAO() {
        // 构造函数可以保持为空
    }

    // 核心方法：根据用户名和密码查找用户
    public User validateUser(String username, String password) throws SQLException {
        User user = null;

        // SQL 安全：使用占位符 '?'
        String SQL = "SELECT id, username, password, role FROM users WHERE username = ? AND password = ?";

        // 实际项目中密码应该加密后比对 (例如使用 BCrypt)，而不是直接在 SQL 中比对明文。

        try (Connection connection = DriverManager.getConnection(JDBC_URL, JDBC_USER, JDBC_PASSWORD);
             PreparedStatement preparedStatement = connection.prepareStatement(SQL)) {

            preparedStatement.setString(1, username);
            preparedStatement.setString(2, password);

            try (ResultSet rs = preparedStatement.executeQuery()) {
                if (rs.next()) {
                    user = new User(
                            rs.getInt("id"),
                            rs.getString("username"),
                            rs.getString("password"),
                            rs.getString("role")
                    );
                }
            }
        }
        return user;
    }
}