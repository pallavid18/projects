package com.hospital.hms.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import com.hospital.hms.entity.Doctor;

public interface DoctorRepository extends JpaRepository<Doctor, Long> {

    Optional<Doctor> findByEmail(String email);

    List<Doctor> findByAvailableTrue();

    @Query("""
            SELECT d
            FROM Doctor d
            WHERE
            d.available=true
            AND
            (
            d.leaveFrom IS NULL
            OR
            CURRENT_DATE
            NOT BETWEEN
            d.leaveFrom
            AND
            d.leaveTo
            )
            """)
    List<Doctor> findAvailableDoctors();

}