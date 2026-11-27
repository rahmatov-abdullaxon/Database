BEGIN;
INSERT INTO customer
(name, email, is_residential, is_commercial, preferred_time, business_name)
VALUES
('Azizbek Karimov', 'azizbek.karimov@example.com', TRUE, FALSE, TIME '18:00', NULL),
('Dilnoza Rakhimova', 'dilnoza.rakhimova@example.com', TRUE, FALSE, TIME '17:30', NULL),
('Otabek Yusupov', 'otabek.yusupov@example.com', FALSE, TRUE, NULL, 'Yusupov Office Services'),
('Madina Islomova', 'madina.islomova@example.com', TRUE, TRUE, TIME '09:00', 'Mira Hospitality Group'),
('Bekzod Tursunov', 'bekzod.tursunov@example.com', TRUE, FALSE, TIME '19:00', NULL),
('Nodira Akhmedova', 'nodira.akhmedova@example.com', FALSE, TRUE, NULL, 'Akhmedov Property Management'),
('Kamoliddin Saidov', 'kamoliddin.saidov@example.com', TRUE, FALSE, TIME '08:00', NULL),
('Sevara Usmanova', 'sevara.usmanova@example.com', TRUE, TRUE, TIME '10:00', 'Silk Road Boutique Hotels'),
('Jasur Abdullayev', 'jasur.abdullayev@example.com', TRUE, FALSE, TIME '17:00', NULL),
('Malika Ergasheva', 'malika.ergasheva@example.com', FALSE, TRUE, NULL, 'Orienta Learning Centre'),
('Sardor Ibragimov', 'sardor.ibragimov@example.com', TRUE, FALSE, TIME '18:30', NULL),
('Zarina Qodirova', 'zarina.qodirova@example.com', TRUE, TRUE, TIME '09:30', 'Qanot Coworking');
INSERT INTO customer_contact (customer_id, phone_number)
VALUES
(1, '+998900010001'), (1, '+998900010002'), (1, '+998900010011'),
(2, '+998900010003'),
(3, '+998900010004'),
(4, '+998900010005'), (4, '+998900010006'),
(5, '+998900010007'),
(6, '+998900010008'),
(7, '+998900010009'),
(8, '+998900010010'),
(9, '+998900010012'),
(10, '+998900010013'),
(11, '+998900010014'),
(12, '+998900010015');

INSERT INTO property (building, street, district, city, area)
VALUES
(12, 'Amir Temur shoh ko''chasi', 'Yakkasaroy', 'Tashkent', 86.50),
(7, 'Mustaqillik shoh ko''chasi', 'Mirzo Ulugbek', 'Tashkent', 112.00),
(44, 'Shota Rustaveli ko''chasi', 'Yakkasaroy', 'Tashkent', 240.00),
(19, 'Buyuk Ipak Yoli', 'Mirzo Ulugbek', 'Tashkent', 95.00),
(5, 'Afrosiyob ko''chasi', 'Mirobod', 'Tashkent', 78.00),
(31, 'Beruniy ko''chasi', 'Olmazor', 'Tashkent', 145.00),
(8, 'Chilonzor 3-mavze', 'Chilonzor', 'Tashkent', 62.00),
(17, 'Parkent ko''chasi', 'Yunusobod', 'Tashkent', 180.00),
(26, 'Qatortol ko''chasi', 'Chilonzor', 'Tashkent', 54.00),
(9, 'Nukus ko''chasi', 'Mirobod', 'Tashkent', 310.00),
(3, 'Bogishamol ko''chasi', 'Yunusobod', 'Tashkent', 101.00),
(2, 'Furqat ko''chasi', 'Shaykhantahur', 'Tashkent', 0.01);

INSERT INTO customer_property (customer_id, property_id)
VALUES
(1, 1), (1, 2), (2, 2), (3, 3), (4, 4),
(4, 5), (5, 5), (6, 6), (7, 7), (8, 8),
(8, 12), (9, 9), (10, 10), (11, 11), (12, 11);

