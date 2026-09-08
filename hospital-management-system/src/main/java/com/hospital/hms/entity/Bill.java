package com.hospital.hms.entity;

import jakarta.persistence.*;
import java.time.LocalDate;

@Entity
public class Bill {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String patientName;
    private String doctorName;

    private Double appointmentCharge = 0.0;
    private Double medicineCharge = 0.0;
    private Double labCharge = 0.0;
    private Double roomCharge = 0.0;
    private Double otherCharge = 0.0;

    private Double totalAmount = 0.0;

    private String paymentStatus = "Pending";
    private String paymentMode = "Cash";

    private LocalDate billDate;

    public Long getId() { return id; }
    public String getPatientName() { return patientName; }
    public String getDoctorName() { return doctorName; }
    public Double getAppointmentCharge() { return appointmentCharge; }
    public Double getMedicineCharge() { return medicineCharge; }
    public Double getLabCharge() { return labCharge; }
    public Double getRoomCharge() { return roomCharge; }
    public Double getOtherCharge() { return otherCharge; }
    public Double getTotalAmount() { return totalAmount; }
    public String getPaymentStatus() { return paymentStatus; }
    public String getPaymentMode() { return paymentMode; }
    public LocalDate getBillDate() { return billDate; }

    public void setId(Long id) { this.id = id; }
    public void setPatientName(String patientName) { this.patientName = patientName; }
    public void setDoctorName(String doctorName) { this.doctorName = doctorName; }
    public void setAppointmentCharge(Double appointmentCharge) { this.appointmentCharge = appointmentCharge; }
    public void setMedicineCharge(Double medicineCharge) { this.medicineCharge = medicineCharge; }
    public void setLabCharge(Double labCharge) { this.labCharge = labCharge; }
    public void setRoomCharge(Double roomCharge) { this.roomCharge = roomCharge; }
    public void setOtherCharge(Double otherCharge) { this.otherCharge = otherCharge; }
    public void setTotalAmount(Double totalAmount) { this.totalAmount = totalAmount; }
    public void setPaymentStatus(String paymentStatus) { this.paymentStatus = paymentStatus; }
    public void setPaymentMode(String paymentMode) { this.paymentMode = paymentMode; }
    public void setBillDate(LocalDate billDate) { this.billDate = billDate; }
}