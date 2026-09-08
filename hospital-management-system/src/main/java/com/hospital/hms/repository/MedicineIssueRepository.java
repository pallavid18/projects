package com.hospital.hms.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import com.hospital.hms.entity.MedicineIssue;

public interface MedicineIssueRepository extends JpaRepository<MedicineIssue, Long>{

}
