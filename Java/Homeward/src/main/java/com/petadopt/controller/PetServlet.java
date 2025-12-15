package com.petadopt.controller;

import com.petadopt.dao.PetDAO;
import com.petadopt.model.Adopter;
import com.petadopt.model.Pet;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;

import java.io.File;
import java.io.IOException;
import java.sql.SQLException;
import java.util.List;
import java.util.UUID;

@WebServlet("/pets")
@javax.servlet.annotation.MultipartConfig(
        fileSizeThreshold = 1024 * 1024 * 2, // 2MB
        maxFileSize = 1024 * 1024 * 10,      // 10MB
        maxRequestSize = 1024 * 1024 * 50    // 50MB
)
public class PetServlet extends HttpServlet {
    private PetDAO petDAO;
    private static final String UPLOAD_DIRECTORY = "uploads"; // 图片上传目录名

    public void init() {
        petDAO = new PetDAO();
    }

    // --- 核心路由方法：处理 GET 请求 (显示页面/表单/删除) ---
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");
        if (action == null) {
            action = "list";
        }

        try {
            switch (action) {
                case "new":
                    showNewForm(request, response);
                    break;
                case "adopt":
                    showAdoptForm(request, response);
                    break;
                case "edit":
                    showEditForm(request, response);
                    break;
                case "delete":
                    deletePet(request, response);
                    break;
                default:
                    listPets(request, response);
                    break;
            }
        } catch (SQLException ex) {
            request.setAttribute("message", "数据库操作错误: " + ex.getMessage());
            request.getRequestDispatcher("error.jsp").forward(request, response);
        }
    }

    // --- 核心路由方法：处理 POST 请求 (提交表单/数据操作) ---
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {


        String action = request.getParameter("action");
        if (action == null) {
            action = "list";
        }

        try {
            switch (action) {
                case "insert":
                    insertPet(request, response);
                    break;
                case "completeAdopt":
                    completeAdopt(request, response);
                    break;
                case "update":
                    updatePet(request, response);
                    break;
                default:
                    listPets(request, response);
                    break;
            }
        } catch (SQLException ex) {
            String errorMsg = "操作失败！原因: " + ex.getMessage();
            response.sendRedirect("pets?msg=error&errorDetail=" + java.net.URLEncoder.encode(errorMsg, "UTF-8"));
        } catch (Exception ex) { // 捕获文件上传可能抛出的其他异常
            String errorMsg = "文件上传或处理失败！原因: " + ex.getMessage();
            response.sendRedirect("pets?msg=error&errorDetail=" + java.net.URLEncoder.encode(errorMsg, "UTF-8"));
            ex.printStackTrace();
        }
    }
    // --- 内部处理方法 (新增或修改的部分) ---

    // 6. 显示编辑表单 (GET: action=edit)
    private void showEditForm(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {

        int id = Integer.parseInt(request.getParameter("id"));
        Pet existingPet = petDAO.getPetById(id);

        if (existingPet != null) {
            request.setAttribute("pet", existingPet);
            request.getRequestDispatcher("edit-pet.jsp").forward(request, response);
        } else {
            response.sendRedirect("pets?msg=not_found");
        }
    }

    // 7. 处理更新宠物请求 (包含图片上传)
    private void updatePet(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException, ServletException { // 增加了 ServletException

        int id = 0;
        int age = 0;

        try {
            id = Integer.parseInt(request.getParameter("id"));
            age = Integer.parseInt(request.getParameter("age"));
        } catch (NumberFormatException e) {
            response.sendRedirect("pets?msg=error&errorDetail=" +
                    java.net.URLEncoder.encode("提交的宠物ID或年龄格式不正确！", "UTF-8"));
            return;
        }

        String name = request.getParameter("name");
        String species = request.getParameter("species");
        String breed = request.getParameter("breed");

        // 获取当前宠物的图片路径，如果未上传新图片，则保持不变
        String currentPhotoPath = request.getParameter("currentPhotoPath"); // 从 hidden input 获取
        String newPhotoPath = currentPhotoPath; // 默认保持不变

        Part filePart = request.getPart("photo");
        if (filePart != null && filePart.getSize() > 0) {
            String fileName = extractFileName(filePart);
            if (!fileName.isEmpty()) {
                String uniqueFileName = UUID.randomUUID().toString() + "_" + fileName;
                String uploadPath = getServletContext().getRealPath("") + File.separator + UPLOAD_DIRECTORY;
                File uploadDir = new File(uploadPath);
                if (!uploadDir.exists()) uploadDir.mkdirs();

                filePart.write(uploadPath + File.separator + uniqueFileName);
                newPhotoPath = uniqueFileName;


                if (currentPhotoPath != null && !currentPhotoPath.equals("default.png")) {
                    File oldFile = new File(uploadPath + File.separator + currentPhotoPath);
                    if (oldFile.exists())  oldFile.delete();
                }
            }
        }

        Pet pet = new Pet(id, name, species, breed, age, null, newPhotoPath);

        if (petDAO.updatePet(pet)) {
            response.sendRedirect("pets?msg=updated");
        } else {
            response.sendRedirect("pets?msg=update_fail");
        }
    }

    // 从 Part 中提取文件名
    private String extractFileName(Part part) {
        String contentDisp = part.getHeader("content-disposition");
        String[] items = contentDisp.split(";");
        for (String s : items) {
            if (s.trim().startsWith("filename")) {
                return s.substring(s.indexOf("=") + 2, s.length() - 1);
            }
        }
        return "";
    }

    // 8. 处理删除宠物请求
    private void deletePet(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {

        int id = Integer.parseInt(request.getParameter("id"));

        if (petDAO.deletePet(id)) {
            response.sendRedirect("pets?msg=deleted");
        } else {

            response.sendRedirect("pets?msg=delete_fail");
        }
    }

    // 1. 显示新增表单
    private void showNewForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("add-pet.jsp").forward(request, response);
    }

    // 2. 处理新增宠物请求 (包含图片上传)
    private void insertPet(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException, ServletException { // 增加了 ServletException

        String name = request.getParameter("name");
        String species = request.getParameter("species");
        String breed = request.getParameter("breed");
        int age = 0;
        try { age = Integer.parseInt(request.getParameter("age")); } catch (NumberFormatException e) { /* 忽略 */ }

        String photoPath = "default.png"; // 默认图片
        Part filePart = request.getPart("photo"); // 获取上传的文件部分

        if (filePart != null && filePart.getSize() > 0) {
            String fileName = extractFileName(filePart);
            if (!fileName.isEmpty()) {
                String uniqueFileName = UUID.randomUUID().toString() + "_" + fileName; // 生成唯一文件名
                String uploadPath = getServletContext().getRealPath("") + File.separator + UPLOAD_DIRECTORY;
                File uploadDir = new File(uploadPath);
                if (!uploadDir.exists()) uploadDir.mkdirs(); // 创建上传目录

                filePart.write(uploadPath + File.separator + uniqueFileName); // 保存文件
                photoPath = uniqueFileName; // 数据库存储唯一文件名
            }
        }

        Pet newPet = new Pet(0, name, species, breed, age, "待领养", photoPath);
        petDAO.insertPet(newPet);

        response.sendRedirect("pets?msg=pet_added");
    }

    // 3. 显示领养表单
    private void showAdoptForm(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException, SQLException {

        String petIdStr = request.getParameter("id");
        int petId = Integer.parseInt(petIdStr);
        Pet pet = petDAO.getPetById(petId);

        request.setAttribute("petId", petIdStr);
        if (pet != null) {
            request.setAttribute("petName", pet.getName() + " (ID: " + petIdStr + ")");
        } else {
            request.setAttribute("petName", "宠物ID不存在");
        }

        request.getRequestDispatcher("adopt-form.jsp").forward(request, response);
    }

    // 4. 完成领养操作
    private void completeAdopt(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {

        int petId = Integer.parseInt(request.getParameter("id"));
        String firstName = request.getParameter("firstName");
        String lastName = request.getParameter("lastName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String address = request.getParameter("address");

        Adopter adopter = new Adopter(firstName, lastName, phone, email, address);

        if (petDAO.adoptPet(petId, adopter)) {
            response.sendRedirect("pets?msg=success&petId=" + petId);
        } else {
            // 失败，但更精确的失败信息由 SQLException 抛出
            response.sendRedirect("pets?msg=fail");
        }
    }

    // 5. 显示宠物列表
    private void listPets(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException, ServletException {

        List<Pet> listPet = petDAO.getAllPets();
        request.setAttribute("listPet", listPet);

        String errorDetail = request.getParameter("errorDetail");
        if (errorDetail != null) {
            request.setAttribute("errorMessage", java.net.URLDecoder.decode(errorDetail, "UTF-8"));
        }

        // ★ 添加列表页面的提示信息处理
        String msg = request.getParameter("msg");
        if (msg != null) {
            String statusMessage = "";
            switch (msg) {
                case "pet_added": statusMessage = "🎉 新宠物添加成功！"; break;
                case "updated": statusMessage = "✅ 宠物信息更新成功！"; break;
                case "deleted": statusMessage = "🗑️ 宠物已从待领养列表中删除。"; break;
                case "delete_fail": statusMessage = " 删除失败。该宠物可能存在关联的领养记录。"; break;
                case "update_fail": statusMessage = " 更新失败。"; break;
                // 其他消息 (success, fail, error) 保持不变
            }
            if (!statusMessage.isEmpty()) {
                request.setAttribute("statusMessage", statusMessage);
            }
        }

        request.getRequestDispatcher("pet-list.jsp").forward(request, response);
    }
}