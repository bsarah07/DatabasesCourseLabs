-- Part 3
 -- Q1
alter table Student 
add constraint chk_program
check (program IN ('BSc', 'BEng', 'MSc', 'PhD'));

ALTER TABLE Employee
ADD CONSTRAINT chk_position
CHECK (position IN (
    'dean',
    'faculty',
    'scientist',
    'postdoc',
    'secretary',
    'accountant',
    'technician',
    'engineer',
    'lab manager'
));


alter table ResearchProject
add constraint chk_status
CHECK (status IN ('Proposed',
                   'Active',
                   'Suspended',
                   'Completed',
                   'Cancelled'));
       
alter table Partcipates 
add constraint chk_role
CHECK (role IN ('PI',
                 'Co-PI',
                 'Collaborator'));


alter table EquipmentUnit
add constraint chk_status_equi
CHECK (status IN ('InService',
				   'UnderMaintenance',
                   'OutOfService',
                   'Retired'));


alter table Reservation
add constraint chk_status_resv
CHECK (status IN ('Pending',
                   'Approved',
                   'Rejected',
                   'Cancelled',
                   'Completed'));


ALTER TABLE Maintenance
ADD CONSTRAINT chk_maintenance_type
CHECK (type IN ('Preventive', 'Corrective'));

ALTER TABLE Maintenance
ADD CONSTRAINT chk_maintenance_outcome
CHECK (outcome IN ('Resolved', 'FollowUpRequired'));

alter table CalibrationRecord 
ADD constraint chk_result 
CHECK (result IN ('Pass', 'Fail', 'Adjusted'));


-- Q2
ALTER TABLE Budget
ADD CONSTRAINT chk_budget_amounts
CHECK (amountGranted >= 0 AND amountDisbursed >= 0);

ALTER TABLE EquipmentUnit
ADD CONSTRAINT chk_equipment_purchase_cost
CHECK (purchaseCost >= 0);

ALTER TABLE Maintenance
ADD CONSTRAINT chk_maintenance_cost
CHECK (cost >= 0);

ALTER TABLE Supplies
ADD CONSTRAINT chk_supply_unit_price
CHECK (unitPrice >= 0);

ALTER TABLE Stocks
ADD CONSTRAINT chk_stock_quantity
CHECK (quantityOnHand >= 0);

ALTER TABLE Consumes
ADD CONSTRAINT chk_quantity_used
CHECK (quantityUsed > 0);

ALTER TABLE Consumable
ADD CONSTRAINT chk_reorder_threshold
CHECK (reorderThreshold >= 0);

-- Q3
ALTER TABLE Reservation
ADD CONSTRAINT chk_reservation_dates
CHECK (plannedEnd > plannedStart);

ALTER TABLE Maintenance
ADD CONSTRAINT chk_maintenance_dates
CHECK (endTS >= startTS);

-- 4
-- domain constraints
UPDATE Student
SET program = 'Invalid'
WHERE pid = 8;

UPDATE ResearchProject
SET status = 'Invalid'
WHERE code = 'P1';

-- Sanity constraints
UPDATE Budget
SET amountGranted = -100
WHERE budgetLine = 'B1';

 
 UPDATE Consumes
SET quantityUsed = 0
WHERE resId = 1 AND labId = 1 AND consId = 1;

-- Temporal constraints
UPDATE Reservation
SET plannedEnd = plannedStart
WHERE resId = 1;

UPDATE Maintenance
SET endTS = '2026-10-01 08:00:00'
WHERE serialNo = 'U6'
AND startTS = '2026-10-01 09:00:00';

-- concluding paragraph

/* CHECK constraints cannot express all RLMS rules because a CHECK constraint only examines
 values within a single row of a single table. Therefore, rules that require checking other rows
 or data from other tables cannot be enforced using CHECK alone. For example, 
 ensuring that a project has at most one PI requires checking other rows in the Participates table,
 while verifying that a researcher holds the required certifications for a reservation requires checking multiple
 tables */
