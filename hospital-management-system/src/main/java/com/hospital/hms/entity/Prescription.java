package com.hospital.hms.entity;

import java.time.LocalDate;

import jakarta.persistence.*;

@Entity
public class Prescription {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private Long patientId;
    private String patientName;
    private String patientEmail;

    private String doctorName;
    private String doctorEmail;

    private LocalDate date;
    private LocalDate followUpDate;

    private String symptoms;
    private String diagnosis;

    @Column(columnDefinition = "TEXT")
    private String medicines;

    private String dosage;
    private Integer days;

    private Boolean morning;
    private Boolean afternoon;
    private Boolean night;

    @Column(columnDefinition = "TEXT")
    private String advice;

    public Long getId() { return id; }
    public Long getPatientId() { return patientId; }
    public String getPatientName() { return patientName; }
    public String getPatientEmail() { return patientEmail; }
    public String getDoctorName() { return doctorName; }
    public String getDoctorEmail() { return doctorEmail; }
    public LocalDate getDate() { return date; }
    public LocalDate getFollowUpDate() { return followUpDate; }
    public String getSymptoms() { return symptoms; }
    public String getDiagnosis() { return diagnosis; }
    public String getMedicines() { return medicines; }
    public String getDosage() { return dosage; }
    public Integer getDays() { return days; }
    public Boolean getMorning() { return morning; }
    public Boolean getAfternoon() { return afternoon; }
    public Boolean getNight() { return night; }
    public String getAdvice() { return advice; }

    public void setId(Long id) { this.id = id; }
    public void setPatientId(Long patientId) { this.patientId = patientId; }
    public void setPatientName(String patientName) { this.patientName = patientName; }
    public void setPatientEmail(String patientEmail) { this.patientEmail = patientEmail; }
    public void setDoctorName(String doctorName) { this.doctorName = doctorName; }
    public void setDoctorEmail(String doctorEmail) { this.doctorEmail = doctorEmail; }
    public void setDate(LocalDate date) { this.date = date; }
    public void setFollowUpDate(LocalDate followUpDate) { this.followUpDate = followUpDate; }
    public void setSymptoms(String symptoms) { this.symptoms = symptoms; }
    public void setDiagnosis(String diagnosis) { this.diagnosis = diagnosis; }
    public void setMedicines(String medicines) { this.medicines = medicines; }
    public void setDosage(String dosage) { this.dosage = dosage; }
    public void setDays(Integer days) { this.days = days; }
    public void setMorning(Boolean morning) { this.morning = morning; }
    public void setAfternoon(Boolean afternoon) { this.afternoon = afternoon; }
    public void setNight(Boolean night) { this.night = night; }
    public void setAdvice(String advice) { this.advice = advice; }
}