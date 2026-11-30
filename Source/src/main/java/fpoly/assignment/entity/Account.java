package fpoly.assignment.entity;
import com.fasterxml.jackson.annotation.JsonIgnore;
import jakarta.persistence.*;
import lombok.Data;
import java.util.List;

@Data
@Entity
@Table(name = "Accounts")
public class Account {
    @Id
    @Column(name = "Username")
    private String username;
    @JsonIgnore
    @Column(name = "Password")
    private String password;
    @Column(name = "Fullname")
    private String fullname;
    @Column(name = "Email")
    private String email;
    @Column(name = "Photo")
    private String photo;
    @Column(name = "Activated")
    private Boolean activated = true;
    @Column(name = "Admin")
    private Boolean admin = false;

    @JsonIgnore
    @OneToMany(mappedBy = "account", fetch = FetchType.EAGER)
    private List<Authority> authorities;
}
