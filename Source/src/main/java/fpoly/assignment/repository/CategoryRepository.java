package fpoly.assignment.repository;
import org.springframework.data.jpa.repository.JpaRepository;
import fpoly.assignment.entity.*;

public interface CategoryRepository extends JpaRepository<Category, String> {}
