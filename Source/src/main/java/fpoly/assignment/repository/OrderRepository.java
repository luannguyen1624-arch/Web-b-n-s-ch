package fpoly.assignment.repository;
import org.springframework.data.jpa.repository.JpaRepository;
import fpoly.assignment.entity.*;
import java.util.List;

public interface OrderRepository extends JpaRepository<Order, Long> {
    List<Order> findByAccountUsernameOrderByCreateDateDesc(String username);
}
