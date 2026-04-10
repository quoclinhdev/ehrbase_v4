<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>

        </div> <footer class="footer-vin">
            <div class="d-flex justify-content-between align-items-center flex-column flex-md-row">
                
                <div class="copyright mb-2 mb-md-0">
                    &copy; 2025 <strong>Vinmec Healthcare System</strong>. 
                    <span class="d-none d-sm-inline">All rights reserved.</span>
                </div>

                <div class="footer-links">
                    <a href="#">Hướng dẫn sử dụng</a>
                    <a href="#">Báo cáo sự cố</a>
                    <span class="version-badge">v2.5.0 (Stable)</span>
                </div>
            </div>
        </footer>

    </div> <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
    
    <script>
        // Tooltip enable (Nếu dùng tooltip bootstrap)
        var tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'))
        var tooltipList = tooltipTriggerList.map(function (tooltipTriggerEl) {
            return new bootstrap.Tooltip(tooltipTriggerEl)
        })
    </script>

    <style>
        .footer-vin {
            background-color: white;
            border-top: 1px solid #e2e8f0; /* Viền xám nhạt tinh tế */
            padding: 20px 30px;
            font-size: 13px;
            color: #64748b; /* Màu text xám hiện đại */
            margin-top: auto; /* Đẩy footer xuống đáy nếu nội dung ngắn */
        }

        .copyright strong {
            color: #0f4c81; /* Xanh Vinmec */
            font-weight: 700;
        }

        .footer-links {
            display: flex;
            align-items: center;
            gap: 20px;
        }

        .footer-links a {
            color: #64748b;
            text-decoration: none;
            transition: 0.3s;
            font-weight: 500;
        }

        .footer-links a:hover {
            color: #cfa05a; /* Hover màu Vàng Gold Vinmec */
        }

        .version-badge {
            background: #f1f5f9;
            padding: 4px 10px;
            border-radius: 4px;
            font-family: monospace;
            color: #0f4c81;
            font-weight: 600;
            border: 1px solid #e2e8f0;
        }
        
        /* Mobile responsive fix */
        @media (max-width: 768px) {
            .footer-vin { padding: 15px 20px; text-align: center; }
            .footer-links { gap: 10px; font-size: 12px; margin-top: 5px; }
        }
    </style>
    
</body>
</html>