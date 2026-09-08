package com.hospital.hms.repository;

import java.time.LocalDate;
import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import com.hospital.hms.entity.LabRequest;

public interface LabRequestRepository extends JpaRepository<LabRequest, Long> {

	long countByStatus(String status);
	List<LabRequest> findTop10ByOrderByDateDesc();
	List<LabRequest> findByStatus(String status);
	long countByDate(LocalDate date);
	List<LabRequest> findByPatientEmailOrderByDateDesc(String email);
	long countByPatientEmail(String email);
	long countByDoctorName(String doctorName);
	List<LabRequest> findByDoctorNameOrderByDateDesc(String doctorName);
	long countByDoctorNameAndStatus(String doctorName, String status);
	long countByDoctorNameAndDate(String doctorName, LocalDate date);
	
}
