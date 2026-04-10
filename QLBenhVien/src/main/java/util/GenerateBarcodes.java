package util;

import com.google.zxing.BarcodeFormat;
import com.google.zxing.WriterException;
import com.google.zxing.client.j2se.MatrixToImageWriter;
import com.google.zxing.common.BitMatrix;
import com.google.zxing.oned.Code128Writer;

import java.io.File;
import java.io.IOException;

public class GenerateBarcodes {

    private static final String OUTPUT_DIR = "src/main/webapp/resources/data/barcode/";

    public static void main(String[] args) {
        File dir = new File(OUTPUT_DIR);
        if (!dir.exists()) {
            dir.mkdirs();
            System.out.println("Đã tạo thư mục: " + OUTPUT_DIR);
        }

        // Tạo cho 1000 bệnh nhân (tăng nếu cần)
        for (int i = 1; i <= 1000; i++) {
            String maBN = String.format("%06d", i); // 000001, 000002...
            String text = "BN" + maBN;

            try {
                BitMatrix matrix = new Code128Writer().encode(text, BarcodeFormat.CODE_128, 400, 100);
                File file = new File(OUTPUT_DIR + "BN" + maBN + ".png");
                MatrixToImageWriter.writeToFile(matrix, "png", file);
                System.out.println("Đã tạo: BN" + maBN + ".png");
            } catch (WriterException | IOException e) {
                e.printStackTrace();
            }
        }
        System.out.println("Hoàn tất tạo 1000 mã vạch!");
    }
}