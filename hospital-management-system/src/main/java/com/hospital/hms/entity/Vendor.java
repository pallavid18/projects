package com.hospital.hms.entity;

import jakarta.persistence.*;

@Entity
public class Vendor {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String vendorName;
    private String email;
    private String phone;

    @Column(columnDefinition = "TEXT")
    private String address;

    private String city;
    private String licenseNumber;
    private Double rating = 0.0;
    private String status = "Active";
    private String profileImage;
    private Double latitude;

    private Double longitude;

    public Long getId() { return id; }
    public String getVendorName() { return vendorName; }
    public String getEmail() { return email; }
    public String getPhone() { return phone; }
    public String getAddress() { return address; }
    public String getCity() { return city; }
    public String getLicenseNumber() { return licenseNumber; }
    public Double getRating() { return rating; }
    public String getStatus() { return status; }
    public String getProfileImage() { return profileImage; }
    public Double getLatitude() {return latitude;}
    public Double getLongitude() {return longitude;}

    public void setId(Long id) { this.id = id; }
    public void setVendorName(String vendorName) { this.vendorName = vendorName; }
    public void setEmail(String email) { this.email = email; }
    public void setPhone(String phone) { this.phone = phone; }
    public void setAddress(String address) { this.address = address; }
    public void setCity(String city) { this.city = city; }
    public void setLicenseNumber(String licenseNumber) { this.licenseNumber = licenseNumber; }
    public void setRating(Double rating) { this.rating = rating; }
    public void setStatus(String status) { this.status = status; }
    public void setProfileImage(String profileImage) { this.profileImage = profileImage; }
    public void setLatitude(Double latitude) {this.latitude = latitude;}
    public void setLongitude(Double longitude) {this.longitude = longitude;}
    
}