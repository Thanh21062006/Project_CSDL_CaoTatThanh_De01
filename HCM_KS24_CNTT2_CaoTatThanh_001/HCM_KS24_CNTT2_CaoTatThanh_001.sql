-- PHẦN 1: THIẾT KẾ CSDL & CHÈN DỮ LIỆU
DROP DATABASE IF EXISTS LogisticsDB;
CREATE DATABASE LogisticsDB;
USE LogisticsDB;

CREATE TABLE Shippers (
    ShipperID INT PRIMARY KEY,
    FullName VARCHAR(100) NOT NULL,
    PhoneNumber VARCHAR(15),
    LicenseType VARCHAR(10) NOT NULL,
    Rating DECIMAL(2,1) CHECK (Rating BETWEEN 0 AND 5) DEFAULT 5
);

CREATE TABLE Vehicle_Details (
    VehicleID INT PRIMARY KEY,
    ShipperID INT,
    LicensePlate VARCHAR(20),
    VehicleType VARCHAR(50) ,
    MaxLoad INT check(MaxLoad > 0),
    CONSTRAINT fk_Vehicle_Details_ShipperID FOREIGN KEY (ShipperID) REFERENCES Shippers(ShipperID)
);

CREATE TABLE Shipments (
    ShipmentID INT PRIMARY KEY,
    ProductName VARCHAR(200),
    ActualWeight DECIMAL(6,2) CHECK (ActualWeight > 0),
    GoodsValue BIGINT,
    ShipmentStatus VARCHAR(50)
);

CREATE TABLE Delivery_Orders (
    OrderID INT PRIMARY KEY,
    ShipmentID INT,
    ShipperID INT,
    DispatchTime DATETIME DEFAULT CURRENT_TIMESTAMP,
    ShippingFee BIGINT,
    OrderStatus VARCHAR(50),
    CONSTRAINT fk_Delivery_Orders_ShipmentID FOREIGN KEY (ShipmentID) REFERENCES Shipments(ShipmentID),
    CONSTRAINT fk_Delivery_Orders_ShipperID FOREIGN KEY (ShipperID) REFERENCES Shippers(ShipperID)
);

CREATE TABLE Delivery_Log (
    LogID INT PRIMARY KEY,
    OrderID INT,
    CurrentLocation VARCHAR(200),
    LogTime DATETIME,
    Note VARCHAR(200),
    CONSTRAINT fk_Delivery_Log_OrderID FOREIGN KEY (OrderID) REFERENCES Delivery_Orders(OrderID)
);

INSERT INTO Shippers VALUES
(1, 'Nguyen Van An', '0901234567', 'C', 4.8),
(2, 'Tran Thi Binh', '0912345678', 'A2', 5.0),
(3, 'Le Hoang Nam', '0983456789', 'FC', 4.2),
(4, 'Pham Minh Duc', '0354567890', 'B2', 4.9),
(5, 'Hoang Quoc Viet', '0775678901', 'C', 4.7);

INSERT INTO Vehicle_Details VALUES
(101, 1, '29C-123.45', 'Truck', 3500),
(102, 2, '59A-888.88', 'Motorbike', 500),
(103, 3, '15R-999.99', 'Container', 32000),
(104, 4, '30F-111.22', 'Truck', 1500),
(105, 5, '43C-444.55', 'Truck', 5000);

INSERT INTO Shipments VALUES
(5001, 'Smart TV Samsung 55 inch', 25.5, 15000000, 'In Transit'),
(5002, 'Laptop Dell XPS', 2.0, 35000000, 'Delivered'),
(5003, 'Industrial Air Compressor', 450.0, 120000000, 'In Transit'),
(5004, 'Imported Cosmetic Boxes', 15.0, 2500000, 'Returned'),
(5005, 'LG Inverter Washing Machine', 70.0, 9500000, 'In Transit');

INSERT INTO Delivery_Orders VALUES
(9001, 5001, 1, '2024-05-20 08:00:00', 200000, 'Processing'),
(9002, 5002, 2, '2024-05-20 09:30:00', 350000, 'Finished'),
(9003, 5003, 3, '2024-05-20 10:15:00', 250000, 'Processing'),
(9004, 5004, 5, '2024-05-21 07:00:00', 150000, 'Finished'),
(9005, 5005, 4, '2024-05-21 08:45:00', 250000, 'Pending');

