package com.hospital.hms.controller;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.security.Principal;
import java.time.LocalDate;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.hospital.hms.entity.Appointment;
import com.hospital.hms.entity.Doctor;
import com.hospital.hms.entity.DoctorLeave;
import com.hospital.hms.entity.LabRequest;
import com.hospital.hms.entity.Patient;
import com.hospital.hms.entity.Prescription;
import com.hospital.hms.entity.User;
import com.hospital.hms.repository.AppointmentRepository;
import com.hospital.hms.repository.DoctorLeaveRepository;
import com.hospital.hms.repository.DoctorRepository;
import com.hospital.hms.repository.LabRequestRepository;
import com.hospital.hms.repository.PatientRepository;
import com.hospital.hms.repository.PrescriptionRepository;
import com.hospital.hms.repository.UserRepository;

@Controller
public class DoctorController {

	@Autowired
	private DoctorRepository doctorRepo;

	@Autowired
	private UserRepository userRepository;

	@Autowired
	private PasswordEncoder passwordEncoder;

	@Autowired
	AppointmentRepository appointmentRepo;

	@Autowired
	PatientRepository patientRepo;

	@Autowired
	private LabRequestRepository labRequestRepository;

	@Autowired
	private DoctorLeaveRepository doctorLeaveRepository;
	
	@Autowired
	private PrescriptionRepository prescriptionRepo;

	@GetMapping("/doctor/dashboard")
	public String dashboard(Principal principal, Model model) {

		Doctor doctor = doctorRepo.findByEmail(principal.getName()).orElseThrow();

		model.addAttribute("doctor", doctor);

		return "doctor/dashboard";
	}

	@GetMapping("/doctor/profile")
	public String profile(Principal principal, Model model) {

		Doctor doctor = doctorRepo.findByEmail(principal.getName()).orElseThrow();

		model.addAttribute("doctor", doctor);

		return "doctor/profile";
	}

	@PostMapping("/doctor/profile/update")
	public String updateProfile(Principal principal, @RequestParam String doctorName, @RequestParam String phone,
			@RequestParam String address, @RequestParam String availability,
			@RequestParam(value = "imageFile", required = false) MultipartFile imageFile, RedirectAttributes redirect)
			throws IOException {

		Doctor doctor = doctorRepo.findByEmail(principal.getName()).orElseThrow();

		doctor.setDoctorName(doctorName);
		doctor.setPhone(phone);
		doctor.setAddress(address);
		doctor.setAvailability(availability);

		if (imageFile != null && !imageFile.isEmpty()) {

			String fileName = System.currentTimeMillis() + "_"
					+ imageFile.getOriginalFilename().replaceAll("[^a-zA-Z0-9._-]", "_");

			Path uploadPath = Paths.get(System.getProperty("user.dir"), "uploads", "doctors");

			Files.createDirectories(uploadPath);

			imageFile.transferTo(new File(uploadPath.toFile(), fileName));

			doctor.setProfileImage("/uploads/doctors/" + fileName);
		}

		doctorRepo.save(doctor);

		redirect.addFlashAttribute("success", "Profile updated successfully");

		return "redirect:/doctor/profile";
	}

	@PostMapping("/doctor/change-password")
	public String changePassword(Principal principal, @RequestParam String oldPassword,
			@RequestParam String newPassword, RedirectAttributes redirect) {

		User user = userRepository.findByEmail(principal.getName()).orElseThrow();

		if (!passwordEncoder.matches(oldPassword, user.getPassword())) {
			redirect.addFlashAttribute("danger", "Current password is wrong");
			return "redirect:/doctor/profile";
		}

		user.setPassword(passwordEncoder.encode(newPassword));
		userRepository.save(user);

		redirect.addFlashAttribute("success", "Password updated successfully");

		return "redirect:/doctor/profile";
	}

	@GetMapping("/doctor/appointments")
	public String appointments(Principal principal, Model model) {

		Doctor doctor = doctorRepo.findByEmail(principal.getName()).orElseThrow();
		model.addAttribute("appointments",
				appointmentRepo.findByDoctorNameOrderByAppointmentDateDesc(doctor.getDoctorName()));
		model.addAttribute("today",
				appointmentRepo.countByDoctorNameAndAppointmentDate(doctor.getDoctorName(), java.time.LocalDate.now()));
		model.addAttribute("pending", appointmentRepo.countByDoctorNameAndStatus(doctor.getDoctorName(), "Scheduled"));
		model.addAttribute("completed",
				appointmentRepo.countByDoctorNameAndStatus(doctor.getDoctorName(), "Completed"));
		model.addAttribute("cancelled",
				appointmentRepo.countByDoctorNameAndStatus(doctor.getDoctorName(), "Cancelled"));
		return "doctor/appointments";

	}

