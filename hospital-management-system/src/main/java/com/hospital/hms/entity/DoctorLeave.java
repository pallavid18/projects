package com.hospital.hms.entity;

import java.time.LocalDate;

import jakarta.persistence.*;

@Entity
public class DoctorLeave {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private Long doctorId;
    private String doctorName;
    private String doctorEmail;

    private LocalDate leaveFrom;
    private LocalDate leaveTo;

    @Column(columnDefinition = "TEXT")
    private String reason;

    private String status = "Pending";

    public Long getId() { return id; }
    public Long getDoctorId() { return doctorId; }
    public String getDoctorName() { return doctorName; }
    public String getDoctorEmail() { return doctorEmail; }
    public LocalDate getLeaveFrom() { return leaveFrom; }
    public LocalDate getLeaveTo() { return leaveTo; }
    public String getReason() { return reason; }
    public String getStatus() { return status; }

    public void setId(Long id) { this.id = id; }
    public void setDoctorId(Long doctorId) { this.doctorId = doctorId; }
    public void setDoctorName(String doctorName) { this.doctorName = doctorName; }
    public void setDoctorEmail(String doctorEmail) { this.doctorEmail = doctorEmail; }
    public void setLeaveFrom(LocalDate leaveFrom) { this.leaveFrom = leaveFrom; }
    public void setLeaveTo(LocalDate leaveTo) { this.leaveTo = leaveTo; }
    public void setReason(String reason) { this.reason = reason; }
    public void setStatus(String status) { this.status = status; }
}