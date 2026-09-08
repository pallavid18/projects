package com.hospital.hms.controller;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.security.Principal;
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
import com.hospital.hms.entity.Bill;
import com.hospital.hms.entity.LabRequest;
import com.hospital.hms.entity.Patient;
import com.hospital.hms.entity.Prescription;
import com.hospital.hms.entity.User;
import com.hospital.hms.repository.AppointmentRepository;
import com.hospital.hms.repository.BillRepository;
import com.hospital.hms.repository.DoctorRepository;
import com.hospital.hms.repository.LabRequestRepository;
import com.hospital.hms.repository.PatientRepository;
import com.hospital.hms.repository.PrescriptionRepository;
import com.hospital.hms.repository.UserRepository;

@Controller
public class PatientController {

	private final PatientRepository patientRepository;
	private final AppointmentRepository appointmentRepository;
	private final BillRepository billRepository;
	private final LabRequestRepository labRequestRepository;
	private final UserRepository userRepository;
	private final PasswordEncoder passwordEncoder;
	private final DoctorRepository doctorRepository;

	public PatientController(PatientRepository patientRepository, AppointmentRepository appointmentRepository,
			BillRepository billRepository, LabRequestRepository labRequestRepository, UserRepository userRepository,
			PasswordEncoder passwordEncoder, DoctorRepository doctorRepository) {
		this.patientRepository = patientRepository;
		this.appointmentRepository = appointmentRepository;
		this.billRepository = billRepository;
		this.labRequestRepository = labRequestRepository;
		this.userRepository = userRepository;
		this.passwordEncoder = passwordEncoder;
		this.doctorRepository = doctorRepository;
	}

	@Autowired
	private PrescriptionRepository prescriptionRepo;

	@GetMapping("/patient/dashboard")
	public String dashboard(Model model, Principal principal) {

		Patient patient = patientRepository.findByEmail(principal.getName())
				.orElseThrow(() -> new RuntimeException("Patient not found"));

		model.addAttribute("patient", patient);
		model.addAttribute("upcomingAppointments",
				appointmentRepository.countByPatientNameAndStatus(patient.getPatientName(), "Scheduled"));

		model.addAttribute("pendingBills",
				billRepository.countByPatientNameAndPaymentStatus(patient.getPatientName(), "Pending"));

		model.addAttribute("labReports", labRequestRepository.countByPatientEmail(patient.getEmail()));

		model.addAttribute("prescriptions", prescriptionRepo.countByPatientEmail(patient.getEmail()));

		return "patient/dashboard";
	}

	@GetMapping("/patient/profile")
	public String profile(Model model, Principal principal) {

		Patient patient = patientRepository.findByEmail(principal.getName()).get();

		model.addAttribute("patient", patient);

		return "patient/profile";
	}

	@PostMapping("/patient/profile/update")
	public String updateProfile(Principal principal, @RequestParam("patientName") String patientName,
			@RequestParam("phone") String phone, @RequestParam("address") String address,
			@RequestParam("emergencyContact") String emergencyContact,
			@RequestParam(value = "imageFile", required = false) MultipartFile imageFile, RedirectAttributes redirect)
			throws IOException {

		Patient patient = patientRepository.findByEmail(principal.getName()).orElseThrow();

		patient.setPatientName(patientName);
		patient.setPhone(phone);
		patient.setAddress(address);
		patient.setEmergencyContact(emergencyContact);

		if (imageFile != null && !imageFile.isEmpty()) {

			String fileName = System.currentTimeMillis() + "_" + imageFile.getOriginalFilename();

			Path uploadPath = Paths.get("src/main/resources/static/uploads/patients");

			if (!Files.exists(uploadPath)) {
				Files.createDirectories(uploadPath);
			}

			imageFile.transferTo(new File(uploadPath.toFile(), fileName));

			patient.setProfileImage("/uploads/patients/" + fileName);
		}

		patientRepository.save(patient);

		redirect.addFlashAttribute("success", "Profile updated successfully");

		return "redirect:/patient/profile";
	}

