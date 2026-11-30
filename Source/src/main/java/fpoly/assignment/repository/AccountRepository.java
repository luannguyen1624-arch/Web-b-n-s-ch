package fpoly.assignment.repository;
import org.springframework.data.jpa.repository.JpaRepository;
import fpoly.assignment.entity.*;
import java.util.List;

public interface AccountRepository extends JpaRepository<Account, String> {}