INSERT INTO Delivery_Log VALUES
(1, 9001, 'Kho tổng (Hà Nội)', '2021-05-15 08:15:00', 'Rời kho'),
(2, 9001, 'Trạm thu phí Phủ Lý', '2021-05-17 10:00:00', 'Đang giao'),
(3, 9002, 'Quận 1, TP.HCM', '2024-05-19 10:30:00', 'Đã đến điểm đích'),
(4, 9003, 'Cảng Hải Phòng', '2024-05-20 11:00:00', 'Rời kho'),
(5, 9004, 'Kho hoàn hàng (Đà Nẵng)', '2024-05-21 14:00:00', 'Đã nhập kho trả hàng');

--  1. Viết câu lệnh tăng phí vận chuyển thêm 10% cho tất cả các phiếu điều phối có trạng thái 'Finished' và có trọng lượng hàng hóa lớn hơn 100kg.
UPDATE Delivery_Orders d
SET d.ShippingFee = d.ShippingFee * 1.1
WHERE d.OrderStatus = 'Finished'
  AND d.ShipmentID IN (
      SELECT s.ShipmentID
      FROM Shipments s
      WHERE s.ActualWeight > 100
  );
    
--   2. Viết câu lệnh xóa các bản ghi trong nhật ký di chuyển (Delivery_Log) có thời điểm ghi nhận trước ngày 17/05/2024.
DELETE FROM Delivery_Log
WHERE LogTime < '2024-05-17';

-- PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN (15 ĐIỂM)
-- Câu 1 (5đ): Liệt kê danh sách các phương tiện Biển số xe, Loại xe, Trọng tải tối đa có trọng tải trên 5.000kg hoặc thuộc loại xe 'Container' nhưng có trọng tải dưới 2.000kg.
SELECT LicensePlate, VehicleType, MaxLoad FROM vehicle_details
WHERE MaxLoad > 5000 OR (VehicleType = 'Container' AND MaxLoad < 2000);


-- Câu 2 (5đ): Lấy Họ tên, Số điện thoại của tài xế có Điểm đánh giá từ 4.5 đến 5.0 và Số điện thoại bắt đầu bằng '090'.
SELECT FullName, PhoneNumber FROM Shippers
WHERE (Rating BETWEEN 4.5 AND 5) AND PhoneNumber LIKE '090%';

-- Câu 3 (5đ): Viết truy vấn để hiển thị danh sách các vận đơn ở trang thứ 2(giả sử mỗi trang có 2 đơn), với điều kiện danh sách gốc được sắp xếp giảm dần theo Giá trị hàng hóa..
SELECT * FROM shipments
ORDER BY GoodsValue DESC
LIMIT 2 OFFSET 2;

-- PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO (20 ĐIỂM)
-- Câu 1 (6đ): Viết lệnh hiển thị thông tin đơn hàng gồm: Họ tên tài xế, Mã vận đơn, Tên hàng hóa, Phí vận chuyển và Ngày điều phối.
SELECT 
    sp.FullName,
    s.ShipmentID,
    s.ProductName,
    d.ShippingFee,
    d.DispatchTime
FROM Delivery_Orders d
JOIN Shipments s ON d.ShipmentID = s.ShipmentID
JOIN Shippers sp ON d.ShipperID = sp.ShipperID;

-- Câu 2 (7đ): Tính tổng Phí vận chuyển của mỗi tài xế. Chỉ lấy các tài xế có tổng Phí vận chuyển lớn hơn 3.000.000 VNĐ
SELECT 
    d.ShipperID,
    s.FullName,
    SUM(d.ShippingFee) AS TotalFee
FROM Delivery_Orders d
JOIN Shippers s ON d.ShipperID = s.ShipperID
GROUP BY d.ShipperID, s.FullName
HAVING TotalFee > 3000000;

-- Câu 3 (7đ): Tìm thông tin những tài xế có trung bình Điểm đánh giá cao nhất.
SELECT *
FROM Shippers
WHERE Rating = (
    SELECT MAX(Rating) FROM Shippers
);

-- PHẦN 4: INDEX VÀ VIEW (10 ĐIỂM)
-- Câu 1 (5đ): Tạo một Composite Index tên idx_shipment_status_value trên bảng Shipments gồm hai cột: Trạng thái và Giá trị hàng hóa.
CREATE INDEX idx_shipment_status_value ON Shipments(ShipmentStatus, GoodsValue);

-- Câu 2 (5đ): Tạo một View tên vw_driver_performance hiển thị: Họ tên tài xế, Tổng số chuyến hàng đã nhận và Tổng doanh thu phí vận chuyển (không tính các đơn bị 'Cancelled').
CREATE VIEW vw_driver_performance AS
SELECT 
    s.FullName,
    COUNT(d.OrderID) AS TotalOrders,
    SUM(d.ShippingFee) AS TotalRevenue