	@PostMapping("/patient/change-password")
	public String changePassword(Principal principal, @RequestParam("oldPassword") String oldPassword,
			@RequestParam("newPassword") String newPassword, RedirectAttributes redirect) {

		User user = userRepository.findByEmail(principal.getName()).orElseThrow();

		if (!passwordEncoder.matches(oldPassword, user.getPassword())) {
			redirect.addFlashAttribute("danger", "Current password is wrong");
			return "redirect:/patient/profile";
		}

		user.setPassword(passwordEncoder.encode(newPassword));
		userRepository.save(user);

		redirect.addFlashAttribute("success", "Password updated successfully");

		return "redirect:/patient/profile";
	}

	@GetMapping("/patient/appointments")
	public String myAppointments(Model model, Principal principal) {

		Patient patient = patientRepository.findByEmail(principal.getName()).orElseThrow();

		List<Appointment> appointments = appointmentRepository
				.findByPatientNameOrderByAppointmentDateDesc(patient.getPatientName());

		model.addAttribute("patient", patient);
		model.addAttribute("appointments", appointments);

		return "patient/my-appointments";
	}

	@GetMapping("/patient/appointments/book")
	public String bookAppointmentPage(Model model, Principal principal) {

		Patient patient = patientRepository.findByEmail(principal.getName()).orElseThrow();

		model.addAttribute("patient", patient);
		model.addAttribute("appointment", new Appointment());
		model.addAttribute("doctors", doctorRepository.findAvailableDoctors());

		return "patient/book-appointment";
	}

	@PostMapping("/patient/appointments/save")
	public String savePatientAppointment(Appointment appointment, Principal principal, RedirectAttributes redirect) {

		Patient patient = patientRepository.findByEmail(principal.getName()).orElseThrow();

		boolean alreadyBooked = appointmentRepository.existsByDoctorNameAndAppointmentDateAndAppointmentTime(
				appointment.getDoctorName(), appointment.getAppointmentDate(), appointment.getAppointmentTime());

		if (alreadyBooked) {
			redirect.addFlashAttribute("danger", "This doctor is already booked at this time");
			return "redirect:/patient/appointments/book";
		}

		appointment.setPatientName(patient.getPatientName());
		appointment.setStatus("Scheduled");

		appointmentRepository.save(appointment);

		redirect.addFlashAttribute("success", "Appointment request booked successfully");

		return "redirect:/patient/appointments/book";
	}

	@GetMapping("/patient/bills")
	public String patientBills(Model model, Principal principal) {

		Patient patient = patientRepository.findByEmail(principal.getName()).orElseThrow();

		List<Bill> bills = billRepository.findByPatientNameOrderByIdDesc(patient.getPatientName());

		model.addAttribute("patient", patient);

		model.addAttribute("bills", bills);

		model.addAttribute("totalBills", billRepository.countByPatientName(patient.getPatientName()));

		model.addAttribute("paidBills",
				billRepository.countByPatientNameAndPaymentStatus(patient.getPatientName(), "Paid"));

		model.addAttribute("pendingBills",
				billRepository.countByPatientNameAndPaymentStatus(patient.getPatientName(), "Pending"));

		return "patient/my-bills";
	}

	@GetMapping("/patient/lab-reports")
	public String patientLabReports(Model model, Principal principal) {

		String email = principal.getName();

		Patient patient = patientRepository.findByEmail(email).orElseThrow();

		List<LabRequest> reports = labRequestRepository.findByPatientEmailOrderByDateDesc(email);

		model.addAttribute("patient", patient);

		model.addAttribute("reports", reports);

		return "patient/lab-reports";

	}

	@GetMapping("/patient/prescriptions")
	public String patientPrescriptions(Principal principal, Model model) {

		Patient patient = patientRepository.findByEmail(principal.getName()).orElseThrow();

		model.addAttribute("patient", patient);

		model.addAttribute("prescriptions", prescriptionRepo.findByPatientEmailOrderByDateDesc(patient.getEmail()));

		model.addAttribute("total", prescriptionRepo.countByPatientEmail(patient.getEmail()));

		return "patient/prescriptions";
	}

	@GetMapping("/patient/prescriptions/view/{id}")
	public String viewPatientPrescription(@PathVariable Long id, Principal principal, Model model) {

		Patient patient = patientRepository.findByEmail(principal.getName()).orElseThrow();

		Prescription prescription = prescriptionRepo.findById(id).orElseThrow();

		if (!prescription.getPatientEmail().equals(patient.getEmail())) {
			return "redirect:/patient/prescriptions";
		}

		model.addAttribute("patient", patient);
		model.addAttribute("prescription", prescription);

		return "patient/view-prescription";
	}

}