package com.hospital.hms.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.authentication.dao.DaoAuthenticationProvider;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;

@Configuration
public class SecurityConfig {

	private final CustomLoginSuccessHandler customLoginSuccessHandler;

	public SecurityConfig(CustomLoginSuccessHandler customLoginSuccessHandler) {
		this.customLoginSuccessHandler = customLoginSuccessHandler;
	}

	@Bean
	SecurityFilterChain securityFilterChain(HttpSecurity http, UserDetailsService service) throws Exception {

		http

				.authenticationProvider(authenticationProvider(service, passwordEncoder()))

				.csrf(csrf -> csrf.disable())

				.authorizeHttpRequests(auth -> auth

						.requestMatchers("/", "/login", "/css/**", "/js/**", "/images/**", "/uploads/**")

						.permitAll()

						.requestMatchers("/admin/**").hasRole("ADMIN")

						.requestMatchers("/doctor/**").hasRole("DOCTOR")

						.requestMatchers("/patient/**").hasRole("PATIENT")

						.anyRequest()

						.authenticated())

				.formLogin(form -> form

						.loginPage("/")

						.loginProcessingUrl("/login")

						.successHandler(customLoginSuccessHandler)

						.failureUrl("/?error")

						.permitAll())

				.logout(logout -> logout

						.logoutSuccessUrl("/?logout"));

		return http.build();

	}

	@Bean
	PasswordEncoder passwordEncoder() {
		return new org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder();
	}

	@Bean
	DaoAuthenticationProvider authenticationProvider(UserDetailsService service, PasswordEncoder encoder) {

		DaoAuthenticationProvider provider = new DaoAuthenticationProvider();

		provider.setUserDetailsService(service);

		provider.setPasswordEncoder(org.springframework.security.crypto.password.NoOpPasswordEncoder.getInstance());

		return provider;

	}
}