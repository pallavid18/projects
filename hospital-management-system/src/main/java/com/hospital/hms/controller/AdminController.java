package com.hospital.hms.controller;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import com.hospital.hms.entity.Appointment;
import com.hospital.hms.entity.Bill;
import com.hospital.hms.entity.Department;
import com.hospital.hms.entity.Doctor;
import com.hospital.hms.entity.DoctorLeave;
import com.hospital.hms.entity.LabRequest;
import com.hospital.hms.entity.Medicine;
import com.hospital.hms.entity.MedicineIssue;
import com.hospital.hms.entity.Patient;
import com.hospital.hms.entity.Role;
import com.hospital.hms.entity.Specialization;
import com.hospital.hms.entity.User;
import com.hospital.hms.entity.Vendor;
import com.hospital.hms.repository.AppointmentRepository;
import com.hospital.hms.repository.BillRepository;
import com.hospital.hms.repository.DepartmentRepository;
import com.hospital.hms.repository.DoctorLeaveRepository;
import com.hospital.hms.repository.DoctorRepository;
import com.hospital.hms.repository.LabRequestRepository;
import com.hospital.hms.repository.MedicineIssueRepository;
import com.hospital.hms.repository.MedicineRepository;
import com.hospital.hms.repository.PatientRepository;
import com.hospital.hms.repository.SpecializationRepository;
import com.hospital.hms.repository.UserRepository;
import com.hospital.hms.repository.VendorRepository;

@Controller
public class AdminController {

	private final UserRepository userRepository;
	private final PatientRepository patientRepository;
	private final DoctorRepository doctorRepository;
	private final DepartmentRepository departmentRepository;
	private final SpecializationRepository specializationRepository;
	private final AppointmentRepository appointmentRepository;
	@Autowired
	private MedicineRepository medicineRepository;

	@Autowired
	private VendorRepository vendorRepository;

	@Autowired
	private MedicineIssueRepository medicineIssueRepository;

	@Autowired
	private LabRequestRepository labRequestRepository;

	@Autowired
	private BillRepository billRepository;

	@Autowired
	private PasswordEncoder passwordEncoder;

	@Autowired
	private DoctorLeaveRepository doctorLeaveRepo;

	@Autowired
	private DoctorRepository doctorRepo;

	public AdminController(UserRepository userRepository, PatientRepository patientRepository,
			DoctorRepository doctorRepository, DepartmentRepository departmentRepository,
			SpecializationRepository specializationRepository, AppointmentRepository appointmentRepository,
			MedicineRepository medicineRepository) {
		this.userRepository = userRepository;
		this.patientRepository = patientRepository;
		this.doctorRepository = doctorRepository;
		this.departmentRepository = departmentRepository;
		this.specializationRepository = specializationRepository;
		this.appointmentRepository = appointmentRepository;
		this.medicineRepository = medicineRepository;
	}

	@GetMapping("/admin/dashboard")
	public String adminDashboard(Model model) {

		double totalRevenue = billRepository.findAll().stream()
				.mapToDouble(b -> b.getTotalAmount() == null ? 0 : b.getTotalAmount()).sum();

		model.addAttribute("totalPatients", patientRepository.count());
		model.addAttribute("totalDoctors", doctorRepository.count());
		model.addAttribute("totalDepartments", departmentRepository.count());
		model.addAttribute("totalAppointments", appointmentRepository.count());
		model.addAttribute("todayAppointments",
				appointmentRepository.countByAppointmentDate(java.time.LocalDate.now()));

		model.addAttribute("totalMedicines", medicineRepository.count());
		model.addAttribute("totalStaff", userRepository.count() + doctorRepository.count());
		model.addAttribute("totalRevenue", totalRevenue);

		model.addAttribute("recentPatients", patientRepository.findTop5ByOrderByIdDesc());
		model.addAttribute("recentAppointments", appointmentRepository.findTop5ByOrderByIdDesc());

		return "admin/dashboard";
	}

	@GetMapping("/admin/patients/add")
	public String addPatientPage(Model model) {
		model.addAttribute("patient", new Patient());
		model.addAttribute("doctors", doctorRepository.findAll());
		return "admin/add-patient";
	}

