package com.hospital.hms.repository;

import java.time.LocalDate;
import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import com.hospital.hms.entity.Appointment;

public interface AppointmentRepository extends JpaRepository<Appointment, Long> {

	long countByAppointmentDate(LocalDate appointmentDate);

	List<Appointment> findTop5ByOrderByIdDesc();

	List<Appointment> findByDoctorNameAndAppointmentDate(String doctorName, LocalDate appointmentDate);

	boolean existsByDoctorNameAndAppointmentDateAndAppointmentTime(String doctorName, LocalDate appointmentDate,
			String appointmentTime);

	List<Appointment> findByPatientNameOrderByAppointmentDateDesc(String patientName);

	/*
	 * long countByDoctorNameAndAppointmentDate(String doctorName, LocalDate
	 * appointmentDate);
	 * 
	 * long countByDoctorNameAndStatus(String doctorName, String status);
	 * 
	 * List<Appointment> findTop5ByDoctorNameOrderByAppointmentDateDesc(String
	 * doctorName);
	 */

	List<Appointment> findByDoctorNameOrderByAppointmentDateDesc(String doctorName);

	long countByDoctorNameAndStatus(String doctorName, String status);

	long countByDoctorNameAndAppointmentDate(String doctorName, LocalDate date);

	long countByPatientNameAndStatus(String patientName, String status);
}