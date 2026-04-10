package controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import util.DBConnection;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;

@WebServlet("/HenKhamServlet")
public class HenKhamServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        if ("tao".equals(action)) {
            taoPhieuHen(request, response);
        }
    }

    private void taoPhieuHen(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;

        try {
            conn = DBConnection.getConnection();
            String sql = "INSERT INTO ext.hen_kham (" +
                    "ma_benh_nhan, ngay_hen, thoi_gian_hen, ma_khoa, ma_bac_si, " +
                    "muc_dich_kham, nhom_benh_nhan, bao_nhac, hinh_thuc) " +
                    "VALUES (?, ?::date, ?::time, ?, ?, ?, ?, ?, ?) " +
                    "RETURNING ma_cuoc_hen";

            ps = conn.prepareStatement(sql);

            ps.setInt(1, Integer.parseInt(request.getParameter("maBenhNhan")));
            ps.setString(2, request.getParameter("ngayHen"));
            ps.setString(3, request.getParameter("thoiGianHen"));

            // ma_khoa và ma_bac_si (có thể null)
            String maKhoa = request.getParameter("maKhoa");
            if (maKhoa == null || maKhoa.isEmpty()) {
                ps.setNull(4, Types.INTEGER);
            } else {
                ps.setInt(4, Integer.parseInt(maKhoa));
            }

            String maBacSi = request.getParameter("maBacSi");
            if (maBacSi == null || maBacSi.isEmpty()) {
                ps.setNull(5, Types.INTEGER);
            } else {
                ps.setInt(5, Integer.parseInt(maBacSi));
            }

            ps.setString(6, request.getParameter("mucDichKham"));
            ps.setString(7, request.getParameter("nhomBenhNhan")); // có thể null

            // bao_nhac
            String baoNhac = request.getParameter("baoNhac");
            ps.setBoolean(8, "true".equalsIgnoreCase(baoNhac) || "on".equals(baoNhac));

            ps.setString(9, request.getParameter("hinhThuc")); // Nội trú/Ngoại trú


            rs = ps.executeQuery();
            if (rs.next()) {
                int maCuocHen = rs.getInt(1);
                request.getSession().setAttribute("success", "Tạo phiếu hẹn thành công! Mã hẹn: " + maCuocHen);

                // Chuyển đến trang in phiếu
                response.sendRedirect("in_phieu_hen.jsp?maHen=" + maCuocHen);
            } else {
                request.getSession().setAttribute("error", "Tạo phiếu hẹn thất bại!");
                response.sendRedirect("BenhNhanServlet");
            }
        } catch (SQLException e) {
            e.printStackTrace();
            request.getSession().setAttribute("error", "Lỗi CSDL: " + e.getMessage());
            response.sendRedirect("BenhNhanServlet");
        } catch (Exception e) {
            e.printStackTrace();
            request.getSession().setAttribute("error", "Lỗi hệ thống: " + e.getMessage());
            response.sendRedirect("BenhNhanServlet");
        } finally {
            try { if (rs != null) rs.close(); } catch (Exception ignored) {}
            try { if (ps != null) ps.close(); } catch (Exception ignored) {}
            try { if (conn != null) conn.close(); } catch (Exception ignored) {}
        }
    }
}