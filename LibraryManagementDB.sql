-- Library Management Database | SQL Server
-- Educational project. All sample data is fictional.
IF DB_ID(N'LibraryManagementDB') IS NULL CREATE DATABASE LibraryManagementDB;
GO
USE LibraryManagementDB;
GO

IF OBJECT_ID(N'dbo.LoanDetails', N'U') IS NOT NULL DROP TABLE dbo.LoanDetails;
IF OBJECT_ID(N'dbo.Loans', N'U') IS NOT NULL DROP TABLE dbo.Loans;
IF OBJECT_ID(N'dbo.Books', N'U') IS NOT NULL DROP TABLE dbo.Books;
IF OBJECT_ID(N'dbo.Authors', N'U') IS NOT NULL DROP TABLE dbo.Authors;
IF OBJECT_ID(N'dbo.Members', N'U') IS NOT NULL DROP TABLE dbo.Members;
GO

CREATE TABLE dbo.Members (
    MemberID INT IDENTITY(1,1) PRIMARY KEY,
    FullName NVARCHAR(120) NOT NULL,
    Email NVARCHAR(150) NULL UNIQUE,
    Phone NVARCHAR(20) NULL,
    JoinDate DATE NOT NULL DEFAULT CONVERT(DATE, GETDATE())
);
CREATE TABLE dbo.Authors (
    AuthorID INT IDENTITY(1,1) PRIMARY KEY,
    AuthorName NVARCHAR(120) NOT NULL,
    Country NVARCHAR(80) NULL
);
CREATE TABLE dbo.Books (
    BookID INT IDENTITY(1,1) PRIMARY KEY,
    AuthorID INT NOT NULL,
    Title NVARCHAR(180) NOT NULL,
    ISBN NVARCHAR(20) NULL UNIQUE,
    Category NVARCHAR(80) NOT NULL,
    PublishedYear SMALLINT NULL CHECK (PublishedYear BETWEEN 1400 AND 2100),
    AvailableCopies INT NOT NULL DEFAULT 1 CHECK (AvailableCopies >= 0),
    CONSTRAINT FK_Books_Authors FOREIGN KEY (AuthorID) REFERENCES dbo.Authors(AuthorID)
);
CREATE TABLE dbo.Loans (
    LoanID INT IDENTITY(1,1) PRIMARY KEY,
    MemberID INT NOT NULL,
    LoanDate DATE NOT NULL DEFAULT CONVERT(DATE, GETDATE()),
    DueDate DATE NOT NULL,
    ReturnDate DATE NULL,
    CONSTRAINT FK_Loans_Members FOREIGN KEY (MemberID) REFERENCES dbo.Members(MemberID),
    CONSTRAINT CK_Loans_Dates CHECK (DueDate >= LoanDate),
    CONSTRAINT CK_Loans_ReturnDate CHECK (ReturnDate IS NULL OR ReturnDate >= LoanDate)
);
CREATE TABLE dbo.LoanDetails (
    LoanDetailID INT IDENTITY(1,1) PRIMARY KEY,
    LoanID INT NOT NULL,
    BookID INT NOT NULL,
    Quantity INT NOT NULL DEFAULT 1 CHECK (Quantity > 0),
    CONSTRAINT FK_LoanDetails_Loans FOREIGN KEY (LoanID) REFERENCES dbo.Loans(LoanID),
    CONSTRAINT FK_LoanDetails_Books FOREIGN KEY (BookID) REFERENCES dbo.Books(BookID),
    CONSTRAINT UQ_LoanDetails_Loan_Book UNIQUE (LoanID, BookID)
);
GO

INSERT INTO dbo.Members (FullName, Email, Phone, JoinDate) VALUES
(N'Ahmed Hassan', N'ahmed.member@example.com', '01000000201', '2025-01-15'),
(N'Mona Ali', N'mona.member@example.com', '01000000202', '2025-03-20'),
(N'Omar Samir', N'omar.member@example.com', '01000000203', '2025-06-02'),
(N'Farah Mostafa', N'farah.member@example.com', '01000000204', '2025-09-11');

INSERT INTO dbo.Authors (AuthorName, Country) VALUES
(N'Naguib Mahfouz', N'Egypt'),
(N'Taha Hussein', N'Egypt'),
(N'Agatha Christie', N'United Kingdom'),
(N'George Orwell', N'United Kingdom');

INSERT INTO dbo.Books (AuthorID, Title, ISBN, Category, PublishedYear, AvailableCopies) VALUES
(1, N'Palace Walk', N'9780000000201', N'Novel', 1956, 3),
(2, N'The Days', N'9780000000202', N'Biography', 1929, 2),
(3, N'Murder on the Orient Express', N'9780000000203', N'Mystery', 1934, 4),
(4, N'Animal Farm', N'9780000000204', N'Fiction', 1945, 5),
(1, N'Midaq Alley', N'9780000000205', N'Novel', 1947, 1);

INSERT INTO dbo.Loans (MemberID, LoanDate, DueDate, ReturnDate) VALUES
(1, '2026-12-01', '2026-12-15', NULL),
(2, '2026-11-20', '2026-12-04', '2026-12-02'),
(3, '2026-12-05', '2026-12-19', NULL),
(4, '2026-11-10', '2026-11-24', '2026-11-22');

INSERT INTO dbo.LoanDetails (LoanID, BookID, Quantity) VALUES
(1, 1, 1), (1, 3, 1), (2, 2, 1), (3, 4, 1), (4, 5, 1);

-- Example 1: Loan details
SELECT l.LoanID, m.FullName AS MemberName, b.Title AS BookTitle,
       l.LoanDate, l.DueDate, l.ReturnDate
FROM dbo.Loans l
JOIN dbo.Members m ON l.MemberID = m.MemberID
JOIN dbo.LoanDetails ld ON l.LoanID = ld.LoanID
JOIN dbo.Books b ON ld.BookID = b.BookID
ORDER BY l.LoanDate DESC;

-- Example 2: Available books
SELECT Title, Category, AvailableCopies
FROM dbo.Books
WHERE AvailableCopies > 0
ORDER BY Title;

-- Example 3: Unreturned overdue loans
SELECT l.LoanID, m.FullName AS MemberName, l.DueDate
FROM dbo.Loans l
JOIN dbo.Members m ON l.MemberID = m.MemberID
WHERE l.ReturnDate IS NULL AND l.DueDate < CONVERT(DATE, GETDATE());

-- Example 4: Books grouped by category
SELECT Category, COUNT(*) AS BookCount
FROM dbo.Books
GROUP BY Category
ORDER BY Category;
