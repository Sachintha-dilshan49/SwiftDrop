package lk.swiftdrop.auth.oauth;

import java.util.Optional;
import lk.swiftdrop.auth.account.AccountStatus;
import lk.swiftdrop.auth.account.UserEntity;
import lk.swiftdrop.auth.account.UserRepository;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.transaction.annotation.Transactional;

/**
 * Accounts for the sign-in page of the authorization server: email or mobile number, same as the app.
 * The principal name is the user id, so it becomes the access token subject like the app's own tokens.
 * Google-only accounts (no password) and disabled accounts cannot sign in here.
 */
public class SwiftDropUserDetailsService implements UserDetailsService {

    private final UserRepository userRepository;

    public SwiftDropUserDetailsService(UserRepository userRepository) {
        this.userRepository = userRepository;
    }

    @Override
    @Transactional(readOnly = true)
    public UserDetails loadUserByUsername(String emailOrMobile) {
        String identifier = emailOrMobile == null ? "" : emailOrMobile.trim();
        UserEntity user = userRepository.findByEmailIgnoreCase(identifier)
                .or(() -> isPhone(identifier)
                        ? userRepository.findByMobileNumber(identifier.replaceAll("[\\s().-]", ""))
                        : Optional.empty())
                .filter(candidate -> candidate.getPasswordHash() != null)
                .orElseThrow(() -> new UsernameNotFoundException("Unknown account"));
        return User.withUsername(user.getId().toString())
                .password(user.getPasswordHash())
                .disabled(user.getAccountStatus() != AccountStatus.ACTIVE)
                .authorities(user.getRoles().stream()
                        .map(role -> new SimpleGrantedAuthority("ROLE_" + role.getName().name()))
                        .toList())
                .build();
    }

    private static boolean isPhone(String identifier) {
        return identifier.matches("[+0-9\\s().-]+") && identifier.chars().anyMatch(Character::isDigit);
    }
}
