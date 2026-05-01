-- Create table
CREATE TABLE Customers (
    CustomerId INTEGER PRIMARY KEY AUTOINCREMENT,
    FirstName TEXT NOT NULL,
    LastName TEXT NOT NULL,
    Email TEXT NOT NULL UNIQUE,
    Phone TEXT,
    DateOfBirth DATE,
    City TEXT,
    State TEXT,
    Country TEXT DEFAULT 'Brazil',
    CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,
    UpdatedAt DATETIME
);

-- Insert sample data
INSERT INTO Customers (FirstName, LastName, Email, Phone, DateOfBirth, City, State)
VALUES
('Bruno', 'Garcia', 'bruno.garcia@email.com', '11999999999', '1995-06-15', 'São Paulo', 'SP'),
('Ana', 'Silva', 'ana.silva@email.com', '21988888888', '1998-03-22', 'Rio de Janeiro', 'RJ'),
('Carlos', 'Souza', 'carlos.souza@email.com', '31977777777', '1989-11-05', 'Belo Horizonte', 'MG');

-- Create index for performance
CREATE INDEX idx_customers_email ON Customers (Email);

SELECT * FROM customers;


-- Create Addresses table
CREATE TABLE Addresses (
    AddressId INTEGER PRIMARY KEY AUTOINCREMENT,
    CustomerId INTEGER NOT NULL,
    Street TEXT NOT NULL,
    Number TEXT,
    Neighborhood TEXT,
    City TEXT NOT NULL,
    State TEXT NOT NULL,
    Country TEXT DEFAULT 'Brazil',
    ZipCode TEXT,
    CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,

    -- Foreign Key
    FOREIGN KEY (CustomerId) REFERENCES Customers(CustomerId)
);

FOREIGN KEY (CustomerId) 
REFERENCES Customers(CustomerId)
ON DELETE CASCADE

-- Insert sample addresses
INSERT INTO Addresses (CustomerId, Street, Number, Neighborhood, City, State, ZipCode)
VALUES
(1, 'Av. Paulista', '1000', 'Bela Vista', 'São Paulo', 'SP', '01310-100'),
(2, 'Rua das Laranjeiras', '200', 'Laranjeiras', 'Rio de Janeiro', 'RJ', '22240-003'),
(3, 'Av. Afonso Pena', '1500', 'Centro', 'Belo Horizonte', 'MG', '30130-003');


SELECT * from Addresses;

SELECT 
    c.CustomerId,
    c.FirstName,
    c.LastName,
    a.Street,
    a.City,
    a.State
FROM Customers c
JOIN Addresses a ON c.CustomerId = a.CustomerId;


-- 1. Criar nova tabela com a FK
CREATE TABLE Addresses_new (
    AddressId INTEGER PRIMARY KEY AUTOINCREMENT,
    CustomerId INTEGER NOT NULL,
    Street TEXT NOT NULL,
    Number TEXT,
    Neighborhood TEXT,
    City TEXT NOT NULL,
    State TEXT NOT NULL,
    Country TEXT DEFAULT 'Brazil',
    ZipCode TEXT,
    CreatedAt DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (CustomerId) 
    REFERENCES Customers(CustomerId)
    ON DELETE CASCADE
);

-- 2. Copiar dados
INSERT INTO Addresses_new
SELECT * FROM Addresses;

-- 3. Deletar tabela antiga
DROP TABLE Addresses;

-- 4. Renomear nova tabela
ALTER TABLE Addresses_new RENAME TO Addresses;

SELECT * from Addresses;

SELECT 
    c.FirstName,
    c.LastName,
    a.City,
    a.State
FROM Customers c
JOIN Addresses a ON c.CustomerId = a.CustomerId
ORDER BY a.State ASC, a.City ASC;


-- Create Payments table
CREATE TABLE Payments (
    PaymentId INTEGER PRIMARY KEY AUTOINCREMENT,
    CustomerId INTEGER NOT NULL,
    Amount DECIMAL(10,2) NOT NULL,
    PaymentDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    PaymentMethod TEXT NOT NULL, -- e.g. 'Credit Card', 'Pix', 'Cash'
    Status TEXT NOT NULL DEFAULT 'Completed', -- e.g. 'Pending', 'Completed', 'Failed'

    -- Foreign Key
    FOREIGN KEY (CustomerId)
    REFERENCES Customers(CustomerId)
    ON DELETE CASCADE
);


INSERT INTO Payments (CustomerId, Amount, PaymentMethod, Status)
VALUES
(1, 150.00, 'Credit Card', 'Completed'),
(1, 200.50, 'Pix', 'Completed'),
(2, 99.90, 'Cash', 'Pending'),
(3, 300.00, 'Credit Card', 'Failed');


SELECT 
    c.FirstName,
    SUM(p.Amount) as TotalPaid
FROM Customers c
JOIN Payments p ON c.CustomerId = p.CustomerId
WHERE p.Status = 'Completed'
GROUP BY c.CustomerId
ORDER BY TotalPaid DESC;


SELECT 
    c.FirstName,
    p.Amount
FROM Customers c
INNER JOIN Payments p 
    ON c.CustomerId = p.CustomerId;



SELECT 
    c.FirstName,
    p.Amount
FROM Customers c
LEFT JOIN Payments p 
    ON c.CustomerId = p.CustomerId;    



SELECT c.FirstName, p.Amount
FROM Customers c
LEFT JOIN Payments p ON c.CustomerId = p.CustomerId

UNION

SELECT c.FirstName, p.Amount
FROM Payments p
LEFT JOIN Customers c ON c.CustomerId = p.CustomerId; 

SELECT 
    c.FirstName,
    a.City
FROM Customers c
CROSS JOIN Addresses a;

CREATE TABLE CustomersBasic (
    CustomerId INTEGER PRIMARY KEY,
    FirstName TEXT
);

CREATE TABLE PaymentsBasic (
    PaymentId INTEGER PRIMARY KEY,
    CustomerId INTEGER, -- pode ser NULL ou inválido
    Amount DECIMAL(10,2)
);

-- Customers
INSERT INTO CustomersBasic (CustomerId, FirstName) VALUES
(1, 'Bruno'),
(2, 'Ana');

-- Payments
INSERT INTO PaymentsBasic (PaymentId, CustomerId, Amount) VALUES
(1, 1, 100.00),  -- válido
(2, 1, 200.00),  -- válido
(3, 3, 300.00);  -- cliente NÃO EXISTE 

SELECT 
    c.CustomerId,
    c.FirstName,
    p.Amount
FROM CustomersBasic c
LEFT JOIN PaymentsBasic p 
    ON c.CustomerId = p.CustomerId;


SELECT 
    c.CustomerId,
    c.FirstName,
    p.Amount
FROM CustomersBasic c
RIGHT JOIN PaymentsBasic p 
    ON c.CustomerId = p.CustomerId;    