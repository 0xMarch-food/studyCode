package com.petadopt.model;

public class Adopter {
    private int adopterId;
    private String firstName;
    private String lastName;
    private String phoneNumber;
    private String email;
    private String address;

    // 构造函数
    public Adopter(String firstName, String lastName, String phoneNumber, String email, String address) {
        this.firstName = firstName;
        this.lastName = lastName;
        this.phoneNumber = phoneNumber;
        this.email = email;
        this.address = address;
    }



    public String getFirstName() { return firstName; }
    public String getLastName() { return lastName; }
    public String getPhoneNumber() { return phoneNumber; }
    public String getEmail() { return email; }
    public String getAddress() { return address; }
}