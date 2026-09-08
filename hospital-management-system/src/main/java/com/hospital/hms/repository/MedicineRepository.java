package com.hospital.hms.repository;

import java.time.LocalDate;
import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;

import com.hospital.hms.entity.Medicine;

public interface MedicineRepository extends JpaRepository<Medicine, Long> {

	List<Medicine> findByQuantityLessThan(Integer quantity);

	List<Medicine> findByExpiryDateBefore(LocalDate date);

}