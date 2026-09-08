package com.hospital.hms.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;

import com.hospital.hms.entity.Patient;

public interface PatientRepository extends JpaRepository<Patient, Long> {

    List<Patient> findTop5ByOrderByIdDesc();

    Optional<Patient> findByEmail(String email);

    Optional<Patient> findByPatientName(String patientName);

    List<Patient> findByDoctorAssigned(String doctorAssigned);

    long countByDoctorAssigned(String doctorAssigned);

    long countByDoctorAssignedAndStatus(
            String doctorAssigned,
            String status
    );
}