	@PostMapping("/admin/patients/save")
	public String savePatient(Patient patient, @RequestParam("imageFile") MultipartFile imageFile,
			RedirectAttributes redirect) throws IOException {

		if (patient.getEmail() == null || patient.getEmail().trim().isEmpty()) {
			redirect.addFlashAttribute("danger", "Patient email is required for login");
			return "redirect:/admin/patients/add";
		}

		if (patient.getPhone() == null || patient.getPhone().trim().isEmpty()) {
			redirect.addFlashAttribute("danger", "Patient phone is required as default password");
			return "redirect:/admin/patients/add";
		}

		if (!imageFile.isEmpty()) {
			String fileName = System.currentTimeMillis() + "_" + imageFile.getOriginalFilename();

			Path uploadPath = Paths.get("src/main/resources/static/uploads/patients");

			if (!Files.exists(uploadPath)) {
				Files.createDirectories(uploadPath);
			}

			imageFile.transferTo(new File(uploadPath.toFile(), fileName));

			patient.setProfileImage("/uploads/patients/" + fileName);
		}

		patientRepository.save(patient);

		if (userRepository.findByEmail(patient.getEmail()).isEmpty()) {

			User user = new User();

			user.setName(patient.getPatientName());
			user.setEmail(patient.getEmail());
			user.setPassword(passwordEncoder.encode(patient.getPhone()));
			user.setRole(Role.PATIENT);

			userRepository.save(user);

			redirect.addFlashAttribute("success",
					"Patient added successfully. Login password is patient phone number.");

		} else {

			redirect.addFlashAttribute("success", "Patient added successfully. Login already exists for this email.");
		}

		return "redirect:/admin/patients/manage";
	}

	@GetMapping("/admin/patients/profile/{id}")
	public String patientProfile(@PathVariable Long id, Model model) {
		Patient patient = patientRepository.findById(id).orElseThrow();
		model.addAttribute("patient", patient);
		return "admin/patient-profile";
	}

	@GetMapping("/admin/patients/edit/{id}")
	public String editPatient(@PathVariable Long id, Model model) {
		Patient patient = patientRepository.findById(id).orElseThrow();
		model.addAttribute("patient", patient);
		model.addAttribute("doctors", doctorRepository.findAll());
		return "admin/edit-patient";
	}

	@PostMapping("/admin/patients/update")
	public String updatePatient(Patient patient, @RequestParam("imageFile") MultipartFile imageFile,
			RedirectAttributes redirect) throws IOException {
		Patient oldPatient = patientRepository.findById(patient.getId()).orElseThrow();
		if (!imageFile.isEmpty()) {
			String fileName = System.currentTimeMillis() + "_" + imageFile.getOriginalFilename();
			Path uploadPath = Paths.get("src/main/resources/static/uploads/patients");
			if (!Files.exists(uploadPath)) {
				Files.createDirectories(uploadPath);
			}
			imageFile.transferTo(new File(uploadPath.toFile(), fileName));
			patient.setProfileImage("/uploads/patients/" + fileName);
		} else {
			patient.setProfileImage(oldPatient.getProfileImage());
		}
		patient.setRegistrationDate(oldPatient.getRegistrationDate());
		patientRepository.save(patient);
		redirect.addFlashAttribute("success", "Patient updated successfully");
		return "redirect:/admin/patients/manage";
	}

	@GetMapping("/admin/patients/view")
	public String viewPatients(Model model) {
		model.addAttribute("patients", patientRepository.findAll());
		return "admin/view-patients";
	}

	@GetMapping("/admin/patients/manage")
	public String managePatients(Model model) {
		model.addAttribute("patients", patientRepository.findAll());
		return "admin/manage-patients";
	}

	@GetMapping("/admin/patients/delete/{id}")
	public String deletePatient(@PathVariable Long id, RedirectAttributes redirect) {
		patientRepository.deleteById(id);
		redirect.addFlashAttribute("danger", "Patient deleted successfully");
		return "redirect:/admin/patients/manage";
	}

	@GetMapping("/admin/departments")
	public String viewDepartments(Model model) {
		model.addAttribute("department", new Department());
		model.addAttribute("departments", departmentRepository.findAll());
		model.addAttribute("editMode", false);
		return "admin/departments";
	}

	@GetMapping("/admin/departments/edit/{id}")
	public String editDepartment(@PathVariable Long id, Model model) {
		Department department = departmentRepository.findById(id)
				.orElseThrow(() -> new RuntimeException("Department not found"));
		model.addAttribute("department", department);
		model.addAttribute("departments", departmentRepository.findAll());
		model.addAttribute("editMode", true);

		return "admin/departments";
	}

	@PostMapping("/admin/departments/save")
	public String saveDepartment(Department department, RedirectAttributes redirect) {
		boolean update = department.getId() != null;
		departmentRepository.save(department);

		if (update) {
			redirect.addFlashAttribute("success", "Department updated successfully");
		} else {
			redirect.addFlashAttribute("success", "New department added successfully");
		}

		return "redirect:/admin/departments";
	}

