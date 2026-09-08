package com.hospital.hms.entity;

import jakarta.persistence.*;
import java.time.LocalDate;

@Entity
@Table(name = "patients")
public class Patient {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String patientName;
    private String email;
    private String phone;
    private String gender;
    private String disease;
    private String doctorAssigned;
    private String roomNumber;
    private String status;

    private String profileImage;
    private String address;
    private String bloodGroup;
    private String medicalHistory;
    private String emergencyContact;

    private LocalDate registrationDate;

    public Patient() {
        this.registrationDate = LocalDate.now();
        this.status = "Active";
    }

    public Long getId() { return id; }
    public String getPatientName() { return patientName; }
    public String getEmail() { return email; }
    public String getPhone() { return phone; }
    public String getGender() { return gender; }
    public String getDisease() { return disease; }
    public String getDoctorAssigned() { return doctorAssigned; }
    public String getRoomNumber() { return roomNumber; }
    public String getStatus() { return status; }
    public String getProfileImage() { return profileImage; }
    public String getAddress() { return address; }
    public String getBloodGroup() { return bloodGroup; }
    public String getMedicalHistory() { return medicalHistory; }
    public String getEmergencyContact() { return emergencyContact; }
    public LocalDate getRegistrationDate() { return registrationDate; }

    public void setId(Long id) { this.id = id; }
    public void setPatientName(String patientName) { this.patientName = patientName; }
    public void setEmail(String email) { this.email = email; }
    public void setPhone(String phone) { this.phone = phone; }
    public void setGender(String gender) { this.gender = gender; }
    public void setDisease(String disease) { this.disease = disease; }
    public void setDoctorAssigned(String doctorAssigned) { this.doctorAssigned = doctorAssigned; }
    public void setRoomNumber(String roomNumber) { this.roomNumber = roomNumber; }
    public void setStatus(String status) { this.status = status; }
    public void setProfileImage(String profileImage) { this.profileImage = profileImage; }
    public void setAddress(String address) { this.address = address; }
    public void setBloodGroup(String bloodGroup) { this.bloodGroup = bloodGroup; }
    public void setMedicalHistory(String medicalHistory) { this.medicalHistory = medicalHistory; }
    public void setEmergencyContact(String emergencyContact) { this.emergencyContact = emergencyContact; }
    public void setRegistrationDate(LocalDate registrationDate) { this.registrationDate = registrationDate; }
}