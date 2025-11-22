package com.mpt.dentalclinic.controller;

import com.mpt.dentalclinic.entity.RoleEntity;
import com.mpt.dentalclinic.entity.UserEntity;
import com.mpt.dentalclinic.repository.RoleRepository;
import com.mpt.dentalclinic.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

@Controller
@RequestMapping("/userList")
public class UserListController {

    @Autowired
    private UserService userService;
    
    @Autowired
    private RoleRepository roleRepository;

    @GetMapping
    public String getAllUsers(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(required = false) String name,
            @RequestParam(required = false) String email,
            @RequestParam(required = false) Integer userId,
            @RequestParam(required = false) String success,
            @RequestParam(required = false) String error,
            Model model) {
        
        try {
            int pageSize = 10;
            Page<UserEntity> userPage;
            
            if ((name != null && !name.isEmpty()) || (email != null && !email.isEmpty()) || userId != null) {
                List<UserEntity> users = userService.searchUsers(name, email, userId);
                userPage = new PageImpl<>(
                    users,
                    PageRequest.of(page, pageSize),
                    users.size()
                );
            } else {
                userPage = userService.findAllWithPagination(page, pageSize);
            }
            
            model.addAttribute("users", userPage.getContent());
            model.addAttribute("currentPage", page);
            model.addAttribute("totalPages", userPage.getTotalPages());
            model.addAttribute("name", name);
            model.addAttribute("email", email);
            model.addAttribute("userId", userId);
            model.addAttribute("roles", roleRepository.findAll());
            
            if (success != null) {
                model.addAttribute("success", success);
            }
            if (error != null) {
                model.addAttribute("error", error);
            }
            
            return "userList";
        } catch (Exception e) {
            e.printStackTrace();
            model.addAttribute("error", "Ошибка при загрузке данных: " + e.getMessage());
            model.addAttribute("roles", roleRepository.findAll());
            return "userList";
        }
    }

    @GetMapping("/edit/{id}")
    public String editUserForm(@PathVariable Integer id, 
                              @RequestParam(defaultValue = "0") int page,
                              Model model) {
        try {
            UserEntity userToEdit = userService.findById(id).orElse(null);
            Page<UserEntity> userPage = userService.findAllWithPagination(page, 10);
            
            model.addAttribute("userToEdit", userToEdit);
            model.addAttribute("users", userPage.getContent());
            model.addAttribute("currentPage", page);
            model.addAttribute("totalPages", userPage.getTotalPages());
            model.addAttribute("roles", roleRepository.findAll());
            
            return "userList";
        } catch (Exception e) {
            e.printStackTrace();
            return "redirect:/userList?error=" + e.getMessage();
        }
    }

    @PostMapping("/add")
    public String addUser(
            @RequestParam String name,
            @RequestParam(required = false) String surname,
            @RequestParam(required = false) String lastname,
            @RequestParam String email,
            @RequestParam String password,
            @RequestParam(required = false) String phone,
            @RequestParam(required = false) String address,
            @RequestParam(required = false) String medicalCardNumber,
            @RequestParam(required = false) List<Integer> roleIds) {
        try {
            UserEntity user = new UserEntity();
            user.setName(name);
            user.setSurname(surname);
            user.setLastname(lastname);
            user.setEmail(email);
            user.setPassword(password);
            user.setPhone(phone);
            user.setAddress(address);
            user.setMedicalCardNumber(medicalCardNumber);
            
            // Назначаем роли
            if (roleIds != null && !roleIds.isEmpty()) {
                Set<RoleEntity> roles = new HashSet<>();
                for (Integer roleId : roleIds) {
                    roleRepository.findById(roleId).ifPresent(roles::add);
                }
                user.setRoles(roles);
            }
            
            userService.createUser(user);
            return "redirect:/userList?success=Пользователь+успешно+добавлен";
        } catch (Exception e) {
            e.printStackTrace();
            String errorMsg = e.getMessage() != null ? e.getMessage() : "Ошибка при добавлении пользователя";
            return "redirect:/userList?error=" + URLEncoder.encode(errorMsg, StandardCharsets.UTF_8);
        }
    }

    @PostMapping("/update/{id}")
    public String updateUser(@PathVariable Integer id, @ModelAttribute UserEntity user) {
        try {
            user.setUserId(id);
            userService.updateUser(user);
            return "redirect:/userList?success=Пользователь успешно обновлен";
        } catch (Exception e) {
            e.printStackTrace();
            return "redirect:/userList?error=" + e.getMessage();
        }
    }

    @PostMapping("/delete")
    public String deleteUser(@RequestParam Integer id) {
        try {
            userService.deleteUser(id);
            return "redirect:/userList?success=Пользователь успешно удален";
        } catch (Exception e) {
            e.printStackTrace();
            return "redirect:/userList?error=" + e.getMessage();
        }
    }
}

