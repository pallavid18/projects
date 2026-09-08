package com.hospital.hms.entity;

import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "specializations")
public class Specialization {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String specializationName;

    public Long getId() {
        return id;
    }

    public String getSpecializationName() {
        return specializationName;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public void setSpecializationName(String specializationName) {
        this.specializationName = specializationName;
    }
}
