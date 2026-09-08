package com.hospital.hms.repository;

import org.springframework.data.jpa.repository.JpaRepository;

import com.hospital.hms.entity.Vendor;

public interface VendorRepository extends JpaRepository<Vendor, Long> {

}