	@GetMapping("/admin/departments/delete/{id}")
	public String deleteDepartment(@PathVariable Long id, RedirectAttributes redirect) {
		departmentRepository.deleteById(id);
		redirect.addFlashAttribute("danger", "Department deleted successfully");
		return "redirect:/admin/departments";
	}

	@GetMapping("/admin/specializations")
	public String viewSpecializations(Model model) {
		model.addAttribute("specialization", new Specialization());
		model.addAttribute("specializations", specializationRepository.findAll());
		model.addAttribute("editMode", false);
		return "admin/specializations";
	}

	@GetMapping("/admin/specializations/edit/{id}")
	public String editSpecialization(@PathVariable Long id, Model model) {
		Specialization specialization = specializationRepository.findById(id)
				.orElseThrow(() -> new RuntimeException("Specialization not found"));

		model.addAttribute("specialization", specialization);
		model.addAttribute("specializations", specializationRepository.findAll());
		model.addAttribute("editMode", true);

		return "admin/specializations";
	}

	@PostMapping("/admin/specializations/save")
	public String saveSpecialization(Specialization specialization, RedirectAttributes redirect) {
		boolean update = specialization.getId() != null;
		specializationRepository.save(specialization);

		if (update) {
			redirect.addFlashAttribute("success", "Specialization updated successfully");
		} else {
			redirect.addFlashAttribute("success", "New specialization added successfully");
		}

		return "redirect:/admin/specializations";
	}

	@GetMapping("/admin/specializations/delete/{id}")
	public String deleteSpecialization(@PathVariable Long id, RedirectAttributes redirect) {
		specializationRepository.deleteById(id);
		redirect.addFlashAttribute("danger", "Specialization deleted successfully");
		return "redirect:/admin/specializations";
	}

	@GetMapping("/admin/doctors/add")
	public String addDoctorPage(Model model) {
		model.addAttribute("doctor", new Doctor());
		model.addAttribute("departments", departmentRepository.findAll());
		model.addAttribute("specializations", specializationRepository.findAll());
		return "admin/add-doctor";
	}

	@PostMapping("/admin/doctors/save")
	public String saveDoctor(Doctor doctor, @RequestParam("imageFile") MultipartFile imageFile,
			RedirectAttributes redirect) throws IOException {

		if (!imageFile.isEmpty()) {
			String fileName = System.currentTimeMillis() + "_" + imageFile.getOriginalFilename();
			Path uploadPath = Paths.get("src/main/resources/static/uploads/doctors");
			if (!Files.exists(uploadPath)) {
				Files.createDirectories(uploadPath);
			}
			imageFile.transferTo(new File(uploadPath.toFile(), fileName));
			doctor.setProfileImage("/uploads/doctors/" + fileName);
		}
		doctorRepository.save(doctor);
		
		if (userRepository.findByEmail(doctor.getEmail()).isEmpty()) {

		    User user = new User();

		    user.setName(doctor.getDoctorName());
		    user.setEmail(doctor.getEmail());
		    user.setPassword(passwordEncoder.encode(doctor.getPhone()));
		    user.setRole(Role.DOCTOR);

		    userRepository.save(user);
		}
		
		redirect.addFlashAttribute("success", "Doctor added successfully");
		return "redirect:/admin/doctors/manage";
	}

	@GetMapping("/admin/doctors/profile/{id}")
	public String doctorProfile(@PathVariable Long id, Model model) {
		Doctor doctor = doctorRepository.findById(id).orElseThrow();
		model.addAttribute("doctor", doctor);
		return "admin/doctor-profile";
	}

	@GetMapping("/admin/doctors/view")
	public String viewDoctors(Model model) {
		model.addAttribute("doctors", doctorRepository.findAll());
		return "admin/view-doctors";
	}

	@GetMapping("/admin/doctors/manage")
	public String manageDoctors(Model model) {
		model.addAttribute("doctors", doctorRepository.findAll());
		return "admin/manage-doctors";
	}

	@GetMapping("/admin/doctors/delete/{id}")
	public String deleteDoctor(@PathVariable Long id, RedirectAttributes redirect) {
		doctorRepository.deleteById(id);
		redirect.addFlashAttribute("danger", "Doctor deleted successfully");
		return "redirect:/admin/doctors/manage";
	}

	@GetMapping("/admin/doctors/edit/{id}")
	public String editDoctorPage(@PathVariable Long id, Model model) {

		Doctor doctor = doctorRepository.findById(id).orElseThrow();
		model.addAttribute("doctor", doctor);
		model.addAttribute("departments", departmentRepository.findAll());
		model.addAttribute("specializations", specializationRepository.findAll());
		return "admin/edit-doctor";

	}

