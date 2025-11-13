CREATE DATABASE BankManagement;
USE BankManagement;

CREATE TABLE Accounts (
    accountID INT PRIMARY KEY AUTO_INCREMENT,
    balance DECIMAL(10,2) NOT NULL CHECK (balance >= 0) 
);

CREATE TABLE Transactions (
    transactionID INT PRIMARY KEY AUTO_INCREMENT,
    fromAccountID INT NOT NULL,
    toAccountID INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL CHECK (amount > 0), 
    transactionDate DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (fromAccountID) REFERENCES Accounts(accountID),
    FOREIGN KEY (toAccountID) REFERENCES Accounts(accountID)
);

INSERT INTO Accounts (balance) VALUES
(1000.00), 
(500.00);  