FROM Shippers s
LEFT JOIN Delivery_Orders d 
    ON s.ShipperID = d.ShipperID
    AND d.OrderStatus <> 'Cancelled'
GROUP BY s.ShipperID, s.FullName;

-- PHẦN 5: TRIGGER (10 ĐIỂM)
-- Câu 1 (5đ): Viết Trigger trg_after_delivery_finish. Khi Trạng thái phiếu được cập nhật  sang 'Finished', tự động ghi một dòng vào Delivery_Log với ghi chú: 'Delivery Completed Successfully', Vị trí hiện tại: ghi là 'Tại điểm đích' và Thời điểm ghi nhận: Thời gian hiện tại.
DELIMITER $$

CREATE TRIGGER trg_after_delivery_finish
AFTER UPDATE ON Delivery_Orders
FOR EACH ROW
BEGIN
    IF NEW.OrderStatus = 'Finished' AND OLD.OrderStatus <> 'Finished' THEN
        INSERT INTO Delivery_Log (
            LogID, OrderID, CurrentLocation, LogTime, Note
        )
        VALUES (
            FLOOR(RAND()*100000),
            NEW.OrderID,
            'Tại điểm đích',
            NOW(),
            'Delivery Completed Successfully'
        );
    END IF;
END $$

DELIMITER ;


-- Câu 2 (5đ): Viết Trigger trg_update_driver_rating. Mỗi khi một phiếu điều phối mới được thêm vào với trạng thái 'Finished', tự động cộng 0.1 điểm vào rating của tài xế đó (tối đa không quá 5.0).
DELIMITER $$

CREATE TRIGGER trg_update_driver_rating
AFTER INSERT ON Delivery_Orders
FOR EACH ROW
BEGIN
    IF NEW.OrderStatus = 'Finished' THEN
        UPDATE Shippers
        SET Rating = LEAST(Rating + 0.1, 5.0)
        WHERE ShipperID = NEW.ShipperID;
    END IF;
END $$

DELIMITER ;


-- PHẦN 6: STORED PROCEDURE (20 ĐIỂM)
--   - Câu 1 (10đ): Viết Procedure sp_check_payload_status nhận vào Mã phương tiện. Trả về tham số OUT message:
--     'Quá tải' nếu trọng tải thực tế của vận đơn > trọng tải tối đa của xe.
--     'Đầy tải' nếu trọng tải thực tế = trọng tải tối đa.
--     'An toàn' nếu trọng tải thực tế < trọng tải tối đa.

DELIMITER $$
CREATE PROCEDURE sp_check_payload_status (
    IN p_vehicle_id INT,
    OUT message VARCHAR(50)
)
BEGIN
    DECLARE max_load INT;
    DECLARE actual_weight DECIMAL(6,2);

    SELECT v.MaxLoad, s.ActualWeight
    INTO max_load, actual_weight
    FROM Vehicle_Details v
    JOIN Delivery_Orders d ON v.ShipperID = d.ShipperID
    JOIN Shipments s ON d.ShipmentID = s.ShipmentID
    WHERE v.VehicleID = p_vehicle_id
    LIMIT 1;

    IF actual_weight > max_load THEN
        SET message = 'Quá tải';
    ELSEIF actual_weight = max_load THEN
        SET message = 'Đầy tải';
    ELSE
        SET message = 'An toàn';
    END IF;
END $$
DELIMITER ;


--   - Câu 2 (10đ): Viết Procedure sp_reassign_driver để đổi tài xế cho một đơn hàng:
--      B1: Bắt đầu giao dịch.
--      B2: Cập nhật mã tài xế mới trong bảng Delivery_Orders.
--      B3: Ghi nhật ký vào Delivery_Log lý do 'Driver Reassigned'.
--      B4: COMMIT nếu thành công, ROLLBACK nếu lỗi.

DELIMITER $$
CREATE PROCEDURE sp_reassign_driver (
    IN p_order_id INT,
    IN p_new_shipper_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;
    
    START TRANSACTION;

    UPDATE Delivery_Orders
    SET ShipperID = p_new_shipper_id
    WHERE OrderID = p_order_id;
    
    INSERT INTO Delivery_Log (
        LogID, OrderID, CurrentLocation, LogTime, Note
    )
    VALUES (
        FLOOR(RAND()*100000),
        p_order_id,
        'Hệ thống',
        NOW(),
        'Driver Reassigned'
    );
    COMMIT;
END $$
DELIMITER ;
