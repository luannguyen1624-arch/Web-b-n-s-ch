package fpoly.assignment.controller.mvc;

import fpoly.assignment.repository.CategoryRepository;
import fpoly.assignment.repository.ProductRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;

@Controller
public class HomeController {
    @Autowired ProductRepository productRepository;
    @Autowired CategoryRepository categoryRepository;

    @GetMapping({"/", "/home"})
    public String home(@RequestParam(required = false) String cid,
                       @RequestParam(required = false) String q, Model model) {
        if (q != null && !q.isBlank()) model.addAttribute("products", productRepository.findByNameContainingIgnoreCase(q));
        else if (cid != null && !cid.isBlank()) model.addAttribute("products", productRepository.findByCategoryId(cid));
        else model.addAttribute("products", productRepository.findAll());
        model.addAttribute("categories", categoryRepository.findAll());
        model.addAttribute("cid", cid); model.addAttribute("q", q);
        return "home";
    }

    @GetMapping("/product/{id}")
    public String detail(@PathVariable Integer id, Model model) {
        model.addAttribute("product", productRepository.findById(id).orElse(null));
        return "product-detail";
    }

    @GetMapping("/login")
    public String login() { return "login"; }
}
