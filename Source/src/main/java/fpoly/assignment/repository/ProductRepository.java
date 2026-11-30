package fpoly.assignment.repository;
import org.springframework.data.jpa.repository.JpaRepository;
import fpoly.assignment.entity.*;
import java.util.List;

public interface ProductRepository extends JpaRepository<Product, Integer> {
    List<Product> findByCategoryId(String categoryId);
    List<Product> findByNameContainingIgnoreCase(String name);
}
