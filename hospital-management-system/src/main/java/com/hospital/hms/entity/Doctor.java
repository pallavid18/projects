package com.hospital.hms.entity;

import java.time.LocalDate;

import jakarta.persistence.*;

@Entity
@Table(name = "doctors")
public class Doctor {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String doctorName;
    private String email;
    private String phone;
    private String specialization;
    private String department;

    private String profileImage;
    private String address;
    private String education;
    private String experience;
    private String availability;
    private Boolean available=true;
    private LocalDate leaveFrom;
    private LocalDate leaveTo;

    public Long getId() { return id; }
    public String getDoctorName() { return doctorName; }
    public String getEmail() { return email; }
    public String getPhone() { return phone; }
    public String getSpecialization() { return specialization; }
    public String getDepartment() { return department; }
    public String getProfileImage() { return profileImage; }
    public String getAddress() { return address; }
    public String getEducation() { return education; }
    public String getExperience() { return experience; }
    public String getAvailability() { return availability; }
    public Boolean getAvailable() {return available;}
    public LocalDate getLeaveFrom() {return leaveFrom;}
    public LocalDate getLeaveTo() {return leaveTo;}

    public void setId(Long id) { this.id = id; }
    public void setDoctorName(String doctorName) { this.doctorName = doctorName; }
    public void setEmail(String email) { this.email = email; }
    public void setPhone(String phone) { this.phone = phone; }
    public void setSpecialization(String specialization) { this.specialization = specialization; }
    public void setDepartment(String department) { this.department = department; }
    public void setProfileImage(String profileImage) { this.profileImage = profileImage; }
    public void setAddress(String address) { this.address = address; }
    public void setEducation(String education) { this.education = education; }
    public void setExperience(String experience) { this.experience = experience; }
    public void setAvailability(String availability) { this.availability = availability; }
    public void setAvailable(Boolean available) {this.available = available;}
    public void setLeaveFrom(LocalDate leaveFrom) {this.leaveFrom = leaveFrom;}
    public void setLeaveTo(LocalDate leaveTo) {this.leaveTo = leaveTo;}
    
    
}