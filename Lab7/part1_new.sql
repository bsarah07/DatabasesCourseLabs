-- PART 1

-- Q1
SELECT
    P1.firstName AS employeeFirstName,
    P1.lastName AS employeeLastName,
    P2.firstName AS supervisorFirstName,
    P2.lastName AS supervisorLastName

FROM Employee E

LEFT JOIN Employee S
    ON E.supervisorPid = S.pid

JOIN Person P1
    ON E.pid = P1.pid

LEFT JOIN Person P2
    ON S.pid = P2.pid;
    
    
-- Q2
select P.firstName,
       P.lastName,
       R.resId
from Reservation R 
left join Person P
     on R.approverPid = P.pid;
     
-- Q3
select distinct E1.serialNo as unit1,
				E2.serialNo as unit2, 
                E1.modelId
from EquipmentUnit E1, EquipmentUnit E2
where E1.modelId = E2.modelId 
      and E1.labId <> E2.labId
      and E1.labId < E2.labId;

-- Q4
SELECT Em.modelId, Em.commercialName, COUNT(E.serialNo)
FROM EquipmentModel Em
LEFT JOIN EquipmentUnit E
    ON Em.modelId = E.modelId
GROUP BY Em.modelId, Em.commercialName;
 
 -- Q5
 SELECT E1.serialNo, E1.labId
FROM EquipmentUnit E1
WHERE E1.purchaseCost = (
    SELECT MAX(E2.purchaseCost)
    FROM EquipmentUnit E2
    WHERE E2.labId = E1.labId
);


-- Q6
WITH LabTotals AS (
    SELECT l.labId, l.name,
           SUM(s.quantityOnHand) AS totalQuantity
    FROM Laboratory l
    LEFT JOIN Stocks s ON l.labId = s.labId
    GROUP BY l.labId, l.name
)
SELECT labId, name, totalQuantity
FROM LabTotals
WHERE totalQuantity > (
    SELECT AVG(totalQuantity)
    FROM LabTotals
);

-- Q7
SELECT c.consId, c.name
FROM Consumable c
JOIN Stocks s ON c.consId = s.consId
GROUP BY c.consId, c.name
HAVING COUNT(DISTINCT s.labId) = (
    SELECT COUNT(*)
    FROM Laboratory
);