	@PostMapping("/admin/doctors/update")
	public String updateDoctor(Doctor doctor, @RequestParam("imageFile") MultipartFile imageFile,
			RedirectAttributes redirect) throws IOException {

		Doctor oldDoctor = doctorRepository.findById(doctor.getId()).orElseThrow();

		if (!imageFile.isEmpty()) {
			String fileName = System.currentTimeMillis() + "_" + imageFile.getOriginalFilename();
			Path uploadPath = Paths.get("src/main/resources/static/uploads/doctors");
			if (!Files.exists(uploadPath)) {
				Files.createDirectories(uploadPath);
			}

			imageFile.transferTo(new File(uploadPath.toFile(), fileName));
			doctor.setProfileImage("/uploads/doctors/" + fileName);
		} else {
			doctor.setProfileImage(oldDoctor.getProfileImage());
		}

		doctorRepository.save(doctor);
		redirect.addFlashAttribute("success", "Doctor updated successfully");
		return "redirect:/admin/doctors/manage";
	}

	@GetMapping("/admin/doctors/toggle/{id}")
	public String toggleDoctor(

			@PathVariable Long id,

			RedirectAttributes redirect

	) {

		Doctor doctor = doctorRepository.findById(id).orElseThrow();
		doctor.setAvailable(!doctor.getAvailable());
		doctorRepository.save(doctor);
		redirect.addFlashAttribute("success", "Doctor availability updated");
		return "redirect:/admin/doctors/manage";

	}

	@GetMapping("/admin/doctors/leave/{id}")
	public String doctorLeave(@PathVariable Long id, Model model) {

		Doctor doctor =

				doctorRepo.findById(id).orElseThrow();

		model.addAttribute("doctor", doctor);

		return "admin/doctor-leave";

	}

	@PostMapping("/admin/doctors/leave/save")
	public String saveDoctorLeave(@ModelAttribute Doctor doctor, RedirectAttributes redirect) {

		Doctor db = doctorRepo.findById(doctor.getId()).orElseThrow();

		db.setLeaveFrom(doctor.getLeaveFrom());

		db.setLeaveTo(doctor.getLeaveTo());

		/* AUTO STATUS */

		if (

		doctor.getLeaveFrom() != null

				&&

				doctor.getLeaveTo() != null

		) {

			db.setAvailable(false);

		}

		else {

			db.setAvailable(true);

		}

		doctorRepo.save(db);

		redirect.addFlashAttribute("success", "Leave applied successfully");

		return "redirect:/admin/doctors/manage";

	}

	@GetMapping("/admin/appointments/add")
	public String appointmentPage(Model model) {

		model.addAttribute("appointment", new Appointment());

		model.addAttribute("patients", patientRepository.findAll());

		model.addAttribute("doctors", doctorRepository.findAvailableDoctors());
		return "admin/add-appointment";

	}

	@PostMapping("/admin/appointments/save")
	public String saveAppointment(Appointment appointment, RedirectAttributes redirect) {

		boolean alreadyBooked = appointmentRepository.existsByDoctorNameAndAppointmentDateAndAppointmentTime(
				appointment.getDoctorName(), appointment.getAppointmentDate(), appointment.getAppointmentTime());

		if (alreadyBooked) {
			redirect.addFlashAttribute("danger", "This doctor already has an appointment in this time slot");

			return "redirect:/admin/appointments/add";
		}

		appointmentRepository.save(appointment);

		redirect.addFlashAttribute("success", "Appointment booked successfully");

		return "redirect:/admin/appointments";
	}

	@GetMapping("/admin/appointments")
	public String viewAppointments(Model model) {

		List<Appointment> appointments = appointmentRepository.findAll();

		model.addAttribute("appointments", appointments);
		model.addAttribute("totalAppointments", appointments.size());
		model.addAttribute("scheduledCount",
				appointments.stream().filter(a -> a.getStatus() == null || a.getStatus().equals("Scheduled")).count());
		model.addAttribute("completedCount",
				appointments.stream().filter(a -> "Completed".equals(a.getStatus())).count());
		model.addAttribute("cancelledCount",
				appointments.stream().filter(a -> "Cancelled".equals(a.getStatus())).count());

		return "admin/appointment-calendar";
	}

	@GetMapping("/admin/appointments/delete/{id}")

	public String deleteAppointment(@PathVariable Long id, RedirectAttributes redirect) {

		appointmentRepository.deleteById(id);

		redirect.addFlashAttribute("danger", "Appointment deleted");

		return "redirect:/admin/appointments";

	}

