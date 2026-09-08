package com.hospital.hms.config;

import java.nio.file.Paths;

import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

public class WebConfig implements WebMvcConfigurer {

	@Override
	public void addResourceHandlers(ResourceHandlerRegistry registry) {

		String uploadPath = Paths.get(System.getProperty("user.dir"), "uploads").toUri().toString();

		registry.addResourceHandler("/uploads/**").addResourceLocations(uploadPath);
	}
}