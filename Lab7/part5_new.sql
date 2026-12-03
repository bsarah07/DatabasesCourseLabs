-- Part 5
-- Q1
DELIMITER //

CREATE FUNCTION availableUnits(mId INT)
RETURNS INT
BEGIN
    DECLARE a INT;

    SELECT COUNT(*) INTO a
    FROM EquipmentUnit
    WHERE modelId = mId
      AND status = 'InService';

    RETURN a;
END //

DELIMITER ;



-- Q2
DELIMITER //

CREATE PROCEDURE RestockLab(
    IN labId INT,
    IN consId INT,
    IN qty INT,
    OUT newQuantity INT
)
BEGIN
    -- Reject non-positive quantities
    IF qty <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quantity must be positive';
    END IF;

    -- Check whether the stock occurrence exists
    IF NOT EXISTS (
        SELECT 1
        FROM Stocks
        WHERE Stocks.labId = labId
          AND Stocks.consId = consId
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stock occurrence does not exist';
    END IF;

    -- Update stock
    UPDATE Stocks
    SET quantityOnHand = quantityOnHand + qty,
        lastRestockDate = CURRENT_DATE
    WHERE Stocks.labId = labId
      AND Stocks.consId = consId;

    -- Return updated quantity
    SELECT quantityOnHand
    INTO newQuantity
    FROM Stocks
    WHERE Stocks.labId = labId
      AND Stocks.consId = consId;

END //

DELIMITER ;
CALL RestockLab(1, 2, 10, @newQuantity);

-- Q4
SELECT
    M.commercialName,
    availableUnits(M.modelId) AS numberOfAvailableUnits
FROM EquipmentModel M;

