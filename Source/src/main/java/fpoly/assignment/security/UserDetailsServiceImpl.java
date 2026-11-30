package fpoly.assignment.security;

import fpoly.assignment.entity.Account;
import fpoly.assignment.repository.AccountRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.*;
import org.springframework.stereotype.Service;

import java.util.stream.Collectors;

@Service
public class UserDetailsServiceImpl implements UserDetailsService {
    @Autowired
    AccountRepository accountRepository;

    @Override
    public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException {
        Account acc = accountRepository.findById(username)
                .orElseThrow(() -> new UsernameNotFoundException("User not found"));
        var authorities = acc.getAuthorities().stream()
                .map(a -> new SimpleGrantedAuthority("ROLE_" + a.getRole().getId()))
                .collect(Collectors.toList());
        return User.withUsername(acc.getUsername())
                .password(acc.getPassword())
                .authorities(authorities)
                .disabled(!Boolean.TRUE.equals(acc.getActivated()))
                .build();
    }
}