INSERT INTO service_job
(customer_id, property_id, booking_date, status, labour, materials, discount)
VALUES
(1, 1, DATE '2026-10-01', 'Completed', 0.55, 0.30, 0.00),
(2, 2, DATE '2026-10-03', 'Completed', 0.42, 0.20, 0.00),
(3, 3, DATE '2026-10-05', 'Completed', 0.50, 0.30, 0.05),
(4, 4, DATE '2026-10-10', 'Completed', 0.60, 0.40, 0.05),
(5, 5, DATE '2026-10-12', 'Completed', 0.35, 0.25, 0.05),
(6, 6, DATE '2026-10-15', 'Completed', 0.45, 0.30, 0.05),
(7, 7, DATE '2026-10-20', 'Completed', 0.55, 0.40, 0.07),
(8, 8, DATE '2026-10-25', 'Completed', 0.40, 0.25, 0.07),
(9, 9, DATE '2026-10-30', 'Completed', 0.50, 0.20, 0.05),
(10, 10, DATE '2026-11-01', 'Completed', 0.65, 0.30, 0.05),
(11, 11, DATE '2026-11-05', 'Underway', 0.30, 0.20, 0.05),
(12, 11, DATE '2026-11-08', 'Underway', 0.35, 0.20, 0.10),
(1, 2, DATE '2026-11-12', 'Booked', 0.30, 0.15, 0.05),
(4, 5, DATE '2026-11-15', 'Completed', 0.01, 0.00, 0.00),
(8, 12, DATE '2026-11-20', 'Booked', 0.00, 0.10, 0.10);

INSERT INTO cleaning_product (name, product_type)
VALUES
('Enzyme Pre-Spray', 'Pre-spray'),
('Low-Foam Extraction Detergent', 'Detergent'),
('Acidic Fibre Rinse', 'Rinse'),
('Wool-Safe Neutraliser', 'Neutraliser'),
('Concentrated Defoamer', 'Additive'),
('Citrus Spotter', 'Spotter'),
('Sanitising Treatment', 'Treatment'),
('Carpet Protector', 'Protector'),
('Odour Neutraliser Sachet', 'Treatment'),
('Upholstery Shampoo', 'Detergent'),
('Pet-Stain Enzyme', 'Spotter'),
('Sample Rinse Concentrate', 'Rinse');

INSERT INTO supplier (name)
VALUES
('Tashkent Cleaning Supplies'),
('ProChem Central Asia'),
('EcoCare Distribution'),
('Silk Route Janitorial'),
('FreshFibres Wholesale'),
('CleanTech Uzbekistan'),
('Orient Hygiene Trade'),
('AquaPro Equipment & Chemicals'),
('GreenLine Facility Products'),
('CityCare Industrial Supply');

INSERT INTO supplier_product (product_id, supplier_id, price)
VALUES
(1, 1, 0.12), (1, 2, 0.14),
(2, 2, 0.18), (2, 3, 0.17),
(3, 3, 0.09), (3, 4, 0.11),
(4, 4, 0.25),
(5, 5, 0.08),
(6, 6, 0.30),
(7, 7, 0.15),
(8, 8, 0.20),
(9, 9, 0.01),
(10, 10, 0.35),
(11, 1, 0.22),
(12, 2, 0.13);

INSERT INTO product_usage (job_id, product_id, quantity)
VALUES
(1, 1, 1.50), (1, 2, 0.75),
(2, 1, 1.20), (2, 3, 0.40),
(3, 2, 1.00), (3, 4, 0.60),
(4, 3, 1.40), (4, 5, 0.50),
(5, 1, 0.90), (5, 5, 0.35),
(6, 4, 0.80),
(7, 2, 1.10),
(8, 3, 0.55),
(10, 5, 0.70),
(14, 9, 0.01);

