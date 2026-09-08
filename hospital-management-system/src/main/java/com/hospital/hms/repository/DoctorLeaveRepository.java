package com.hospital.hms.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import com.hospital.hms.entity.DoctorLeave;

public interface DoctorLeaveRepository extends JpaRepository<DoctorLeave, Long> {

    List<DoctorLeave> findByDoctorEmailOrderByIdDesc(String doctorEmail);

    long countByDoctorEmailAndStatus(String doctorEmail, String status);
}