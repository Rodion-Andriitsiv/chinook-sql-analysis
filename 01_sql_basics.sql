-- Chinook SQL Analysis | Rodion Andriitsiv
-- Database: Chinook (SQLite, DBeaver sample database)
-- Week 1: SQL fundamentals
-- Five recovered business queries; additional queries can be added later.

-- 01. Above-average invoices
-- Business question: Which invoices exceed the average invoice total?
-- Grain: One row per invoice.
SELECT
    i.InvoiceId,
    i.InvoiceDate,
    i.Total AS total_spent
FROM Invoice AS i
WHERE i.Total > (
    SELECT AVG(i.Total)
    FROM Invoice AS i
)
ORDER BY i.Total DESC;

-- 02. Top customers by number of orders
-- Business question: Which ten customers placed the most orders, and how much did they spend?
-- Grain: One row per customer.
SELECT
    c.CustomerId,
    c.FirstName,
    c.LastName,
    COUNT(i.InvoiceId) AS total_orders,
    SUM(i.Total) AS total_spent
FROM Customer AS c
LEFT JOIN Invoice AS i
    ON i.CustomerId = c.CustomerId
GROUP BY c.CustomerId
ORDER BY total_orders DESC
LIMIT 10;

-- 03. Music catalogue by genre
-- Business question: Which genres have more than 50 tracks, and what is their average track price?
-- Grain: One row per genre name.
SELECT
    g.Name AS genre_name,
    COUNT(t.TrackId) AS total_tracks,
    AVG(t.UnitPrice) AS avg_price
FROM Track AS t
LEFT JOIN Genre AS g
    ON g.GenreId = t.GenreId
GROUP BY g.Name
HAVING COUNT(t.TrackId) > 50
ORDER BY total_tracks DESC;

-- 04. Customer distribution by employee
-- Business question: How many customers are assigned to each employee, including employees with none?
-- Grain: One row per employee.
SELECT
    e.EmployeeId,
    e.FirstName,
    e.LastName,
    COALESCE(COUNT(c.SupportRepId), 0) AS total_customers
FROM Employee AS e
LEFT JOIN Customer AS c
    ON c.SupportRepId = e.EmployeeId
GROUP BY e.EmployeeId
ORDER BY total_customers DESC;

-- 05. Sales structure by country
-- Business question: How many invoices fall below 5 or at least 5 in each country with revenue above 30?
-- Grain: One row per billing country.
SELECT
    BillingCountry,
    COUNT(Total) AS total_orders,
    COUNT(Total) FILTER (WHERE Total < 5) AS low_price,
    COUNT(Total) FILTER (WHERE Total >= 5) AS high_price,
    SUM(Total) AS total_revenue
FROM Invoice AS i
GROUP BY BillingCountry
HAVING SUM(Total) > 30
ORDER BY total_revenue DESC;
