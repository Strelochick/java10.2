package com.mpt.dentalclinic.service;

import java.util.HashSet;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.stream.Collectors;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.mpt.dentalclinic.entity.RoleEntity;
import com.mpt.dentalclinic.entity.UserEntity;
import com.mpt.dentalclinic.repository.RoleRepository;
import com.mpt.dentalclinic.repository.UserRepository;

@Service
@Transactional
public class UserService {
    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final PasswordEncoder passwordEncoder;

    public UserService(UserRepository userRepository, RoleRepository roleRepository, PasswordEncoder passwordEncoder) {
        this.userRepository = userRepository;
        this.roleRepository = roleRepository;
        this.passwordEncoder = passwordEncoder;
    }

    public UserEntity createUser(UserEntity user) {
        // Проверяем, существует ли пользователь с таким email
        if (userRepository.findByEmail(user.getEmail()).isPresent()) {
            throw new RuntimeException("Пользователь с таким email уже существует");
        }
        
        // Хешируем пароль
        if (user.getPassword() != null && !user.getPassword().isEmpty()) {
            user.setPassword(passwordEncoder.encode(user.getPassword()));
        } else {
            throw new RuntimeException("Пароль не может быть пустым");
        }
        
        // Нормализуем телефон (если пустой или только пробелы, устанавливаем null)
        if (user.getPhone() != null && user.getPhone().trim().isEmpty()) {
            user.setPhone(null);
        }
        
        // Устанавливаем активность по умолчанию
        user.setActive(true);
        
        // Если роли не назначены, назначаем роль ROLE_INMATE по умолчанию
        if (user.getRoles() == null || user.getRoles().isEmpty()) {
            RoleEntity defaultRole = roleRepository.findByRoleName("ROLE_INMATE")
                    .orElseThrow(() -> new RuntimeException("Роль ROLE_INMATE не найдена"));
            Set<RoleEntity> roles = new HashSet<>();
            roles.add(defaultRole);
            user.setRoles(roles);
        }
        
        return userRepository.save(user);
    }

    @Transactional(readOnly = true)
    public Optional<UserEntity> findById(Integer id) {
        return userRepository.findById(id)
                .map(this::removePassword);
    }

    @Transactional(readOnly = true)
    public List<UserEntity> findAll() {
        return userRepository.findAll().stream()
                .map(this::removePassword)
                .collect(Collectors.toList());
    }

    public Optional<UserEntity> findByEmail(String email) {
    return userRepository.findByEmail(email);
}

    @Transactional(readOnly = true)
    public Page<UserEntity> findAllWithPagination(int page, int size) {
        return userRepository.findAll(PageRequest.of(page, size))
                .map(this::removePassword);
    }


    @Transactional(readOnly = true)
    public List<UserEntity> searchUsers(String name, String email, Integer userId) {
        if (userId != null) {
            return userRepository.findById(userId)
                    .map(user -> List.of(removePassword(user)))
                    .orElse(List.of());
        } else if (name != null || email != null) {
            return userRepository.findByNameContainingIgnoreCaseOrEmailContainingIgnoreCase(
                    name != null ? name : "",
                    email != null ? email : "")
                    .stream()
                    .map(this::removePassword)
                    .collect(Collectors.toList());
        }
        return findAll();
    }

    public UserEntity updateUser(UserEntity user) {
        UserEntity existingUser = userRepository.findById(user.getUserId())
                .orElseThrow(() -> new RuntimeException("Пользователь не найден с id: " + user.getUserId()));
        
        if (user.getName() != null) existingUser.setName(user.getName());
        if (user.getSurname() != null) existingUser.setSurname(user.getSurname());
        if (user.getLastname() != null) existingUser.setLastname(user.getLastname());
        if (user.getEmail() != null && !user.getEmail().equals(existingUser.getEmail())) {
            // Проверяем, не занят ли новый email другим пользователем
            if (userRepository.findByEmail(user.getEmail()).isPresent()) {
                throw new RuntimeException("Пользователь с таким email уже существует");
            }
            existingUser.setEmail(user.getEmail());
        }
        // Нормализуем телефон (если пустой или только пробелы, устанавливаем null)
        if (user.getPhone() != null) {
            String phone = user.getPhone().trim();
            existingUser.setPhone(phone.isEmpty() ? null : phone);
        }
        if (user.getAddress() != null) existingUser.setAddress(user.getAddress());
        if (user.getMedicalCardNumber() != null) existingUser.setMedicalCardNumber(user.getMedicalCardNumber());
        
        // Хешируем пароль, если он был изменен
        if (user.getPassword() != null && !user.getPassword().isEmpty()) {
            existingUser.setPassword(passwordEncoder.encode(user.getPassword()));
        }
        
        return userRepository.save(existingUser);
    }

    public void deleteUser(Integer id) {
        userRepository.deleteById(id);
    }

    private UserEntity removePassword(UserEntity user) {
        user.setPassword(null);
        return user;
    }
}