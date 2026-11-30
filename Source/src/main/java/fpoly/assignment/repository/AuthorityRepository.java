package fpoly.assignment.repository;
import org.springframework.data.jpa.repository.JpaRepository;
import fpoly.assignment.entity.*;
import java.util.List;

public interface AuthorityRepository extends JpaRepository<Authority, Integer> {
    List<Authority> findByAccountUsername(String username);
}
