package com.petadopt.dao;

import com.petadopt.model.Pet;
import com.petadopt.model.Adopter;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class PetDAO {

    private static final String JDBC_URL = "jdbc:mysql://localhost:3306/pet_db?useSSL=false&serverTimezone=UTC&useUnicode=true&characterEncoding=UTF-8";
    private static final String JDBC_USER = "root";
    private static final String JDBC_PASSWORD = "Mo775190";

    // 驱动名称
    private static final String DRIVER_CLASS = "com.mysql.cj.jdbc.Driver";

    public PetDAO() {
        try {
            Class.forName(DRIVER_CLASS);
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
        }
    }

    // 1. 获取所有待领养的宠物列表
    public List<Pet> getAllPets() {
        List<Pet> pets = new ArrayList<>();
        // SQL 查询语句中添加 photo_path 字段
        String SQL = "SELECT id, name, species, breed, age, status, photo_path FROM pets WHERE status = '待领养' ORDER BY id";

        try (Connection connection = DriverManager.getConnection(JDBC_URL, JDBC_USER, JDBC_PASSWORD);
             PreparedStatement preparedStatement = connection.prepareStatement(SQL);
             ResultSet rs = preparedStatement.executeQuery()) {

            while (rs.next()) {
                pets.add(new Pet(
                        rs.getInt("id"),
                        rs.getString("name"),
                        rs.getString("species"),
                        rs.getString("breed"),
                        rs.getInt("age"),
                        rs.getString("status"),
                        rs.getString("photo_path") // 读取 photo_path
                ));
            }
        } catch (SQLException e) {
            System.err.println("数据库查询错误: " + e.getMessage());
            e.printStackTrace();
        }
        return pets;
    }
    // 2. 使用存储过程 HandleAdoption 进行领养操作
    /**
     * 调用 MySQL 存储过程 HandleAdoption 来处理领养逻辑。
     * 存储过程负责：检查状态 -> 插入 Adopters -> 插入 Adoptions -> 触发器更新 pets.status。
     * @param petId 要领养的宠物ID
     * @param adopter 领养人信息对象
     * @return boolean 操作是否成功
     * @throws SQLException 存储过程失败时抛出 (如宠物已被领养)
     */
    public boolean adoptPet(int petId, Adopter adopter) throws SQLException {

        // MySQL 调用存储过程的语法: {call 存储过程名(?, ?, ?, ?, ?,?)}
        String CALL_STORED_PROCEDURE = "{call HandleAdoption(?, ?, ?, ? , ?, ?)}";

        // 使用 CallableStatement 来执行存储过程
        try (Connection connection = DriverManager.getConnection(JDBC_URL, JDBC_USER, JDBC_PASSWORD);
             // 注意：这里必须使用 prepareCall
             CallableStatement callableStatement = connection.prepareCall(CALL_STORED_PROCEDURE)) {

            // 设置存储过程的输入参数
            callableStatement.setInt(1, petId);
            callableStatement.setString(2, adopter.getFirstName());
            callableStatement.setString(3, adopter.getLastName());
            callableStatement.setString(4, adopter.getPhoneNumber());
            callableStatement.setString(5, adopter.getEmail());
            callableStatement.setString(6, adopter.getAddress()); // 传入地址
            // 执行存储过程
            boolean hasResultSet = callableStatement.execute();

            // 检查存储过程是否返回了结果集 (存储过程成功时会返回'领养成功'消息)
            if (hasResultSet) {
                try (ResultSet rs = callableStatement.getResultSet()) {
                    if (rs.next()) {
                        // 打印存储过程返回的成功消息
                        System.out.println("领养操作返回消息: " + rs.getString("Message"));
                        return true;
                    }
                }
            }

            // 如果存储过程执行成功，但未返回结果集，我们认为操作成功
            return true;

        } catch (SQLException e) {
            // 如果存储过程内部的 SIGNAL 语句触发了错误 (如宠物已被领养)，异常将被抛出
            System.err.println("存储过程调用失败或业务逻辑错误: " + e.getMessage());
            // 重新抛出异常，让 Servlet 端进行友好错误提示
            throw e;
        }
    }

    // 3.新增宠物
    public void insertPet(Pet pet) throws SQLException {
        String SQL = "INSERT INTO pets (name, species, breed, age, status, photo_path) VALUES (?, ?, ?, ?, '待领养', ?)";

        try (Connection connection = DriverManager.getConnection(JDBC_URL, JDBC_USER, JDBC_PASSWORD);
             PreparedStatement preparedStatement = connection.prepareStatement(SQL)) {

            preparedStatement.setString(1, pet.getName());
            preparedStatement.setString(2, pet.getSpecies());
            preparedStatement.setString(3, pet.getBreed());
            preparedStatement.setInt(4, pet.getAge());
            preparedStatement.setString(5, pet.getPhotoPath()); // 写入 photo_path

            preparedStatement.executeUpdate();
        }
    }
    // 4. 根据 ID 获取单个宠物对象（用于编辑表单预填充）
    public Pet getPetById(int id) throws SQLException {
        Pet pet = null;
        // SQL 查询语句中添加 photo_path 字段
        String SQL = "SELECT id, name, species, breed, age, status, photo_path FROM pets WHERE id = ?";

        try (Connection connection = DriverManager.getConnection(JDBC_URL, JDBC_USER, JDBC_PASSWORD);
             PreparedStatement preparedStatement = connection.prepareStatement(SQL)) {

            preparedStatement.setInt(1, id);
            try (ResultSet rs = preparedStatement.executeQuery()) {
                if (rs.next()) {
                    pet = new Pet(
                            rs.getInt("id"),
                            rs.getString("name"),
                            rs.getString("species"),
                            rs.getString("breed"),
                            rs.getInt("age"),
                            rs.getString("status"),
                            rs.getString("photo_path") // 读取 photo_path
                    );
                }
            }
        }
        return pet;
    }

    // 5. 更新宠物信息
    public boolean updatePet(Pet pet) throws SQLException {

        String SQL = "UPDATE pets SET name = ?, species = ?, breed = ?, age = ?, photo_path = ? WHERE id = ?";
        boolean rowUpdated;
        try (Connection connection = DriverManager.getConnection(JDBC_URL, JDBC_USER, JDBC_PASSWORD);
             PreparedStatement preparedStatement = connection.prepareStatement(SQL)) {

            preparedStatement.setString(1, pet.getName());
            preparedStatement.setString(2, pet.getSpecies());
            preparedStatement.setString(3, pet.getBreed());
            preparedStatement.setInt(4, pet.getAge());
            preparedStatement.setString(5, pet.getPhotoPath()); // 更新 photo_path
            preparedStatement.setInt(6, pet.getId()); // WHERE 条件

            rowUpdated = preparedStatement.executeUpdate() > 0;
        }
        return rowUpdated;
    }

    // 6. 删除宠物
    public boolean deletePet(int id) throws SQLException {
        // 假设宠物可能已被领养，如果外键约束是 CASCADE ON DELETE (级联删除)，则无需处理 Adoptions
        // 如果外键约束是 RESTRICT，则需要先删除 Adoptions 表中的关联记录。
        // 为了简化，只删除 pets 表中的记录。
        String SQL = "DELETE FROM pets WHERE id = ?";
        boolean rowDeleted;
        try (Connection connection = DriverManager.getConnection(JDBC_URL, JDBC_USER, JDBC_PASSWORD);
             PreparedStatement preparedStatement = connection.prepareStatement(SQL)) {

            preparedStatement.setInt(1, id);
            rowDeleted = preparedStatement.executeUpdate() > 0;
        }
        return rowDeleted;
    }
}