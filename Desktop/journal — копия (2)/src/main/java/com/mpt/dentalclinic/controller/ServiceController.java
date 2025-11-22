package com.mpt.dentalclinic.controller;

import java.math.BigDecimal;
import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.PageImpl;
import org.springframework.util.StringUtils;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import com.mpt.dentalclinic.entity.CategoryEntity;
import com.mpt.dentalclinic.entity.ServiceEntity;
import com.mpt.dentalclinic.service.CategoryService;
import com.mpt.dentalclinic.service.ServiceService;



@Controller
@RequestMapping("/serviceList")
public class ServiceController {

    @Autowired
    private ServiceService serviceService;
    
    @Autowired
    private CategoryService categoryService;

    @GetMapping
    public String getAllServices(
        @RequestParam(defaultValue = "0") int page,
        @RequestParam(required = false) String name,
        @RequestParam(required = false) Integer categoryServicesId,
        @RequestParam(required = false) String success,
        @RequestParam(required = false) String error,
        Model model) {
        
        // Инициализируем все атрибуты модели с дефолтными значениями
        model.addAttribute("services", List.of());
        model.addAttribute("categories", List.of());
        model.addAttribute("currentPage", 0);
        model.addAttribute("totalPages", 1);
        model.addAttribute("name", "");
        model.addAttribute("categoryServicesId", null);
        
        try {
            int pageSize = 10;
            
            // Загружаем категории
            try {
                List<CategoryEntity> categories = categoryService.findAll();
                if (categories != null) {
                    model.addAttribute("categories", categories);
                }
            } catch (Exception catEx) {
                catEx.printStackTrace();
                System.err.println("Ошибка загрузки категорий: " + catEx.getMessage());
            }
            
            // Загружаем услуги
            String searchName = (name != null && !name.trim().isEmpty()) ? name.trim() : null;
            Integer searchCategoryId = (categoryServicesId != null && categoryServicesId > 0) ? categoryServicesId : null;
            
            Page<ServiceEntity> servicePage = null;
            try {
                if (StringUtils.hasText(searchName) || searchCategoryId != null) {
                    servicePage = serviceService.searchServicesWithPagination(
                        searchName, 
                        searchCategoryId, 
                        PageRequest.of(page, pageSize)
                    );
                } else {
                    servicePage = serviceService.findAllWithPagination(page, pageSize);
                }
            } catch (Exception serviceEx) {
                serviceEx.printStackTrace();
                System.err.println("Ошибка загрузки услуг: " + serviceEx.getMessage());
                servicePage = new PageImpl<>(List.of(), PageRequest.of(page, pageSize), 0);
            }
            
            // Устанавливаем данные услуг в модель
            if (servicePage != null) {
                List<ServiceEntity> services = servicePage.getContent();
                model.addAttribute("services", services != null ? services : List.of());
                model.addAttribute("currentPage", page);
                model.addAttribute("totalPages", Math.max(1, servicePage.getTotalPages()));
            }
            
            model.addAttribute("name", searchName != null ? searchName : "");
            model.addAttribute("categoryServicesId", searchCategoryId);
            
            if (success != null) {
                model.addAttribute("success", success);
            }
            if (error != null) {
                model.addAttribute("error", error);
            }
            
        } catch (Exception e) {
            e.printStackTrace();
            System.err.println("Критическая ошибка: " + e.getMessage());
            model.addAttribute("error", "Ошибка загрузки данных. Проверьте подключение к базе данных.");
        }
        
        return "serviceList";
    }

    @GetMapping("/edit/{id}")
    public String editServiceForm(@PathVariable Integer id, 
                                 @RequestParam(defaultValue = "0") int page,
                                 Model model) {
        try {
            ServiceEntity serviceToEdit = serviceService.findById(id).orElse(null);
            Page<ServiceEntity> servicePage = serviceService.findAllWithPagination(page, 10);
            
            model.addAttribute("serviceToEdit", serviceToEdit);
            model.addAttribute("categories", categoryService.findAll());
            model.addAttribute("services", servicePage.getContent());
            model.addAttribute("currentPage", page);
            model.addAttribute("totalPages", Math.max(1, servicePage.getTotalPages()));
            
            return "serviceList";
        } catch (Exception e) {
            e.printStackTrace();
            return "redirect:/serviceList?error=" + java.net.URLEncoder.encode(e.getMessage(), java.nio.charset.StandardCharsets.UTF_8);
        }
    }

    @PostMapping("/add")
    public String addService(@RequestParam String name,
                            @RequestParam String description,
                            @RequestParam BigDecimal price,
                            @RequestParam Integer categoryServicesId) {
        try {
            CategoryEntity category = categoryService.findById(categoryServicesId)
                .orElseThrow(() -> new IllegalArgumentException("Категория не найдена"));
            
            ServiceEntity service = new ServiceEntity();
            service.setName(name);
            service.setDescription(description);
            service.setPrice(price);
            service.setCategory(category);
            
            serviceService.createService(service);
            return "redirect:/serviceList?success=Услуга+успешно+добавлена";
        } catch (Exception e) {
            e.printStackTrace();
            String errorMsg = e.getMessage() != null ? e.getMessage() : "Ошибка при добавлении услуги";
            return "redirect:/serviceList?error=" + java.net.URLEncoder.encode(errorMsg, java.nio.charset.StandardCharsets.UTF_8);
        }
    }

    @PostMapping("/update")
    public String updateService(@RequestParam Integer servicesId,
                              @RequestParam String name,
                              @RequestParam String description,
                              @RequestParam BigDecimal price,
                              @RequestParam Integer categoryServicesId) {
        try {
            ServiceEntity service = serviceService.findById(servicesId)
                .orElseThrow(() -> new IllegalArgumentException("Услуга не найдена"));
            
            CategoryEntity category = categoryService.findById(categoryServicesId)
                .orElseThrow(() -> new IllegalArgumentException("Категория не найдена"));
            
            service.setName(name);
            service.setDescription(description);
            service.setPrice(price);
            service.setCategory(category);
            
            serviceService.updateService(service);
            return "redirect:/serviceList?success=Услуга+успешно+обновлена";
        } catch (Exception e) {
            e.printStackTrace();
            String errorMsg = e.getMessage() != null ? e.getMessage() : "Ошибка при обновлении услуги";
            return "redirect:/serviceList?error=" + java.net.URLEncoder.encode(errorMsg, java.nio.charset.StandardCharsets.UTF_8);
        }
    }

    @PostMapping("/delete/{id}")
    public String deleteService(
        @PathVariable Integer id,
        @RequestParam(defaultValue = "0") int page,
        @RequestParam(required = false) String name,
        @RequestParam(required = false) Integer categoryServicesId) {
        
        serviceService.deleteService(id);
        
        String redirectUrl = String.format("/serviceList?page=%d", page);
        if (StringUtils.hasText(name)) {
            redirectUrl += "&name=" + name;
        }
        if (categoryServicesId != null) {
            redirectUrl += "&categoryServicesId=" + categoryServicesId;
        }
        
        return "redirect:" + redirectUrl + "&success=Услуга+успешно+удалена";
    }
}
