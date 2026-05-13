-- [Bài tập] TRA CỨU TOÀN QUỐC - HỢP NHẤT DỮ LIỆU 2 CHI NHÁNH

-- PHẦN 1: KHỞI TẠO CẤU TRÚC BẢNG

DROP TABLE IF EXISTS Records_North;
DROP TABLE IF EXISTS Records_South;

-- Chi nhánh miền Bắc
CREATE TABLE Records_North (
    Record_ID    INT PRIMARY KEY,
    Patient_Name VARCHAR(100),
    Diagnosis    TEXT,
    Record_Date  DATE
);

-- Chi nhánh miền Nam
CREATE TABLE Records_South (
    Record_ID    INT PRIMARY KEY,
    Patient_Name VARCHAR(100),
    Diagnosis    TEXT,
    Record_Date  DATE
);

-- PHẦN 2: CHÈN DỮ LIỆU MẪU
-- (Bao gồm trường hợp trùng Record_ID để kiểm thử xung đột)

INSERT INTO Records_North VALUES
    (1, 'Nguyen Van A', 'Flu',        '2026-04-28'),
    (2, 'Tran Thi B',   'Hypertension','2026-03-15'),
    (3, 'Le Van C',     'Diabetes',   '2026-02-10');

INSERT INTO Records_South VALUES
    (1, 'Le Thi B',     'Cold',       '2026-04-28'),
    (4, 'Pham Van D',   'Asthma',     '2026-04-01'),
    (5, 'Hoang Thi E',  'Migraine',   '2026-03-20');

-- Lưu ý: Record_ID = 1 tồn tại ở CẢ HAI chi nhánh (trường hợp xung đột)

-- PHẦN 3: XÂY DỰNG VIEW TỔNG HỢP TOÀN QUỐC
-- Dùng UNION ALL + cột ảo Branch_Name để định danh chi nhánh

DROP VIEW IF EXISTS National_Record_View;

CREATE VIEW National_Record_View AS
SELECT
    Record_ID,
    Patient_Name,
    Diagnosis,
    Record_Date,
    'North' AS Branch_Name
FROM Records_North

UNION ALL

SELECT
    Record_ID,
    Patient_Name,
    Diagnosis,
    Record_Date,
    'South' AS Branch_Name
FROM Records_South;

-- PHẦN 4: KIỂM THỬ VIEW

-- 4A: Xem toàn bộ bệnh án từ cả hai miền
SELECT * FROM National_Record_View
ORDER BY Record_Date DESC;

-- 4B: Lọc theo chi nhánh cụ thể
SELECT * FROM National_Record_View WHERE Branch_Name = 'North';
SELECT * FROM National_Record_View WHERE Branch_Name = 'South';

-- 4C: Tìm kiếm bệnh nhân theo tên trên toàn quốc
SELECT * FROM National_Record_View
WHERE Patient_Name LIKE '%Nguyen%';

-- PHẦN 5: KIỂM TRA XUNG ĐỘT - TRÙNG Record_ID Ở 2 CHI NHÁNH

-- Tìm các Record_ID xuất hiện ở cả hai chi nhánh
SELECT
    Record_ID,
    COUNT(*) AS So_Lan_Xuat_Hien,
    GROUP_CONCAT(Branch_Name ORDER BY Branch_Name) AS Chi_Nhanh
FROM National_Record_View
GROUP BY Record_ID
HAVING COUNT(*) > 1;

-- Xem chi tiết các bản ghi bị trùng ID
SELECT * FROM National_Record_View
WHERE Record_ID IN (
    SELECT Record_ID
    FROM National_Record_View
    GROUP BY Record_ID
    HAVING COUNT(*) > 1
)
ORDER BY Record_ID, Branch_Name;

-- PHẦN 6: TỔNG HỢP BÁO CÁO - NHẬN XÉT KỸ THUẬT

/*
  KẾT QUẢ:
  National_Record_View trả về toàn bộ 5 bản ghi (3 North + 2 South),
  bao gồm cả 2 bản ghi có Record_ID = 1 từ hai chi nhánh khác nhau.

  PHÂN TÍCH XUNG ĐỘT Record_ID = 1:
  +----------+-------------+-----------+------------+-------------+
  | Record_ID| Patient_Name| Diagnosis | Record_Date| Branch_Name |
  +----------+-------------+-----------+------------+-------------+
  |    1     | Nguyen Van A|    Flu    | 2026-04-28 |    North    |
  |    1     | Le Thi B    |    Cold   | 2026-04-28 |    South    |
  +----------+-------------+-----------+------------+-------------+

  => KHÔNG mất dữ liệu: UNION ALL giữ lại TẤT CẢ bản ghi, kể cả
     trùng ID. Cột ảo Branch_Name giúp phân biệt nguồn gốc rõ ràng.

  NHẬN XÉT:
  1. UNION ALL vs UNION: UNION ALL giữ nguyên toàn bộ dữ liệu (kể cả
     trùng lặp), phù hợp bài toán này. UNION sẽ loại bỏ dòng trùng
     hoàn to