	@GetMapping("/admin/appointments/edit/{id}")
	public String editAppointment(@PathVariable Long id, Model model) {

		Appointment appointment = appointmentRepository.findById(id).orElseThrow();

		model.addAttribute("appointment", appointment);

		model.addAttribute("patients", patientRepository.findAll());

		model.addAttribute("doctors", doctorRepository.findAll());

		return "admin/edit-appointment";
	}

	@PostMapping("/admin/appointments/update")
	public String updateAppointment(Appointment appointment, RedirectAttributes redirect) {

		appointmentRepository.save(appointment);

		redirect.addFlashAttribute("success", "Appointment updated successfully");

		return "redirect:/admin/appointments";
	}

	@GetMapping("/admin/appointments/details/{id}")
	public String appointmentDetails(@PathVariable Long id, Model model) {

		Appointment appointment = appointmentRepository.findById(id).orElseThrow();

		model.addAttribute("appointment", appointment);

		return "admin/appointment-details";

	}

	@GetMapping("/admin/appointments/calendar")
	public String appointmentCalendar(Model model) {

		model.addAttribute("appointments", appointmentRepository.findAll());

		return "admin/appointment-calendar";
	}

	@ResponseBody
	@GetMapping("/admin/appointments/slots")
	public List<String> getBookedSlots(@RequestParam String doctor, @RequestParam String date) {
		return appointmentRepository.findByDoctorNameAndAppointmentDate(doctor, java.time.LocalDate.parse(date))
				.stream().map(Appointment::getAppointmentTime).toList();
	}

	@GetMapping("/admin/pharmacy")
	public String pharmacy(Model model) {

		model.addAttribute("medicines", medicineRepository.findAll());

		model.addAttribute("totalMedicine", medicineRepository.count());

		model.addAttribute("lowStock", medicineRepository.findByQuantityLessThan(10).size());

		model.addAttribute("expired", medicineRepository.findByExpiryDateBefore(java.time.LocalDate.now()).size());

		return "admin/pharmacy/medicine-cards";
	}

	@GetMapping("/admin/pharmacy/add")
	public String addMedicinePage(Model model) {

		model.addAttribute("medicine", new Medicine());
		model.addAttribute("vendors", vendorRepository.findAll());

		return "admin/pharmacy/add-medicine";
	}

	@PostMapping("/admin/pharmacy/save")
	public String saveMedicine(Medicine medicine,
			@RequestParam(value = "imageFile", required = false) MultipartFile imageFile, RedirectAttributes redirect)
			throws Exception {

		if (imageFile != null && !imageFile.isEmpty()) {

			String fileName = System.currentTimeMillis() + "_" + imageFile.getOriginalFilename();

			Path path = Paths.get("src/main/resources/static/uploads/medicines");

			Files.createDirectories(path);

			imageFile.transferTo(new File(path.toFile(), fileName));

			medicine.setImage("/uploads/medicines/" + fileName);
		}

		if (medicine.getQuantity() != null && medicine.getQuantity() < 10) {
			medicine.setStatus("Low Stock");

		} else if (medicine.getExpiryDate() != null && medicine.getExpiryDate().isBefore(java.time.LocalDate.now())) {
			medicine.setStatus("Expired");
		} else {
			medicine.setStatus("Available");
		}

		medicineRepository.save(medicine);

		redirect.addFlashAttribute("success", "Medicine added successfully");

		return "redirect:/admin/pharmacy";
	}

	@GetMapping("/admin/vendors/add")
	public String addVendor(Model model) {
		model.addAttribute("vendor", new Vendor());
		return "admin/pharmacy/add-vendor";

	}

	@GetMapping("/admin/vendors")
	public String vendors(Model model) {

		model.addAttribute("vendors", vendorRepository.findAll());
		return "admin/pharmacy/vendors";
	}

	@PostMapping("/admin/vendors/save")
	public String saveVendor(Vendor vendor,
			@RequestParam(value = "imageFile", required = false) MultipartFile imageFile, RedirectAttributes redirect)
			throws Exception {

		if (imageFile != null && !imageFile.isEmpty()) {

			String fileName = System.currentTimeMillis() + "_" + imageFile.getOriginalFilename();

			Path path = Paths.get("src/main/resources/static/uploads/vendors");

			Files.createDirectories(path);

			imageFile.transferTo(new File(path.toFile(), fileName));

			vendor.setProfileImage("/uploads/vendors/" + fileName);
		}

		vendorRepository.save(vendor);

		redirect.addFlashAttribute("success", "Vendor added successfully");

		return "redirect:/admin/vendors";
	}

	@GetMapping("/admin/vendors/profile/{id}")
	public String vendorProfile(@PathVariable Long id, Model model) {

		Vendor vendor = vendorRepository.findById(id).orElseThrow();

		model.addAttribute("vendor", vendor);

		model.addAttribute("medicines", medicineRepository.findAll());

		return "admin/pharmacy/vendor-profile";

	}