	@PostMapping("/doctor/appointments/update")
	public String updateStatus(@RequestParam Long id, @RequestParam String status) {

		Appointment a = appointmentRepo.findById(id).orElseThrow();
		a.setStatus(status);
		appointmentRepo.save(a);
		return "redirect:/doctor/appointments";

	}

	@GetMapping("/doctor/patients")
	public String myPatients(Principal principal, Model model) {

		Doctor doctor = doctorRepo.findByEmail(principal.getName()).orElseThrow();

		List<Patient> patients =

				patientRepo.findByDoctorAssigned(doctor.getDoctorName());

		model.addAttribute("patients", patients);

		model.addAttribute("total", patients.size());

		model.addAttribute("active", patientRepo.countByDoctorAssignedAndStatus(doctor.getDoctorName(), "Active"));

		model.addAttribute("doctor", doctor);

		return "doctor/patients";

	}

	@GetMapping("/doctor/patients/view/{id}")
	public String viewPatient(@PathVariable Long id, Principal principal, Model model) {

		Doctor doctor = doctorRepo.findByEmail(principal.getName()).orElseThrow();

		Patient patient = patientRepo.findById(id).orElseThrow();

		if (!patient.getDoctorAssigned().equals(doctor.getDoctorName())) {
			return "redirect:/doctor/patients";
		}

		model.addAttribute("doctor", doctor);
		model.addAttribute("patient", patient);

		return "doctor/view-patient";
	}

	@GetMapping("/doctor/patients/reports/{id}")
	public String patientReports(@PathVariable Long id, Principal principal, Model model) {

		Doctor doctor = doctorRepo.findByEmail(principal.getName()).orElseThrow();

		Patient patient = patientRepo.findById(id).orElseThrow();

		if (!patient.getDoctorAssigned().equals(doctor.getDoctorName())) {
			return "redirect:/doctor/patients";
		}

		model.addAttribute("doctor", doctor);
		model.addAttribute("patient", patient);

		model.addAttribute("reports", labRequestRepository.findByPatientEmailOrderByDateDesc(patient.getEmail()));

		return "doctor/patient-reports";
	}

	@GetMapping("/doctor/leave")
	public String leavePage(Principal principal, Model model) {

		Doctor doctor = doctorRepo.findByEmail(principal.getName()).orElseThrow();

		model.addAttribute("doctor", doctor);
		model.addAttribute("leave", new DoctorLeave());
		model.addAttribute("leaves", doctorLeaveRepository.findByDoctorEmailOrderByIdDesc(doctor.getEmail()));
		model.addAttribute("pendingLeave",
				doctorLeaveRepository.countByDoctorEmailAndStatus(doctor.getEmail(), "Pending"));

		return "doctor/leave";
	}

	@PostMapping("/doctor/leave/apply")
	public String applyLeave(Principal principal, @RequestParam("leaveFrom") LocalDate leaveFrom,
			@RequestParam("leaveTo") LocalDate leaveTo, @RequestParam("reason") String reason,
			RedirectAttributes redirect) {

		Doctor doctor = doctorRepo.findByEmail(principal.getName()).orElseThrow();

		if (leaveTo.isBefore(leaveFrom)) {
			redirect.addFlashAttribute("danger", "Leave To date cannot be before Leave From date");
			return "redirect:/doctor/leave";
		}

		DoctorLeave leave = new DoctorLeave();

		leave.setDoctorId(doctor.getId());
		leave.setDoctorName(doctor.getDoctorName());
		leave.setDoctorEmail(doctor.getEmail());
		leave.setLeaveFrom(leaveFrom);
		leave.setLeaveTo(leaveTo);
		leave.setReason(reason);
		leave.setStatus("Pending");

		doctorLeaveRepository.save(leave);

		redirect.addFlashAttribute("success", "Leave request submitted successfully");

		return "redirect:/doctor/leave";
	}

