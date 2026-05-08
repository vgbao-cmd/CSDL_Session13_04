/*
Phần A: Phân tích kỹ thuật
1. Cần tạo bao nhiêu Trigger?

Cần tạo 2 Trigger:

Trigger	Sự kiện
BEFORE INSERT	Kiểm tra khi thêm lịch mới
BEFORE UPDATE	Kiểm tra khi dời lịch cũ
2. Vì sao dùng BEFORE?

Dùng BEFORE vì:

Cần chặn dữ liệu sai trước khi ghi xuống bảng
Nếu phát hiện trùng lịch → dùng SIGNAL báo lỗi ngay
3. Điều kiện kiểm tra trùng lịch
Điều kiện cơ bản

Một lịch bị xem là trùng khi:

doctor_id giống nhau
AND appointment_date giống nhau
*/
-- Mệnh đề WHERE hoàn chỉnh
WHERE doctor_id = NEW.doctor_id
AND appointment_date = NEW.appointment_date
AND status <> 'Cancelled'
-- Trigger UPDATE
WHERE doctor_id = NEW.doctor_id
AND appointment_date = NEW.appointment_date
AND status <> 'Cancelled'
AND appointment_id <> OLD.appointment_id
-- Phần B: Triển khai mã nguồn
-- 1. Trigger chống trùng khi INSERT
DELIMITER $$

CREATE TRIGGER trg_PreventDoctorDoubleBooking_Insert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN

    DECLARE v_count INT;

    SELECT COUNT(*)
    INTO v_count
    FROM Appointments
    WHERE doctor_id = NEW.doctor_id
      AND appointment_date = NEW.appointment_date
      AND status <> 'Cancelled';

    IF v_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Bac si da co lich hen vao khung gio nay';
    END IF;

END $$

DELIMITER ;
-- Trigger chống trùng khi UPDATE
DELIMITER $$

CREATE TRIGGER trg_PreventDoctorDoubleBooking_Update
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN

    DECLARE v_count INT;

    SELECT COUNT(*)
    INTO v_count
    FROM Appointments
    WHERE doctor_id = NEW.doctor_id
      AND appointment_date = NEW.appointment_date
      AND status <> 'Cancelled'
      AND appointment_id <> OLD.appointment_id;

    IF v_count > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Bac si da co lich hen vao khung gio nay';
    END IF;

END $$

DELIMITER ;
-- Phần C: Kiểm thử nghiệm thu
-- 1. Khung giờ trống → Thành công
INSERT INTO Appointments(
    appointment_id,
    patient_id,
    doctor_id,
    appointment_date,
    status
)
VALUES(
    107,
    2,
    101,
    '2026-06-11 09:00:00',
    'Pending'
);