INSERT INTO service_visit (job_id, visit_number, start_time, finish_time)
VALUES
(1, 1, TIMESTAMP '2026-10-02 08:00:00', TIMESTAMP '2026-10-02 10:00:00'),
(2, 1, TIMESTAMP '2026-10-04 09:00:00', TIMESTAMP '2026-10-04 11:00:00'),
(2, 2, TIMESTAMP '2026-10-05 09:00:00', TIMESTAMP '2026-10-05 10:00:00'),
(3, 1, TIMESTAMP '2026-10-07 08:00:00', TIMESTAMP '2026-10-07 11:00:00'),
(4, 1, TIMESTAMP '2026-10-11 08:00:00', TIMESTAMP '2026-10-11 10:00:00'),
(5, 1, TIMESTAMP '2026-10-13 13:00:00', TIMESTAMP '2026-10-13 15:00:00'),
(6, 1, TIMESTAMP '2026-10-16 09:00:00', TIMESTAMP '2026-10-16 11:00:00'),
(7, 1, TIMESTAMP '2026-10-21 08:00:00', TIMESTAMP '2026-10-21 09:30:00'),
(8, 1, TIMESTAMP '2026-10-26 10:00:00', TIMESTAMP '2026-10-26 12:00:00'),
(9, 1, TIMESTAMP '2026-10-31 08:00:00', TIMESTAMP '2026-10-31 10:00:00'),
(10, 1, TIMESTAMP '2026-11-02 13:00:00', TIMESTAMP '2026-11-02 15:00:00'),
(11, 1, TIMESTAMP '2026-11-06 09:00:00', TIMESTAMP '2026-11-06 10:30:00'),
(12, 1, TIMESTAMP '2026-11-10 08:00:00', TIMESTAMP '2026-11-10 08:00:00'),
(14, 1, TIMESTAMP '2026-11-17 15:00:00', TIMESTAMP '2026-11-17 15:20:00');

INSERT INTO machine (machine_type, serial_number)
VALUES
('Hot-water extraction unit', 'BC-EX-24001'),
('Portable extractor', 'BC-EX-24002'),
('Low-moisture encapsulation machine', 'BC-EN-24003'),
('Rotary scrubber', 'BC-RS-24004'),
('Spot-cleaning extractor', 'BC-SP-24005'),
('Hot-water extraction unit', 'BC-EX-24006'),
('Air mover', 'BC-AM-24007'),
('Industrial wet vacuum', 'BC-WV-24008'),
('Rotary scrubber', 'BC-RS-24009'),
('Portable extractor', 'BC-EX-24010');

INSERT INTO field_technician (name, hire_date, supervisor_id)
VALUES
('Rustam Akbarov', DATE '2021-03-15', NULL),
('Farrukh Sobirov', DATE '2022-06-01', NULL);

INSERT INTO field_technician (name, hire_date, supervisor_id)
VALUES
('Diyorbek Usmonov', DATE '2023-01-10', 1),
('Javohir Karimov', DATE '2023-04-18', 1),
('Suhrob Tashpulatov', DATE '2023-09-04', 1),
('Azamat Ruziev', DATE '2024-02-12', 1),
('Islom Ergashev', DATE '2024-05-20', 2),
('Sherzod Olimov', DATE '2024-11-11', 2),
('Bobur Kamilov', DATE '2025-03-03', 2),
('Akmal Nematov', DATE '2025-07-14', 2);

INSERT INTO office_coordinator (name, hire_date, extension, supervisor_id)
VALUES
('Nilufar Sattarova', DATE '2020-08-03', '201', NULL),
('Gulnoza Mamatova', DATE '2021-02-15', '202', NULL);

INSERT INTO office_coordinator (name, hire_date, extension, supervisor_id)
VALUES
('Shahnoza Yuldasheva', DATE '2022-01-17', '203', 11),
('Umida Rakhimova', DATE '2022-07-25', '204', 11),
('Dildora Xasanova', DATE '2023-03-06', '205', 11),
('Madina Tursunova', DATE '2023-10-09', '206', 11),
('Kamola Rasulova', DATE '2024-01-22', '207', 12),
('Mohira Iskandarova', DATE '2024-06-10', '208', 12),
('Feruza Abdullaeva', DATE '2025-02-03', '209', 12),
('Zuhra Sobirova', DATE '2025-09-01', '210', 12);