	@GetMapping("/doctor/lab")
	public String doctorLab(Principal principal, Model model) {

		Doctor doctor = doctorRepo.findByEmail(principal.getName()).orElseThrow();

		model.addAttribute("doctor", doctor);

		model.addAttribute("requests", labRequestRepository.findByDoctorNameOrderByDateDesc(doctor.getDoctorName()));

		model.addAttribute("total", labRequestRepository.countByDoctorName(doctor.getDoctorName()));

		model.addAttribute("pending",
				labRequestRepository.countByDoctorNameAndStatus(doctor.getDoctorName(), "Pending"));

		model.addAttribute("completed",
				labRequestRepository.countByDoctorNameAndStatus(doctor.getDoctorName(), "Completed"));

		model.addAttribute("today",
				labRequestRepository.countByDoctorNameAndDate(doctor.getDoctorName(), LocalDate.now()));

		return "doctor/lab";
	}

	@GetMapping("/doctor/lab/request")
	public String requestLabPage(Principal principal, Model model) {

		Doctor doctor = doctorRepo.findByEmail(principal.getName()).orElseThrow();

		model.addAttribute("doctor", doctor);

		model.addAttribute("patients", patientRepo.findByDoctorAssigned(doctor.getDoctorName()));

		return "doctor/lab-request";
	}

	@PostMapping("/doctor/lab/request/save")
	public String saveLabRequest(Principal principal, @RequestParam Long patientId, @RequestParam String testName,
			RedirectAttributes redirect) {

		Doctor doctor = doctorRepo.findByEmail(principal.getName()).orElseThrow();

		Patient patient = patientRepo.findById(patientId).orElseThrow();

		LabRequest request = new LabRequest();

		request.setPatientName(patient.getPatientName());
		request.setPatientEmail(patient.getEmail());
		request.setDoctorName(doctor.getDoctorName());
		request.setTestName(testName);
		request.setDate(LocalDate.now());
		request.setStatus("Pending");

		labRequestRepository.save(request);

		redirect.addFlashAttribute("success", "Lab request created successfully");

		return "redirect:/doctor/lab";
	}
	
	
	@GetMapping("/doctor/prescriptions")
	public String prescriptions(Principal principal, Model model) {

	    Doctor doctor = doctorRepo.findByEmail(principal.getName()).orElseThrow();

	    model.addAttribute("doctor", doctor);

	    model.addAttribute(
	            "prescriptions",
	            prescriptionRepo.findByDoctorEmailOrderByIdDesc(doctor.getEmail())
	    );

	    model.addAttribute(
	            "total",
	            prescriptionRepo.countByDoctorEmail(doctor.getEmail())
	    );

	    return "doctor/prescriptions";
	}
	
	@GetMapping("/doctor/prescriptions/add")
	public String addPrescriptionPage(
	        Principal principal,
	        Model model) {

	    Doctor doctor = doctorRepo.findByEmail(principal.getName()).orElseThrow();

	    model.addAttribute(
	            "patients",
	            patientRepo.findByDoctorAssigned(doctor.getDoctorName())
	    );

	    return "doctor/add-prescription";
	}
	
	@PostMapping("/doctor/prescriptions/save")
	public String savePrescription(
	        Principal principal,
	        @RequestParam Long patientId,
	        @RequestParam String symptoms,
	        @RequestParam String diagnosis,
	        @RequestParam String medicines,
	        @RequestParam String dosage,
	        @RequestParam Integer days,
	        @RequestParam(required = false) Boolean morning,
	        @RequestParam(required = false) Boolean afternoon,
	        @RequestParam(required = false) Boolean night,
	        @RequestParam String advice,
	        @RequestParam(required = false) LocalDate followUpDate,
	        RedirectAttributes redirect
	) {

	    Doctor doctor = doctorRepo.findByEmail(principal.getName()).orElseThrow();

	    Patient patient = patientRepo.findById(patientId).orElseThrow();

	    Prescription p = new Prescription();

	    p.setPatientId(patient.getId());
	    p.setPatientName(patient.getPatientName());
	    p.setPatientEmail(patient.getEmail());

	    p.setDoctorName(doctor.getDoctorName());
	    p.setDoctorEmail(doctor.getEmail());

	    p.setDate(LocalDate.now());
	    p.setSymptoms(symptoms);
	    p.setDiagnosis(diagnosis);
	    p.setMedicines(medicines);
	    p.setDosage(dosage);
	    p.setDays(days);

	    p.setMorning(morning != null);
	    p.setAfternoon(afternoon != null);
	    p.setNight(night != null);

	    p.setAdvice(advice);
	    p.setFollowUpDate(followUpDate);

	    prescriptionRepo.save(p);

	    redirect.addFlashAttribute("success", "Prescription created successfully");

	    return "redirect:/doctor/prescriptions";
	}
	
}