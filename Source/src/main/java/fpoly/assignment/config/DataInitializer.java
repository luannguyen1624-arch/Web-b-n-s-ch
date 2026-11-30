package fpoly.assignment.config;

import fpoly.assignment.entity.*;
import fpoly.assignment.repository.*;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.util.Date;

@Configuration
public class DataInitializer {
    @Bean
    CommandLineRunner init(RoleRepository roleRepo, AccountRepository accRepo, AuthorityRepository authRepo,
                           CategoryRepository catRepo, ProductRepository prodRepo, PasswordEncoder encoder) {
        return args -> {
            if (roleRepo.count() == 0) {
                Role u = new Role(); u.setId("USER"); u.setName("Nguoi dung"); roleRepo.save(u);
                Role a = new Role(); a.setId("ADMIN"); a.setName("Quan tri"); roleRepo.save(a);
            }
            if (accRepo.count() == 0) {
                createUser(accRepo, authRepo, roleRepo, encoder, "user@gmail.com", "Nguyen Van User", false, "USER");
                createUser(accRepo, authRepo, roleRepo, encoder, "admin@gmail.com", "Tran Thi Admin", true, "ADMIN");
                Account both = createUser(accRepo, authRepo, roleRepo, encoder, "both@gmail.com", "Le Van Both", true, "USER");
                Authority au = new Authority(); au.setAccount(both); au.setRole(roleRepo.findById("ADMIN").orElseThrow()); authRepo.save(au);
            }
            if (catRepo.count() == 0) {
                Category c1 = new Category(); c1.setId("LAP"); c1.setName("Laptop"); catRepo.save(c1);
                Category c2 = new Category(); c2.setId("PHO"); c2.setName("Dien thoai"); catRepo.save(c2);
                Category c3 = new Category(); c3.setId("ACC"); c3.setName("Phu kien"); catRepo.save(c3);
                addProd(prodRepo, catRepo, "MacBook Air 13", 25990000.0, "LAP", "Mong nhe, pin lau", "https://picsum.photos/seed/lap1/600/400");
                addProd(prodRepo, catRepo, "Dell Inspiron 15", 18990000.0, "LAP", "Lam viec on dinh", "https://picsum.photos/seed/lap2/600/400");
                addProd(prodRepo, catRepo, "iPhone 15", 21990000.0, "PHO", "Camera tot, hieu nang cao", "https://picsum.photos/seed/pho1/600/400");
                addProd(prodRepo, catRepo, "Samsung Galaxy S24", 19990000.0, "PHO", "Man hinh dep", "https://picsum.photos/seed/pho2/600/400");
                addProd(prodRepo, catRepo, "Tai nghe Bluetooth", 990000.0, "ACC", "Pin 20 gio", "https://picsum.photos/seed/acc1/600/400");
                addProd(prodRepo, catRepo, "Chuot khong day", 490000.0, "ACC", "Em, gon", "https://picsum.photos/seed/acc2/600/400");
            }
        };
    }

    private Account createUser(AccountRepository accRepo, AuthorityRepository authRepo, RoleRepository roleRepo, PasswordEncoder encoder,
                               String username, String fullname, boolean admin, String roleId) {
        Account a = new Account();
        a.setUsername(username); a.setPassword(encoder.encode("123")); a.setFullname(fullname);
        a.setEmail(username); a.setActivated(true); a.setAdmin(admin);
        accRepo.save(a);
        Authority au = new Authority(); au.setAccount(a); au.setRole(roleRepo.findById(roleId).orElseThrow()); authRepo.save(au);
        return a;
    }

    private void addProd(ProductRepository prodRepo, CategoryRepository catRepo, String name, Double price, String catId, String desc, String img) {
        Product p = new Product();
        p.setName(name); p.setPrice(price); p.setCategory(catRepo.findById(catId).orElse(null));
        p.setDescription(desc); p.setImage(img); p.setAvailable(true); p.setCreateDate(new Date());
        prodRepo.save(p);
    }
}
