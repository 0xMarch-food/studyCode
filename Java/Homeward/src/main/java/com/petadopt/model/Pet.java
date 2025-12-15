package com.petadopt.model;

public class Pet {
    private int id;
    private String name;
    private String species;
    private String breed;
    private int age;
    private String status;
    private String photoPath; // 新增字段

    // 修改构造函数以包含 photoPath
    public Pet(int id, String name, String species, String breed, int age, String status, String photoPath) {
        this.id = id;
        this.name = name;
        this.species = species;
        this.breed = breed;
        this.age = age;
        this.status = status;
        this.photoPath = photoPath;
    }


    public Pet(int id, String name, String species, String breed, int age, String status) {
        this(id, name, species, breed, age, status, "default.png"); // 默认图片路径
    }

    // Getter 和 Setter
    public int getId() { return id; }
    public void setId(int id) { this.id = id; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getSpecies() { return species; }
    public void setSpecies(String species) { this.species = species; }
    public String getBreed() { return breed; }
    public void setBreed(String breed) { this.breed = breed; }
    public int getAge() { return age; }
    public void setAge(int age) { this.age = age; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public String getPhotoPath() { return photoPath; } // 新增 Getter
    public void setPhotoPath(String photoPath) { this.photoPath = photoPath; } // 新增 Setter
}