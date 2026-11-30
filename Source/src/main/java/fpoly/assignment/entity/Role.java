package fpoly.assignment.entity;
import jakarta.persistence.*;
import lombok.Data;

@Data
@Entity
@Table(name = "Roles")
public class Role {
    @Id
    @Column(name = "Id")
    private String id;
    @Column(name = "Name")
    private String name;
}
