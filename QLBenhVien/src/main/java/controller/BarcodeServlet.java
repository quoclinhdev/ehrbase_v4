package controller;

import com.google.zxing.BarcodeFormat;
import com.google.zxing.client.j2se.MatrixToImageWriter;
import com.google.zxing.common.BitMatrix;
import com.google.zxing.oned.Code128Writer;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.OutputStream;

@WebServlet("/barcode")  // Đổi thành /barcode để dễ nhớ và tránh trùng
public class BarcodeServlet extends HttpServlet {

    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String maBN = request.getParameter("id");  // Dùng param "id" cho đơn giản
        if (maBN == null || maBN.isEmpty()) {
            response.sendError(400, "Thiếu mã");
            return;
        }

        String text = "BN" + String.format("%06d", Integer.parseInt(maBN));  // BN000001

        try {
            BitMatrix matrix = new Code128Writer().encode(text, BarcodeFormat.CODE_128, 300, 100);
            response.setContentType("image/png");
            OutputStream out = response.getOutputStream();
            MatrixToImageWriter.writeToStream(matrix, "png", out);
            out.close();
        } catch (Exception e) {
            response.sendError(500, "Lỗi tạo barcode");
        }
    }
}