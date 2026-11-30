package fpoly.assignment.controller.api;

import fpoly.assignment.entity.*;
import fpoly.assignment.repository.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/admin")
public class AdminApi {
    @Autowired AccountRepository accountRepository;
    @Autowired OrderRepository orderRepository;
    @Autowired OrderDetailRepository orderDetailRepository;
    @Autowired AuthorityRepository authorityRepository;
    @Autowired RoleRepository roleRepository;
    @Autowired PasswordEncoder passwordEncoder;

    @GetMapping("/users")
    public List<Account> users() {
        return accountRepository.findAll();
    }

    @PostMapping("/users")
    public Account createUser(@RequestBody Map<String, Object> body) {
        String username = String.valueOf(body.get("username"));
        if (username == null || username.isBlank()) {
            throw new IllegalArgumentException("Username is required");
        }
        if (accountRepository.existsById(username)) {
            throw new IllegalArgumentException("Username already exists: " + username);
        }

        Account a = new Account();
        a.setUsername(username);
        a.setPassword(passwordEncoder.encode(String.valueOf(body.getOrDefault("password", "123"))));
        a.setFullname(String.valueOf(body.getOrDefault("fullname", username)));
        a.setEmail(String.valueOf(body.getOrDefault("email", username)));
        a.setPhoto(body.get("photo") == null ? null : String.valueOf(body.get("photo")));
        a.setActivated(!body.containsKey("activated") || Boolean.parseBoolean(String.valueOf(body.get("activated"))));

        boolean admin = body.containsKey("admin") && Boolean.parseBoolean(String.valueOf(body.get("admin")));
        a.setAdmin(admin);
        a = accountRepository.save(a);

        grantRole(a, "USER");
        if (admin) grantRole(a, "ADMIN");
        return a;
    }

    @PutMapping("/users/{username}")
    public Account updateUser(@PathVariable String username, @RequestBody Map<String, Object> body) {
        Account a = accountRepository.findById(username).orElseThrow();
        if (body.containsKey("fullname")) a.setFullname(String.valueOf(body.get("fullname")));
        if (body.containsKey("email")) a.setEmail(String.valueOf(body.get("email")));
        if (body.containsKey("activated")) a.setActivated(Boolean.parseBoolean(String.valueOf(body.get("activated"))));
        if (body.containsKey("photo")) a.setPhoto(body.get("photo") == null ? null : String.valueOf(body.get("photo")));
        boolean admin = body.containsKey("admin")
                ? Boolean.parseBoolean(String.valueOf(body.get("admin")))
                : Boolean.TRUE.equals(a.getAdmin());
        a.setAdmin(admin);
        a = accountRepository.save(a);
        syncRoles(a, admin);
        return a;
    }

    @DeleteMapping("/users/{username}")
    @Transactional
    public void deleteUser(@PathVariable String username) {
        for (Order o : orderRepository.findByAccountUsernameOrderByCreateDateDesc(username)) {
            orderDetailRepository.deleteByOrderId(o.getId());
            orderRepository.delete(o);
        }
        authorityRepository.findByAccountUsername(username).forEach(authorityRepository::delete);
        accountRepository.deleteById(username);
    }

    @GetMapping("/orders")
    public List<Order> orders() {
        return orderRepository.findAll();
    }

    @PutMapping("/orders/{id}/status")
    public Order updateStatus(@PathVariable Long id, @RequestBody Map<String, String> body) {
        Order o = orderRepository.findById(id).orElseThrow();
        o.setStatus(body.getOrDefault("status", o.getStatus()));
        return orderRepository.save(o);
    }

    private void grantRole(Account account, String roleId) {
        boolean exists = authorityRepository.findByAccountUsername(account.getUsername()).stream()
                .anyMatch(x -> roleId.equals(x.getRole().getId()));
        if (!exists) {
            Authority au = new Authority();
            au.setAccount(account);
            au.setRole(roleRepository.findById(roleId).orElseThrow());
            authorityRepository.save(au);
        }
    }

    private void syncRoles(Account account, boolean admin) {
        grantRole(account, "USER");
        List<Authority> authorities = authorityRepository.findByAccountUsername(account.getUsername());
        Authority adminAuthority = authorities.stream()
                .filter(x -> "ADMIN".equals(x.getRole().getId()))
                .findFirst().orElse(null);
        if (admin && adminAuthority == null) {
            grantRole(account, "ADMIN");
        } else if (!admin && adminAuthority != null) {
            authorityRepository.delete(adminAuthority);
        }
    }
}