	@GetMapping("/admin/vendors/edit/{id}")
	public String editVendor(@PathVariable Long id, Model model) {

		model.addAttribute("vendor", vendorRepository.findById(id).orElseThrow());

		return "admin/pharmacy/edit-vendor";
	}

	@PostMapping("/admin/vendors/update")
	public String updateVendor(Vendor vendor,
			@RequestParam(value = "imageFile", required = false) MultipartFile imageFile, RedirectAttributes redirect)
			throws Exception {

		Vendor oldVendor = vendorRepository.findById(vendor.getId()).orElseThrow();

		if (imageFile != null && !imageFile.isEmpty()) {

			String fileName = System.currentTimeMillis() + "_" + imageFile.getOriginalFilename();

			Path path = Paths.get("src/main/resources/static/uploads/vendors");

			Files.createDirectories(path);

			imageFile.transferTo(new File(path.toFile(), fileName));

			vendor.setProfileImage("/uploads/vendors/" + fileName);

		} else {
			vendor.setProfileImage(oldVendor.getProfileImage());
		}

		vendorRepository.save(vendor);

		redirect.addFlashAttribute("success", "Vendor updated successfully");

		return "redirect:/admin/vendors";
	}

	@GetMapping("/admin/vendors/delete/{id}")
	public String deleteVendor(@PathVariable Long id, RedirectAttributes redirect) {

		vendorRepository.deleteById(id);

		redirect.addFlashAttribute("danger", "Vendor deleted successfully");

		return "redirect:/admin/vendors";
	}

	@GetMapping("/admin/pharmacy/stock/{id}")
	public String manageStock(@PathVariable Long id, Model model) {

		model.addAttribute("medicine", medicineRepository.findById(id).orElseThrow());

		return "admin/pharmacy/manage-stock";

	}

	@PostMapping("/admin/pharmacy/stock/update")
	public String updateStock(@RequestParam Long id, @RequestParam Integer quantity, RedirectAttributes redirect) {

		Medicine medicine = medicineRepository.findById(id).orElseThrow();

		medicine.setQuantity(quantity);

		if (quantity <= 0) {
			medicine.setStatus("Out of Stock");
		} else if (quantity < 10) {
			medicine.setStatus("Low Stock");
		} else {
			medicine.setStatus("Available");
		}

		medicineRepository.save(medicine);

		redirect.addFlashAttribute("success", "Stock updated successfully");

		return "redirect:/admin/pharmacy";
	}

	@GetMapping("/admin/pharmacy/edit/{id}")
	public String editMedicine(@PathVariable Long id, Model model) {

		model.addAttribute("medicine", medicineRepository.findById(id).orElseThrow());
		model.addAttribute("vendors", vendorRepository.findAll());

		return "admin/pharmacy/edit-medicine";
	}

	@PostMapping("/admin/pharmacy/update")
	public String updateMedicine(Medicine medicine,
			@RequestParam(value = "imageFile", required = false) MultipartFile imageFile, RedirectAttributes redirect)
			throws Exception {

		Medicine oldMedicine = medicineRepository.findById(medicine.getId()).orElseThrow();

		if (imageFile != null && !imageFile.isEmpty()) {

			String fileName = System.currentTimeMillis() + "_" + imageFile.getOriginalFilename();

			Path path = Paths.get("src/main/resources/static/uploads/medicines");

			Files.createDirectories(path);

			imageFile.transferTo(new File(path.toFile(), fileName));

			medicine.setImage("/uploads/medicines/" + fileName);

		} else {
			medicine.setImage(oldMedicine.getImage());
		}

		if (medicine.getQuantity() != null && medicine.getQuantity() <= 0) {
			medicine.setStatus("Out of Stock");
		} else if (medicine.getQuantity() != null && medicine.getQuantity() < 10) {
			medicine.setStatus("Low Stock");
		} else if (medicine.getExpiryDate() != null && medicine.getExpiryDate().isBefore(java.time.LocalDate.now())) {
			medicine.setStatus("Expired");
		} else {
			medicine.setStatus("Available");
		}

		medicineRepository.save(medicine);

		redirect.addFlashAttribute("success", "Medicine updated successfully");

		return "redirect:/admin/pharmacy";
	}

	@GetMapping("/admin/pharmacy/delete/{id}")
	public String deleteMedicine(@PathVariable Long id, RedirectAttributes redirect) {

		medicineRepository.deleteById(id);

		redirect.addFlashAttribute("danger", "Medicine deleted successfully");

		return "redirect:/admin/pharmacy";
	}

