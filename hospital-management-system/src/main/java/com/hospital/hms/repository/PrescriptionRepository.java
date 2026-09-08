package com.hospital.hms.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import com.hospital.hms.entity.Prescription;

public interface PrescriptionRepository extends JpaRepository<Prescription, Long> {

    List<Prescription> findByDoctorEmailOrderByIdDesc(String doctorEmail);

    List<Prescription> findByPatientEmailOrderByIdDesc(String patientEmail);

    long countByDoctorEmail(String doctorEmail);
    
    List<Prescription> findByPatientEmailOrderByDateDesc(String patientEmail);

    long countByPatientEmail(String patientEmail);
}