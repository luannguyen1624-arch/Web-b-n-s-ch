package fpoly.assignment.controller.api;

import fpoly.assignment.entity.*;
import fpoly.assignment.repository.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;
import java.util.*;

@RestController
@RequestMapping("/api")
public class AccountApi {
    @Autowired AccountRepository accountRepository;
    @Autowired PasswordEncoder passwordEncoder;
    @Autowired OrderRepository orderRepository;
    @Autowired OrderDetailRepository orderDetailRepository;
    @Autowired ProductRepository productRepository;

    @GetMapping("/account/profile")
    public Account profile(Authentication auth) {
        return accountRepository.findById(auth.getName()).orElse(null);
    }

    @PutMapping("/account/profile")
    public Account update(@RequestBody Map<String,String> body, Authentication auth) {
        Account a = accountRepository.findById(auth.getName()).orElseThrow();
        if (body.get("fullname") != null) a.setFullname(body.get("fullname"));
        if (body.get("email") != null) a.setEmail(body.get("email"));
        if (body.get("photo") != null) a.setPhoto(body.get("photo"));
        if (body.get("newPassword") != null && !body.get("newPassword").isBlank()) {
            a.setPassword(passwordEncoder.encode(body.get("newPassword")));
        }
        return accountRepository.save(a);
    }

    @PostMapping("/orders")
    public Order createOrder(@RequestBody Map<String,Object> body, Authentication auth) {
        Account acc = accountRepository.findById(auth.getName()).orElseThrow();
        Order o = new Order();
        o.setAccount(acc);
        o.setAddress(String.valueOf(body.get("address")));
        o.setStatus("CHO_XAC_NHAN");
        o.setCreateDate(new Date());
        o = orderRepository.save(o);
        List<Map<String,Object>> items = (List<Map<String,Object>>) body.get("items");
        List<OrderDetail> details = new ArrayList<>();
        for (Map<String,Object> it : items) {
            Integer pid = Integer.valueOf(String.valueOf(it.get("productId")));
            Integer qty = Integer.valueOf(String.valueOf(it.get("quantity")));
            Product p = productRepository.findById(pid).orElseThrow();
            OrderDetail d = new OrderDetail();
            d.setOrder(o); d.setProduct(p); d.setPrice(p.getPrice()); d.setQuantity(qty);
            details.add(orderDetailRepository.save(d));
        }
        o.setOrderDetails(details);
        return o;
    }

    @GetMapping("/orders/my")
    public List<Order> myOrders(Authentication auth) {
        return orderRepository.findByAccountUsernameOrderByCreateDateDesc(auth.getName());
    }
}
