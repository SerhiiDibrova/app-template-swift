package iOS.Source.Mappers;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.regex.Pattern;
import java.security.SecureRandom;
import java.nio.charset.StandardCharsets;

public class FillEntity {

    private static final Pattern EMAIL_PATTERN = Pattern.compile("^[A-Z0-9._%+-]+@[A-Z0-9.-]+\\.[A-Z]{2,}$", Pattern.CASE_INSENSITIVE);

    public static UserUI MapDomainToUI(UserDomain domain) {
        if (domain == null) {
            return null;
        }
        UserUI ui = new UserUI();
        ui.setId(domain.getId());
        ui.setUserName(safeString(domain.getUserName()));
        ui.setFullName(safeString(domain.getFullName()));
        ui.setEmail(domain.getEmail());
        ui.setPassword(""); // mask
        ui.setRoleName(safeString(domain.getRoleName()));
        ui.setActive(domain.isActive());
        ui.setCreatedDate(domain.getCreatedDate());
        ui.setLastLogin(domain.getLastLogin());
        return ui;
    }

    public static UserDomain MapUIToDomain(UserUI ui) {
        if (ui == null) {
            return null;
        }
        UserDomain domain = new UserDomain();
        domain.setId(ui.getId());
        domain.setUserName(safeString(ui.getUserName()));
        domain.setFullName(safeString(ui.getFullName()));

        String emailInput = ui.getEmail();
        if (emailInput != null) {
            String emailTrim = emailInput.trim();
            if (isValidEmail(emailTrim)) {
                domain.setEmail(emailTrim);
            }
        }

        String uiPassword = ui.getPassword();
        if (uiPassword != null) {
            String trimmed = uiPassword.trim();
            if (!trimmed.isEmpty()) {
                domain.setPasswordHash(hashPassword(trimmed));
            }
        }

        domain.setRoleName(safeString(ui.getRoleName()));
        domain.setActive(ui.isActive());
        return domain;
    }

    public static List<UserUI> MapDomainListToUI(List<UserDomain> domains) {
        List<UserUI> result = new ArrayList<>();
        if (domains == null) return result;
        for (UserDomain d : domains) {
            if (d == null) continue;
            UserUI ui = MapDomainToUI(d);
            if (ui != null) result.add(ui);
        }
        return result;
    }

    private static String safeString(String s) {
        return s == null ? null : s.trim();
    }

    private static boolean isValidEmail(String email) {
        if (email == null) return false;
        return EMAIL_PATTERN.matcher(email).matches();
    }

    private static String hashPassword(String password) {
        if (password == null) return null;
        try {
            SecureRandom random = new SecureRandom();
            byte[] salt = new byte[16];
            random.nextBytes(salt);
            java.security.MessageDigest md = java.security.MessageDigest.getInstance("SHA-256");
            md.update(salt);
            md.update(password.getBytes(StandardCharsets.UTF_8));
            byte[] digest = md.digest();
            return bytesToHex(salt) + "$" + bytesToHex(digest);
        } catch (Exception e) {
            return null;
        }
    }

    private static String bytesToHex(byte[] bytes) {
        StringBuilder sb = new StringBuilder();
        for (byte b : bytes) {
            sb.append(String.format("%02x", b));
        }
        return sb.toString();
    }

    public static class UserDomain {
        private Long id;
        private String userName;
        private String fullName;
        private String email;
        private String passwordHash;
        private String roleName;
        private boolean active;
        private Date createdDate;
        private Date lastLogin;

        public Long getId() { return id; }
        public void setId(Long id) { this.id = id; }

        public String getUserName() { return userName; }
        public void setUserName(String userName) { this.userName = userName; }

        public String getFullName() { return fullName; }
        public void setFullName(String fullName) { this.fullName = fullName; }

        public String getEmail() { return email; }
        public void setEmail(String email) { this.email = email; }

        public String getPasswordHash() { return passwordHash; }
        public void setPasswordHash(String passwordHash) { this.passwordHash = passwordHash; }

        public String getRoleName() { return roleName; }
        public void setRoleName(String roleName) { this.roleName = roleName; }

        public boolean isActive() { return active; }
        public void setActive(boolean active) { this.active = active; }

        public Date getCreatedDate() { return createdDate; }
        public void setCreatedDate(Date createdDate) { this.createdDate = createdDate; }

        public Date getLastLogin() { return lastLogin; }
        public void setLastLogin(Date lastLogin) { this.lastLogin = lastLogin; }
    }

    public static class UserUI {
        private Long id;
        private String userName;
        private String fullName;
        private String email;
        private String password;
        private String roleName;
        private boolean active;
        private Date createdDate;
        private Date lastLogin;

        public Long getId() { return id; }
        public void setId(Long id) { this.id = id; }

        public String getUserName() { return userName; }
        public void setUserName(String userName) { this.userName = userName; }

        public String getFullName() { return fullName; }
        public void setFullName(String fullName) { this.fullName = fullName; }

        public String getEmail() { return email; }
        public void setEmail(String email) { this.email = email; }

        public String getPassword() { return password; }
        public void setPassword(String password) { this.password = password; }

        public String getRoleName() { return roleName; }
        public void setRoleName(String roleName) { this.roleName = roleName; }

        public boolean isActive() { return active; }
        public void setActive(boolean active) { this.active = active; }

        public Date getCreatedDate() { return createdDate; }
        public void setCreatedDate(Date createdDate) { this.createdDate = createdDate; }

        public Date getLastLogin() { return lastLogin; }
        public void setLastLogin(Date lastLogin) { this.lastLogin = lastLogin; }
    }
}