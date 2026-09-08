package com.hospital.hms.entity;

import jakarta.persistence.*;
import java.time.LocalDate;

@Entity
public class Medicine {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String medicineName;
    private String category;
    private String manufacturer;
    private Double price;
    private Integer quantity;
    private LocalDate expiryDate;
    private String location;
    private String status;
    private String image;

    @ManyToOne
    @JoinColumn(name = "vendor_id")
    private Vendor vendor;

    public Long getId() { return id; }
    public String getMedicineName() { return medicineName; }
    public String getCategory() { return category; }
    public String getManufacturer() { return manufacturer; }
    public Double getPrice() { return price; }
    public Integer getQuantity() { return quantity; }
    public LocalDate getExpiryDate() { return expiryDate; }
    public String getLocation() { return location; }
    public String getStatus() { return status; }
    public String getImage() { return image; }
    public Vendor getVendor() { return vendor; }

    public void setId(Long id) { this.id = id; }
    public void setMedicineName(String medicineName) { this.medicineName = medicineName; }
    public void setCategory(String category) { this.category = category; }
    public void setManufacturer(String manufacturer) { this.manufacturer = manufacturer; }
    public void setPrice(Double price) { this.price = price; }
    public void setQuantity(Integer quantity) { this.quantity = quantity; }
    public void setExpiryDate(LocalDate expiryDate) { this.expiryDate = expiryDate; }
    public void setLocation(String location) { this.location = location; }
    public void setStatus(String status) { this.status = status; }
    public void setImage(String image) { this.image = image; }
    public void setVendor(Vendor vendor) { this.vendor = vendor; }
}