	@GetMapping("/admin/pharmacy/low-stock")
	public String lowStock(Model model) {
		model.addAttribute("medicines", medicineRepository.findByQuantityLessThan(10));
		return "admin/pharmacy/low-stock";
	}

	@GetMapping("/admin/pharmacy/expiry")
	public String expiryAlert(Model model) {
		model.addAttribute("medicines", medicineRepository.findByExpiryDateBefore(java.time.LocalDate.now()));
		return "admin/pharmacy/expiry-alert";
	}

	@GetMapping("/admin/pharmacy/issue")
	public String issueMedicinePage(Model model) {
		model.addAttribute("issue", new MedicineIssue());
		model.addAttribute("medicines", medicineRepository.findAll());
		model.addAttribute("patients", patientRepository.findAll());
		model.addAttribute("doctors", doctorRepository.findAll());
		return "admin/pharmacy/issue-medicine";
	}

	@GetMapping("/admin/pharmacy/history")
	public String salesHistory(Model model) {

		model.addAttribute("sales", medicineIssueRepository.findAll());

		return "admin/pharmacy/sales-history";
	}

	@PostMapping("/admin/pharmacy/issue/save")
	public String saveIssueMedicine(MedicineIssue issue, @RequestParam Long medicineId, RedirectAttributes redirect) {

		Medicine medicine = medicineRepository.findById(medicineId).orElseThrow();

		if (medicine.getQuantity() < issue.getQuantity()) {
			redirect.addFlashAttribute("danger", "Not enough stock available");
			return "redirect:/admin/pharmacy/issue";
		}

		medicine.setQuantity(medicine.getQuantity() - issue.getQuantity());

		if (medicine.getQuantity() <= 0) {
			medicine.setStatus("Out of Stock");
		} else if (medicine.getQuantity() < 10) {
			medicine.setStatus("Low Stock");
		} else {
			medicine.setStatus("Available");
		}

		medicineRepository.save(medicine);

		issue.setMedicineName(medicine.getMedicineName());
		issue.setPrice(medicine.getPrice());
		issue.setTotalAmount(medicine.getPrice() * issue.getQuantity());
		issue.setIssueDate(java.time.LocalDate.now());

		medicineIssueRepository.save(issue);

		redirect.addFlashAttribute("success", "Medicine issued successfully");

		return "redirect:/admin/pharmacy/history";
	}

	@GetMapping("/admin/lab")
	public String laboratory(@RequestParam(defaultValue = "all") String filter,

			Model model) {

		List<LabRequest> requests;

		if (filter.equals("pending")) {

			requests = labRequestRepository.findByStatus("Pending");

		} else if (filter.equals("completed")) {

			requests = labRequestRepository.findByStatus("Completed");

		} else {

			requests = labRequestRepository.findTop10ByOrderByDateDesc();

		}

		model.addAttribute("requests", requests);

		model.addAttribute("totalTests", labRequestRepository.count());

		model.addAttribute("pending", labRequestRepository.countByStatus("Pending"));

		model.addAttribute("completed", labRequestRepository.countByStatus("Completed"));

		model.addAttribute("today", labRequestRepository.countByDate(java.time.LocalDate.now()));

		return "admin/lab/dashboard";

	}

	@GetMapping("/admin/lab/upload/{id}")
	public String uploadLabReportPage(@PathVariable Long id, Model model) {

		LabRequest request = labRequestRepository.findById(id).orElseThrow();

		model.addAttribute("request", request);

		return "admin/lab/upload-report";
	}

	@PostMapping("/admin/lab/upload/save")
	public String saveLabReport(@RequestParam Long id, @RequestParam("reportFile") MultipartFile reportFile,
			RedirectAttributes redirect) throws IOException {

		LabRequest request = labRequestRepository.findById(id).orElseThrow();

		if (reportFile == null || reportFile.isEmpty()) {
			redirect.addFlashAttribute("danger", "Please select a report file");
			return "redirect:/admin/lab/upload/" + id;
		}
		if (request.getPatientEmail() == null || request.getPatientEmail().isBlank()) {
			patientRepository.findByPatientName(request.getPatientName())
					.ifPresent(p -> request.setPatientEmail(p.getEmail()));
		}

		String originalName = reportFile.getOriginalFilename();

		if (originalName == null) {
			originalName = "lab_report.pdf";
		}

		String cleanName = originalName.replaceAll("[^a-zA-Z0-9._-]", "_");

		String fileName = System.currentTimeMillis() + "_" + cleanName;

		Path uploadPath = Paths.get(System.getProperty("user.dir"), "uploads", "lab-reports");

		Files.createDirectories(uploadPath);

		Path filePath = uploadPath.resolve(fileName);

		reportFile.transferTo(filePath.toFile());

		request.setReportUrl("/uploads/lab-reports/" + fileName);
		request.setStatus("Completed");

		labRequestRepository.save(request);

		redirect.addFlashAttribute("success", "Lab report uploaded successfully");

		return "redirect:/admin/lab";
	}

