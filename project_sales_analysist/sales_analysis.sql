-- ============================================================================
-- PROJECT: Classic Models Sales Performance & Profitability Analysis (2003-2005)
-- AUTHOR: Hadi Kurnia
-- DATABASE: classicmodels (MariaDB / MySQL)
-- ============================================================================

-- 1. Ekstraksi Flat Table untuk Kebutuhan Dashboard Excel
-- Mengecualikan transaksi berstatus 'Cancelled' dan 'Disputed' agar metrik akurat
SELECT 
    o.orderNumber,
    o.orderDate,
    YEAR(o.orderDate) AS tahun,
    DATE_FORMAT(o.orderDate, '%Y-%m') AS bulan_tahun,
    o.status,
    c.customerName,
    c.country,
    p.productName,
    p.productLine,
    od.quantityOrdered,
    p.buyPrice,
    od.priceEach,
    (od.quantityOrdered * od.priceEach) AS total_omzet,
    (od.quantityOrdered * (od.priceEach - p.buyPrice)) AS total_profit
FROM orders o
JOIN orderdetails od ON o.orderNumber = od.orderNumber
JOIN products p ON od.productCode = p.productCode
JOIN customers c ON o.customerNumber = c.customerNumber
WHERE o.status NOT IN ('Cancelled', 'Disputed')
ORDER BY o.orderDate ASC;

-- 2. Ringkasan Performa Tahunan (Verifikasi KPI)
SELECT 
    YEAR(o.orderDate) AS tahun,
    COUNT(DISTINCT o.orderNumber) AS total_transaksi,
    SUM(od.quantityOrdered) AS total_unit_terjual,
    ROUND(SUM(od.quantityOrdered * od.priceEach), 2) AS total_omzet,
    ROUND(SUM(od.quantityOrdered * (od.priceEach - p.buyPrice)), 2) AS total_profit
FROM orders o
JOIN orderdetails od ON o.orderNumber = od.orderNumber
JOIN products p ON od.productCode = p.productCode
WHERE o.status NOT IN ('Cancelled', 'Disputed')
GROUP BY YEAR(o.orderDate)
ORDER BY tahun;