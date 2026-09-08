package com.hospital.hms.repository;

import java.util.List;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import com.hospital.hms.entity.Bill;

public interface BillRepository extends JpaRepository<Bill, Long> {

    long countByPaymentStatus(String paymentStatus);

    List<Bill> findByPaymentStatus(String paymentStatus);

    List<Bill> findTop10ByOrderByIdDesc();

    List<Bill> findByPatientNameOrderByIdDesc(String patientName);

    long countByPatientName(String patientName);

    long countByPatientNameAndPaymentStatus(String patientName,
            String paymentStatus
    );

    @Query("""
        SELECT COALESCE(
        SUM(b.totalAmount),0)
        FROM Bill b
        WHERE b.patientName=:patientName
    """)
    Double getTotalBillAmount(
            String patientName
    );
    
    

}