INSERT INTO certification (title)
VALUES
('IICRC Carpet Cleaning Technician'),
('IICRC Commercial Carpet Maintenance'),
('WoolSafe Fibre Care Specialist'),
('Water Damage Restoration Technician'),
('Upholstery and Fabric Cleaning'),
('Spot and Stain Removal'),
('Applied Microbial Remediation'),
('Health and Safety for Cleaning Operatives'),
('Low-Moisture Encapsulation Operator'),
('Hot-Water Extraction Equipment Operator');

INSERT INTO technician_certification (employee_id, cert_id, date_achieved, date_expiry)
VALUES
(1, 1, DATE '2024-01-01', DATE '2024-01-02'),
(2, 2, DATE '2023-06-14', DATE '2026-06-14'),
(3, 3, DATE '2024-03-10', NULL),
(4, 4, DATE '2022-05-01', DATE '2027-05-01'),
(5, 5, DATE '2024-09-15', DATE '2026-09-15'),
(6, 6, DATE '2025-01-08', DATE '2027-01-08'),
(7, 7, DATE '2023-11-20', DATE '2026-11-20'),
(8, 8, DATE '2025-04-02', NULL),
(9, 9, DATE '2024-02-12', DATE '2027-02-12'),
(10, 10, DATE '2025-08-21', DATE '2027-08-21'),
(1, 3, DATE '2024-07-10', DATE '2027-07-10'),
(2, 6, DATE '2025-02-01', DATE '2027-02-01'),
(3, 8, DATE '2023-10-01', DATE '2026-10-01'),
(4, 9, DATE '2024-04-12', DATE '2027-04-12'),
(5, 10, DATE '2025-05-30', NULL);

INSERT INTO operates (job_id, visit_number, machine_id, employee_id)
VALUES
(1, 1, 1, 1),
(1, 1, 2, 2),
(2, 1, 3, 3),
(2, 2, 4, 4),
(3, 1, 5, 5),
(4, 1, 1, 6),
(5, 1, 7, 7),
(6, 1, 8, 8),
(7, 1, 9, 9),
(8, 1, 10, 10),
(9, 1, 1, 1),
(10, 1, 2, 2),
(11, 1, 3, 3),
(12, 1, 4, 4),
(14, 1, 5, 5);

INSERT INTO invoice (job_id, issue_date, amount)
VALUES
(1, DATE '2026-10-04', 0.85),
(2, DATE '2026-10-06', 0.62),
(3, DATE '2026-10-08', 0.75),
(4, DATE '2026-10-12', 0.95),
(5, DATE '2026-10-14', 0.55),
(6, DATE '2026-10-17', 0.70),
(7, DATE '2026-10-22', 0.88),
(8, DATE '2026-10-27', 0.58),
(9, DATE '2026-11-01', 0.65),
(10, DATE '2026-11-03', 0.50),
(11, DATE '2026-11-07', 0.45),
(12, DATE '2026-11-11', 0.45),
(13, DATE '2026-11-13', 0.40),
(14, DATE '2026-11-18', 0.01),
(10, DATE '2026-11-10', 0.40);

INSERT INTO payment (invoice_id, payment_date, amount)
VALUES
(1, DATE '2026-10-05', 0.15),
(1, DATE '2026-10-08', 0.20),
(2, DATE '2026-10-07', 0.30),
(3, DATE '2026-10-09', 0.75),
(4, DATE '2026-10-13', 0.50),
(5, DATE '2026-10-15', 0.35),
(6, DATE '2026-10-18', 0.45),
(7, DATE '2026-10-23', 0.60),
(8, DATE '2026-10-28', 0.25),
(9, DATE '2026-11-02', 0.20),
(10, DATE '2026-11-04', 0.40),
(11, DATE '2026-11-08', 0.15),
(12, DATE '2026-11-12', 0.01),
(13, DATE '2026-11-14', 0.20),
(14, DATE '2026-11-19', 0.01);

COMMIT;
