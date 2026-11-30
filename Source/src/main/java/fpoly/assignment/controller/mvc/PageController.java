package fpoly.assignment.controller.mvc;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;

@Controller
public class PageController {
    @GetMapping("/cart") public String cart() { return "cart"; }
    @GetMapping("/order/checkout") public String checkout() { return "checkout"; }
    @GetMapping("/order/my") public String myOrders() { return "my-orders"; }
    @GetMapping("/account/profile") public String profile() { return "profile"; }
    @GetMapping("/admin/products") public String adminProducts() { return "admin/products"; }
    @GetMapping("/admin/orders") public String adminOrders() { return "admin/orders"; }
    @GetMapping("/admin/users") public String adminUsers() { return "admin/users"; }
}
