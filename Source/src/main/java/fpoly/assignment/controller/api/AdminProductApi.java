package fpoly.assignment.controller.api;

import fpoly.assignment.entity.*;
import fpoly.assignment.repository.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import java.util.*;

@RestController
@RequestMapping("/api/admin/products")
public class AdminProductApi {
    @Autowired ProductRepository productRepository;
    @Autowired CategoryRepository categoryRepository;

    @GetMapping public List<Product> all(){ return productRepository.findAll(); }
    @GetMapping("/{id}") public Product one(@PathVariable Integer id){ return productRepository.findById(id).orElse(null); }
    @PostMapping public Product create(@RequestBody Product p){ p.setId(null); if(p.getCategory()!=null && p.getCategory().getId()!=null) p.setCategory(categoryRepository.findById(p.getCategory().getId()).orElse(null)); return productRepository.save(p); }
    @PutMapping("/{id}") public Product update(@PathVariable Integer id, @RequestBody Product p){ p.setId(id); if(p.getCategory()!=null && p.getCategory().getId()!=null) p.setCategory(categoryRepository.findById(p.getCategory().getId()).orElse(null)); return productRepository.save(p); }
    @DeleteMapping("/{id}") public void delete(@PathVariable Integer id){ productRepository.deleteById(id); }
}
