package fpoly.assignment.controller.api;

import fpoly.assignment.entity.*;
import fpoly.assignment.repository.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api")
@CrossOrigin("*")
public class ProductApi {
    @Autowired ProductRepository productRepository;
    @Autowired CategoryRepository categoryRepository;

    @GetMapping("/products")
    public List<Product> all(@RequestParam(required=false) String cid, @RequestParam(required=false) String q) {
        if (q != null && !q.isBlank()) return productRepository.findByNameContainingIgnoreCase(q);
        if (cid != null && !cid.isBlank()) return productRepository.findByCategoryId(cid);
        return productRepository.findAll();
    }
    @GetMapping("/products/{id}") public Product one(@PathVariable Integer id){ return productRepository.findById(id).orElse(null); }
    @GetMapping("/categories") public List<Category> categories(){ return categoryRepository.findAll(); }
}
