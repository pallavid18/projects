package com.hospital.hms.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import com.hospital.hms.entity.Department;

public interface DepartmentRepository extends JpaRepository<Department, Long> {

}
