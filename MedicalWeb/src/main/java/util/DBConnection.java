package util;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBConnection {

    private static final String URL = "jdbc:postgresql://localhost:5432/ehrbase";
    private static final String USER = "postgres"; 
    private static final String PASSWORD = "postgres";

    public static Connection getConnection() {
        try {
            Class.forName("org.postgresql.Driver");
            return DriverManager.getConnection(URL, USER, PASSWORD);
        } catch (Exception e) {
            System.out.println("Kết nối thất bại!");
            e.printStackTrace();
            return null;
        }
    }

    // === HÀM MAIN ĐỂ TEST TRỰC TIẾP TRÊN CONSOLE ===
    public static void main(String[] args) {

        Connection conn = getConnection();

        if (conn != null) {
            System.out.println(">>> KẾT NỐI DATABASE THÀNH CÔNG!");
        } else {
            System.out.println(">>> KẾT NỐI DATABASE THẤT BẠI!");
        }
    }
}
