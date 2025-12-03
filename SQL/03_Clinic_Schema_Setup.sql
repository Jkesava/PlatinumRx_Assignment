-- Reset
DROP TABLE IF EXISTS expenses;
DROP TABLE IF EXISTS clinic_sales;
DROP TABLE IF EXISTS customer;
DROP TABLE IF EXISTS clinics;

-- CLINICS
CREATE TABLE clinics (
    cid          VARCHAR(50) PRIMARY KEY,
    clinic_name  VARCHAR(150),
    city         VARCHAR(100),
    state        VARCHAR(100),
    country      VARCHAR(100)
);

INSERT INTO clinics (cid, clinic_name, city, state, country) VALUES
('cnc-0100001', 'XYZ clinic', 'lorem', 'ipsum', 'dolor'),
('cnc-0100002', 'ABC clinic', 'amet',  'ipsum', 'dolor');

-- CUSTOMER
CREATE TABLE customer (
    uid     VARCHAR(50) PRIMARY KEY,
    name    VARCHAR(100),
    mobile  VARCHAR(20)
);

INSERT INTO customer (uid, name, mobile) VALUES
('bk-09f3e-95hj', 'Jon Doe', '97XXXXXXX1'),
('bk-09f3e-95hk', 'Jane Roe','97XXXXXXX2');

-- CLINIC_SALES
CREATE TABLE clinic_sales (
    oid           VARCHAR(50) PRIMARY KEY,
    uid           VARCHAR(50),
    cid           VARCHAR(50),
    amount        DECIMAL(12,2),
    datetime      DATETIME,
    sales_channel VARCHAR(50),
    FOREIGN KEY (uid) REFERENCES customer(uid),
    FOREIGN KEY (cid) REFERENCES clinics(cid)
);

INSERT INTO clinic_sales
(oid, uid, cid, amount, datetime, sales_channel) VALUES
('ord-00100-00100', 'bk-09f3e-95hj', 'cnc-0100001',
 24999, '2021-09-23 12:03:22', 'sodat'),
('ord-00100-00101', 'bk-09f3e-95hk', 'cnc-0100002',
 15000, '2021-09-25 15:10:00', 'online'),
('ord-00100-00102', 'bk-09f3e-95hj', 'cnc-0100001',
 12000, '2021-10-05 10:00:00', 'sodat');

-- EXPENSES
CREATE TABLE expenses (
    eid         VARCHAR(50) PRIMARY KEY,
    cid         VARCHAR(50),
    description VARCHAR(200),
    amount      DECIMAL(12,2),
    datetime    DATETIME,
    FOREIGN KEY (cid) REFERENCES clinics(cid)
);

INSERT INTO expenses (eid, cid, description, amount, datetime) VALUES
('exp-0100-00100', 'cnc-0100001', 'first-aid supplies',
 557, '2021-09-23 07:36:48'),
('exp-0100-00101', 'cnc-0100001', 'rent',
 5000, '2021-10-01 09:00:00'),
('exp-0100-00102', 'cnc-0100002', 'utilities',
 3000, '2021-09-26 11:00:00');