	@GetMapping("/admin/billing")
	public String billing(@RequestParam(defaultValue = "all") String filter, Model model) {

		List<Bill> bills;

		if (filter.equals("paid")) {
			bills = billRepository.findByPaymentStatus("Paid");
		} else if (filter.equals("pending")) {
			bills = billRepository.findByPaymentStatus("Pending");
		} else {
			bills = billRepository.findAll();
		}

		double totalRevenue = billRepository.findByPaymentStatus("Paid").stream().mapToDouble(Bill::getTotalAmount)
				.sum();

		model.addAttribute("bill", new Bill());
		model.addAttribute("patients", patientRepository.findAll());
		model.addAttribute("doctors", doctorRepository.findAll());

		model.addAttribute("bills", bills);
		model.addAttribute("totalBills", billRepository.count());
		model.addAttribute("paidBills", billRepository.countByPaymentStatus("Paid"));
		model.addAttribute("pendingBills", billRepository.countByPaymentStatus("Pending"));
		model.addAttribute("totalRevenue", totalRevenue);

		return "admin/billing";
	}

	@PostMapping("/admin/billing/save")
	public String saveBill(Bill bill, RedirectAttributes redirect) {

		double total = bill.getAppointmentCharge() + bill.getMedicineCharge() + bill.getLabCharge()
				+ bill.getRoomCharge() + bill.getOtherCharge();

		bill.setTotalAmount(total);
		bill.setBillDate(java.time.LocalDate.now());

		billRepository.save(bill);

		redirect.addFlashAttribute("success", "Bill generated successfully");

		return "redirect:/admin/billing";
	}

	@GetMapping("/admin/staff")
	public String staff(Model model) {

		model.addAttribute("users", userRepository.findAll());
		model.addAttribute("doctors", doctorRepository.findAll());

		long staffCount = userRepository.count() + doctorRepository.count();

		model.addAttribute("staffCount", staffCount);

		return "admin/staff";
	}

	@GetMapping("/admin/reports")
	public String reports(Model model) {

		model.addAttribute("patients", patientRepository.count());

		model.addAttribute("doctors", doctorRepository.count());

		model.addAttribute("appointments", appointmentRepository.count());

		model.addAttribute("bills", billRepository.count());

		model.addAttribute("revenue", billRepository.findAll().stream().mapToDouble(b ->

		b.getTotalAmount() == null ? 0 : b.getTotalAmount()).sum());

		return "admin/reports";

	}

	@GetMapping("/admin/settings")
	public String settings() {

		return "admin/settings";

	}

	@GetMapping("/admin/doctor-leaves")
	public String doctorLeaves(@RequestParam(defaultValue = "all") String filter, Model model) {

		List<DoctorLeave> leaves;

		if (filter.equals("pending")) {

			leaves = doctorLeaveRepo.findAll().stream().filter(l -> l.getStatus().equals("Pending")).toList();

		}

		else {

			leaves = doctorLeaveRepo.findAll();

		}

		model.addAttribute("leaves", leaves);

		return "admin/doctor-leaves";

	}

	@PostMapping("/admin/doctor-leaves/approve")
	public String approveLeave(@RequestParam Long id, RedirectAttributes redirect) {

		DoctorLeave leave = doctorLeaveRepo.findById(id).orElseThrow();

		leave.setStatus("Approved");
		doctorLeaveRepo.save(leave);

		Doctor doctor = doctorRepo.findByEmail(leave.getDoctorEmail()).orElseThrow();

		doctor.setAvailable(false);
		doctor.setLeaveFrom(leave.getLeaveFrom());
		doctor.setLeaveTo(leave.getLeaveTo());

		doctorRepo.save(doctor);

		redirect.addFlashAttribute("success", "Doctor leave approved successfully");

		return "redirect:/admin/doctor-leaves";
	}

	@PostMapping("/admin/doctor-leaves/reject")
	public String rejectLeave(@RequestParam Long id, RedirectAttributes redirect) {

		DoctorLeave leave = doctorLeaveRepo.findById(id).orElseThrow();

		leave.setStatus("Rejected");
		doctorLeaveRepo.save(leave);

		redirect.addFlashAttribute("danger", "Doctor leave rejected");

		return "redirect:/admin/doctor-leaves";
	}
}