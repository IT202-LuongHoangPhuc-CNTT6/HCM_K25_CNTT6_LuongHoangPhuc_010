CREATE DATABASE customer_managerment ;
USE customer_managerment;

CREATE TABLE customers (
	customer_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    phone_number VARCHAR(15) NOT NULL UNIQUE,
    email VARCHAR(50) NOT NULL,
    join_date DATE NOT NULL DEFAULT (CURRENT_DATE)
);

CREATE TABLE insurance_packages (
	package_id VARCHAR(10) PRIMARY KEY,
    package_name VARCHAR(25) NOT NULL ,
    max_limit DECIMAL(15,2) NOT NULL CHECK(max_limit > 0),
    base_premium DECIMAL(15,2) NOT NULL CHECK(base_premium > 0)
);

CREATE TABLE policies (
	policy_id VARCHAR(10) PRIMARY KEY,
    customer_id VARCHAR(10),
    package_id VARCHAR(10),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    CONSTRAINT CHECK (end_date > start_date),
    status TEXT NOT NULL,
	FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (package_id) REFERENCES insurance_packages(package_id) 
);

CREATE TABLE claims (
	claim_id VARCHAR(10) PRIMARY KEY,
    policy_id VARCHAR(10),
    claim_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    claim_amount DECIMAL(15,2) NOT NULL CHECK (claim_amount > 0),
    status TEXT NOT NULL 
);

CREATE TABLE claim_processing_log (
	log_id VARCHAR(10) PRIMARY KEY,
    claim_id VARCHAR(10),
    action_detail TEXT NOT NULL,
    record_at DATETIME NOT NULL DEFAULT (CURRENT_TIMESTAMP),
    processor VARCHAR(50) NOT NULL,
	FOREIGN KEY (claim_id) REFERENCES claims(claim_id)
);

INSERT INTO customers 
VALUES
('C001','Nguyen Hoang Long', '0901112223', 'long.nh@gmail.com', '2024-01-15'),
('C002','Tran Thi Kim Anh', '0988877766', 'anh.tk@gmail.com', '2024-03-10'),
('C003','Le Hoang Nam', '0903334445', 'nam.lh@gmail.com', '2025-05-20'),
('C004','Pham Minh Duc', '0355556667', 'duc.pm@gmail.com', '2025-08-12'),
('C005','Hoang Thu Thao', '0779998881', 'thao.ht@gmail.com', '2026-01-01');

INSERT INTO insurance_packages 
VALUES
('PKG01','Bảo hiểm sức khẻo Gold', 500000000, 5000000),
('PKG02','Bảo hiểm Ô tô Liberty', 1000000000, 15000000),
('PKG03','Bảo hiểm nhân thọ An Bình', 200000000, 25000000),
('PKG04','Bảo hiểm du lịch quốc tế', 100000000, 1000000),
('PKG05','Bảo hiểm tai nạn 24/7', 200000000, 2500000);

INSERT INTO policies
VALUES
('POL101','C001','PKG01','2024-01-15', '2025-01-15', 'Expired'),
('POL102','C002','PKG02','2024-03-10', '2026-03-10', 'Active'),	
('POL103','C003','PKG03','2025-05-20', '2035-05-20', 'Active'),	
('POL104','C004','PKG04','2025-08-12', '2025-09-12', 'Expired'),	
('POL105','C005','PKG01','2026-01-01', '2027-01-01', 'Active');

INSERT INTO claims
VALUES
('CLM901','POL102','2024-06-15', 12000000, 'Approved'),
('CLM902','POL103','2025-10-20', 50000000, 'Pending'),
('CLM903','POL101','2024-11-05', 5500000, 'Approved'),
('CLM904','POL105','2026-01-15', 2000000, 'Rejected'),
('CLM905','POL102','2025-02-10', 120000000, 'Approved');

INSERT INTO claim_processing_log
VALUES
('L001','CLM901','Đã nhận hồ sơ hiện trường','2024-06-15 09:00', 'Amin_01'),
('L002','CLM901','Chấp nhận bồi thường xe tai nạn','2024-06-20 14:30', 'Amin_01'),
('L003','CLM902','Đang thẩm định hồ sơ bệnh án','2025-10-21 10:00', 'Amin_02'),
('L004','CLM904','Từ chối do lỗi cố ý của khách hàng','2026-01-16 16:00', 'Amin_03'),
('L005','CLM905','Đã thanh toán qua chyển khoản','2025-02-15 08:30', 'Accountant_01');

-- 1.3 Cập nhật và xóa dữ liệu 
-- Câu 1 
SET SQL_SAFE_UPDATES = 0;
UPDATE insurance_packages
SET base_premium = base_premium * 1.15
WHERE max_limit > 500000000;

-- Câu 2
DELETE 
FROM claim_processing_log
WHERE record_at < '2025-06-20';
SET SQL_SAFE_UPDATES = 1;

-- Câu 3 
SELECT *
FROM policies
WHERE status = 'Active' 
AND end_date < '2027-01-01';

-- Câu 4
SELECT full_name, email
FROM customers
WHERE full_name LIKE 'Hoang%' 
AND join_date > '2025-01-01';

-- Câu 5
SELECT *
FROM claims
ORDER BY claim_amount desc
LIMIT 3 OFFSET 1;

-- Câu 6
SELECT 
    c.full_name AS customer_name,
    ip.package_name AS insurance_package,
    p.start_date AS policy_start_date,
    cl.claim_amount
FROM policies AS p
JOIN customers AS c ON p.customer_id = c.customer_id
JOIN insurance_packages ip ON p.package_id = ip.package_id
LEFT JOIN claims AS cl ON p.policy_id = cl.policy_id;


-- Câu 7
SELECT cl.claim_id, cl.claim_amount
FROM claims AS cl
WHERE status = 'Approved'
GROUP BY cl.claim_id
HAVING cl.claim_amount > 50000000;

-- Câu 8 
SELECT ip.package_id, ip.package_name, COUNT(pl.policy_id) AS total_policies
FROM insurance_packages AS ip
JOIN policies AS pl ON ip.package_id = pl.package_id
GROUP BY ip.package_id, ip.package_name
ORDER BY total_policies DESC
LIMIT 1;

-- Câu 9
CREATE INDEX idx_policy_status_date
ON policies (`status`, start_date);
-- Câu 10
CREATE VIEW vw_customer_summary AS
SELECT 
    c.full_name,
    COUNT(p.policy_id) AS total_policies,
    SUM(ip.base_premium) AS total_premium
FROM customers c
JOIN policies AS p ON c.customer_id = p.customer_id
JOIN insurance_packages AS ip ON p.package_id = ip.package_id
GROUP BY c.full_name;
 
