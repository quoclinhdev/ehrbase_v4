package dao;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class DBConnection {

    private static final String URL = "jdbc:postgresql://localhost:5432/ehrbase?currentSchema=ext";
    private static final String USER = "ehrbase";
    private static final String PASSWORD = "ehrbase";

    static {
        try {
            Class.forName("org.postgresql.Driver");
            System.out.println("PostgreSQL Driver loaded successfully.");
        } catch (ClassNotFoundException e) {
            e.printStackTrace();
        }
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }

    public static void main(String[] args) {
        // Chú ý dùng double quotes để chắc chắn tên bảng đúng với PostgreSQL
        String sql = "SELECT * FROM \"ext\".\"tai_khoan\"";

        try (Connection conn = getConnection();
             Statement stmt = conn.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {

            System.out.println("Danh sách tai_khoan:");
            System.out.println("id_tai_khoan | ten_dang_nhap | mat_khau | trang_thai | ma_nhan_vien | ma_nhom");
            System.out.println("---------------------------------------------------------------");

            while (rs.next()) {
                int id = rs.getInt("id_tai_khoan");
                String username = rs.getString("ten_dang_nhap");
                String password = rs.getString("mat_khau");
                int status = rs.getInt("trang_thai");
                int empId = rs.getInt("ma_nhan_vien");
                int groupId = rs.getInt("ma_nhom");

                System.out.printf("%d | %s | %s | %d | %d | %d%n",
                        id, username, password, status, empId, groupId);
            }

        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}
