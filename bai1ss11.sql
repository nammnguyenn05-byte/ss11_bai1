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


DELIMITER //

DROP PROCEDURE IF EXISTS TransferMoney;

CREATE PROCEDURE TransferMoney (
    IN p_fromAccountID INT,
    IN p_toAccountID INT,
    IN p_amount DECIMAL(10,2)
)
BEGIN
    DECLARE current_balance DECIMAL(10,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transaction failed. Rolling back changes.';
    END;

    START TRANSACTION;

    IF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transfer amount must be positive.';
    END IF;

    SELECT balance INTO current_balance
    FROM Accounts
    WHERE accountID = p_fromAccountID FOR UPDATE; 

    IF current_balance < p_amount THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient balance in the source account.';
    END IF;

    UPDATE Accounts
    SET balance = balance - p_amount
    WHERE accountID = p_fromAccountID;

    UPDATE Accounts
    SET balance = balance + p_amount
    WHERE accountID = p_toAccountID;

    INSERT INTO Transactions (fromAccountID, toAccountID, amount)
    VALUES (p_fromAccountID, p_toAccountID, p_amount);

    COMMIT;

END //

DELIMITER ;

SELECT '*** Số dư ban đầu ***' AS Status;
SELECT * FROM Accounts;

SELECT '*** Giao dịch ban đầu ***' AS Status;
SELECT * FROM Transactions;

SELECT '*** Thử chuyển tiền thành công (100.00) ***' AS Status;
CALL TransferMoney(1, 2, 100.00);

SELECT '*** Số dư sau chuyển tiền thành công ***' AS Status;
SELECT * FROM Accounts;

SELECT '*** Giao dịch sau chuyển tiền thành công ***' AS Status;
SELECT * FROM Transactions;

SELECT '*** Thử chuyển tiền thất bại (1000.00) ***' AS Status;

CALL TransferMoney(1, 2, 1000.00);

SELECT '*** Số dư sau chuyển tiền thất bại (phải KHÔNG đổi) ***' AS Status;
SELECT * FROM Accounts;

SELECT '*** Giao dịch sau chuyển tiền thất bại (chỉ có 1 log) ***' AS Status;
SELECT * FROM Transactions;