-- Part 2
-- Q1
CREATE OR REPLACE VIEW UpcomingApprovedReservationsByLab AS
SELECT
    L.labId,
    L.name AS labName,
    DATE(R.plannedStart) AS reservationDate,
    COUNT(DISTINCT R.resId) AS numberOfReservations
FROM Laboratory L
JOIN EquipmentUnit E ON E.labId = L.labId
JOIN Reserves S ON S.serialNo = E.serialNo
JOIN Reservation R ON R.resId = S.resId
WHERE R.status = 'Approved'
  AND R.plannedStart >= NOW()
  AND R.plannedStart <= DATE_ADD(NOW(), INTERVAL 14 DAY)
GROUP BY L.labId, L.name, DATE(R.plannedStart);
/*A query that uses this view*/
SELECT *
FROM UpcomingApprovedReservationsByLab;
/* what information the view encapsulates and why it is useful for the
RLMS application:
The view summarizes upcoming approved reservations for each laboratory and date, showing the number of distinct reservations. */



-- Q2
CREATE VIEW EquipmentInventoryByLab AS
SELECT
    l.labId,
    l.name AS labName,
    em.modelId,
    em.commercialName,
    em.category,
    COUNT(eu.serialNo) AS totalUnits,
    SUM(CASE
        WHEN eu.status = 'InService' THEN 1
        ELSE 0
    END) AS inServiceUnits,
    SUM(CASE
        WHEN eu.status = 'UnderMaintenance' THEN 1
        ELSE 0
    END) AS underMaintenanceUnits
FROM Laboratory l
JOIN EquipmentUnit eu ON l.labId = eu.labId
JOIN EquipmentModel em ON eu.modelId = em.modelId
GROUP BY
    l.labId,
    l.name,
    em.modelId,
    em.commercialName,
    em.category;

-- A query executing the view would be : displaying the equipment inventory of each laboratory:
SELECT *
FROM EquipmentInventoryByLab
ORDER BY labId, modelId;

/* The view encapsulates the equipment inventory of each laboratory, grouped by equipment model.
It provides the total number of physical units and separates units that are in service from those under maintenance.
It is useful for the RLMS application because laboratory managers can quickly monitor equipment availability,
identify models with many units under maintenance, and plan equipment usage without repeatedly writing complex joins and aggregations.*/

-- Q3
CREATE VIEW PersonReservationSummary AS
SELECT
    p.pid,
    p.firstName,
    p.lastName,
    COUNT(r.resId) AS totalReservations,
    SUM(CASE
        WHEN r.status = 'Approved' THEN 1
        ELSE 0
    END) AS approvedReservations,
    SUM(CASE
        WHEN r.status = 'Pending' THEN 1
        ELSE 0
    END) AS pendingReservations,
    SUM(CASE
        WHEN r.status = 'Cancelled' THEN 1
        ELSE 0
    END) AS cancelledReservations
FROM Person p
LEFT JOIN Reservation r ON p.pid = r.madeByPid
GROUP BY
    p.pid,
    p.firstName,
    p.lastName;


-- A query executing the view would be : displaying the equipment inventory of each laboratory:

SELECT *
FROM PersonReservationSummary
ORDER BY pid;

/* The view encapsulates reservation activity for each person, including the total number of reservations and the number of reservations in each specified status.
It is useful for the RLMS application because administrators can monitor reservation activity, and check the distribution of approved, pending, and cancelled reservations.
The LEFT JOIN ensures that every person appears, even if they have never made a reservation. (COUNT(r.resId) returns zero for those people)*/


-- Q4
CREATE OR REPLACE VIEW ProjectReservationSummary AS
SELECT
    P.code AS projectCode,
    P.title AS projectTitle,
    P.status AS projectStatus,

    COUNT(R.resId) AS totalReservations,

    COUNT(
        CASE
            WHEN R.status = 'Approved' THEN R.resId
        END
    ) AS totalApprovedReservations,

    MIN(
        CASE
            WHEN R.status = 'Approved'
             AND R.plannedStart > NOW()
            THEN R.plannedStart
        END
    ) AS nextApprovedReservation

FROM ResearchProject P
LEFT JOIN Reservation R
    ON R.projectCode = P.code

GROUP BY
    P.code,
    P.title,
    P.status;
/*A query that uses this view*/
SELECT *
FROM ProjectReservationSummary;

/*what information the view encapsulates and why it is useful for the RLMS application:
The view summarizes reservation information for each research project, showing the total number of reservations, the number of approved reservations, and the date of the next upcoming approved reservation. It is useful because it allows the RLMS application to 
monitor project reservations and their approval status, without having to manually query the reservation
table each time. It also includes projects that have no reservations, making it easier to track all projects.*/

 -- Q5 
 CREATE OR REPLACE VIEW LaboratoryStockSummary AS
SELECT 
    Stocks.labId,
    Laboratory.name AS labName,
    Stocks.consId,
    Consumable.name AS consName,
    unitOfMeasure,
    reorderThreshold,
    quantityOnHand,
    technicalPid,
    monitoringSince,
    CASE 
        WHEN quantityOnHand <= reorderThreshold THEN 'LOW'
        ELSE 'OK'
    END AS stockLevel
FROM Laboratory, Consumable, Stocks
WHERE Stocks.consId = Consumable.consId
  AND Stocks.labId = Laboratory.labId;

SELECT * FROM LaboratoryStockSummary;

 