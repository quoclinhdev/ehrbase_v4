import java.security.MessageDigest;

public class SHA256HashGenerator {
    public static void main(String[] args) throws Exception {
        String password = "Abc@1234";
        MessageDigest md = MessageDigest.getInstance("SHA-256");
        byte[] hashBytes = md.digest(password.getBytes("UTF-8"));
        StringBuilder sb = new StringBuilder();
        for(byte b : hashBytes) sb.append(String.format("%02x", b));
        System.out.println(sb.toString());
    }
}
