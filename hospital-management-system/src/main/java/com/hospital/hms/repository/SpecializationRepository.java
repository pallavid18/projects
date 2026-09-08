package com.hospital.hms.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import com.hospital.hms.entity.Specialization;

public interface SpecializationRepository extends JpaRepository<Specialization, Long>  {

}
