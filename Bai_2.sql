DROP DATABASE IF EXISTS DB_Bai2_ChuyenGiuong;
CREATE DATABASE DB_Bai2_ChuyenGiuong;
USE DB_Bai2_ChuyenGiuong;

-- 1. Tạo bảng
CREATE TABLE Beds (
    bed_id INT PRIMARY KEY,
    patient_id INT NULL
);

-- 2. Dữ liệu mẫu
INSERT INTO Beds 
VALUES (101, 1), (102, NULL);

-- 3. Procedure chuẩn
DELIMITER //

CREATE PROCEDURE TransferBed(
    IN p_patient_id INT, 
    IN p_new_bed_id INT
)
BEGIN
    DECLARE v_old_bed_id INT;
    DECLARE v_new_bed_status INT;

    -- BƯỚC 1: Tìm xem bệnh nhân đang nằm ở giường nào (Lấy khóa chính giường cũ)
    SELECT bed_id INTO v_old_bed_id 
    FROM Beds 
    WHERE patient_id = p_patient_id 
    LIMIT 1;

    -- BƯỚC 2: Kiểm tra giường mới có trống không
    SELECT COUNT(*) INTO v_new_bed_status 
    FROM Beds 
    WHERE bed_id = p_new_bed_id AND patient_id IS NULL;

    -- BẮT ĐẦU GIAO DỊCH
    START TRANSACTION;

    -- Thao tác 1: Trả giường cũ bằng Khóa Chính (Không bao giờ lỗi Safe Update)
    IF v_old_bed_id IS NOT NULL THEN
        UPDATE Beds SET patient_id = NULL WHERE bed_id = v_old_bed_id;
    END IF;

    -- Thao tác 2: Nhận giường mới bằng Khóa Chính
    UPDATE Beds SET patient_id = p_patient_id WHERE bed_id = p_new_bed_id;

    -- KIỂM TRA ĐIỀU KIỆN
    IF v_new_bed_status = 1 AND v_old_bed_id IS NOT NULL THEN
        COMMIT;
        SELECT 'Chuyển giường thành công!' AS Message;
    ELSE
        ROLLBACK;
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Lỗi: Giường mới đã có người hoặc bệnh nhân không có giường cũ!';
    END IF;
END //

DELIMITER ;

-- 4. TEST:
CALL TransferBed(1, 102);
SELECT * FROM Beds;