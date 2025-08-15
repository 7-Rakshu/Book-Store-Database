
CREATE DATABASE OnlineBookstore;
USE OnlineBookstore;


CREATE TABLE Books (
    BookID INT PRIMARY KEY AUTO_INCREMENT,
    Title VARCHAR(100) NOT NULL,
    Author VARCHAR(100) NOT NULL,
    Genre VARCHAR(50),
    Price DECIMAL(10,2) NOT NULL,
    StockQuantity INT DEFAULT 0
);

CREATE TABLE Customers (
    CustomerID INT PRIMARY KEY AUTO_INCREMENT,
    Name VARCHAR(100) NOT NULL,
    Email VARCHAR(100) UNIQUE NOT NULL,
    Phone VARCHAR(15),
    Address TEXT
);


CREATE TABLE Orders (
    OrderID INT PRIMARY KEY AUTO_INCREMENT,
    CustomerID INT,
    OrderDate DATE DEFAULT CURRENT_DATE,
    TotalAmount DECIMAL(10,2),
    FOREIGN KEY (CustomerID) REFERENCES Customers(CustomerID)
);


CREATE TABLE OrderDetails (
    OrderDetailID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT,
    BookID INT,
    Quantity INT,
    Subtotal DECIMAL(10,2),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID),
    FOREIGN KEY (BookID) REFERENCES Books(BookID)
);


CREATE TABLE Payments (
    PaymentID INT PRIMARY KEY AUTO_INCREMENT,
    OrderID INT,
    PaymentMethod VARCHAR(50),
    PaymentDate DATE DEFAULT CURRENT_DATE,
    Amount DECIMAL(10,2),
    FOREIGN KEY (OrderID) REFERENCES Orders(OrderID)
);


INSERT INTO Books (Title, Author, Genre, Price, StockQuantity) VALUES
('The Great Gatsby', 'F. Scott Fitzgerald', 'Fiction', 499.99, 20),
('Atomic Habits', 'James Clear', 'Self-Help', 699.50, 15),
('Clean Code', 'Robert C. Martin', 'Programming', 899.00, 10),
('1984', 'George Orwell', 'Dystopian', 350.00, 30),
('The Alchemist', 'Paulo Coelho', 'Fiction', 450.00, 25);


INSERT INTO Customers (Name, Email, Phone, Address) VALUES
('John Doe', 'john@example.com', '9876543210', 'Mumbai, India'),
('Alice Smith', 'alice@example.com', '9123456780', 'Delhi, India');


INSERT INTO Orders (CustomerID, OrderDate, TotalAmount) VALUES
(1, '2025-08-10', 949.99),
(2, '2025-08-12', 1350.00);


INSERT INTO OrderDetails (OrderID, BookID, Quantity, Subtotal) VALUES
(1, 1, 1, 499.99),
(1, 4, 1, 350.00),
(2, 2, 1, 699.50),
(2, 3, 1, 899.00);

INSERT INTO Payments (OrderID, PaymentMethod, PaymentDate, Amount) VALUES
(1, 'Credit Card', '2025-08-10', 949.99),
(2, 'UPI', '2025-08-12', 1350.00);

CREATE VIEW BestSellingBooks AS
SELECT b.Title, SUM(od.Quantity) AS TotalSold
FROM OrderDetails od
JOIN Books b ON od.BookID = b.BookID
GROUP BY b.Title
ORDER BY TotalSold DESC;


DELIMITER //
CREATE PROCEDURE MonthlySalesReport(IN report_month INT, IN report_year INT)
BEGIN
    SELECT DATE_FORMAT(o.OrderDate, '%M %Y') AS MonthYear,
           SUM(o.TotalAmount) AS TotalSales
    FROM Orders o
    WHERE MONTH(o.OrderDate) = report_month AND YEAR(o.OrderDate) = report_year
    GROUP BY MonthYear;
END //
DELIMITER ;


DELIMITER //
CREATE TRIGGER ReduceStock AFTER INSERT ON OrderDetails
FOR EACH ROW
BEGIN
    UPDATE Books
    SET StockQuantity = StockQuantity - NEW.Quantity
    WHERE BookID = NEW.BookID;
END //
DELIMITER ;


SELECT * FROM Books WHERE Author = 'James Clear';


SELECT * FROM BestSellingBooks;


CALL MonthlySalesReport(8, 2025);
