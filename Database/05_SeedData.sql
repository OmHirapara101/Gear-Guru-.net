/* ============================================================================
   GearGuru - Script 05: Sample seed data (Equipment, Requests, Calendar)
   ----------------------------------------------------------------------------
   IMPORTANT - RUN ORDER:
     1. Run 01_CreateDatabase_And_Tables.sql
     2. Run 02_StoredProcedures_Users_Equipment.sql
     3. Run 03_StoredProcedures_Requests.sql
     4. Run 04_StoredProcedures_Calendar_Settings_Dashboard.sql
     5. Launch the web application ONCE (F5 / IIS) - Global.asax.cs will
        auto-seed 1 Admin, 3 Technicians and 2 Users with properly
        BCrypt-hashed passwords (default password: GearGuru@123)
     6. THEN run this script (05_SeedData.sql) to populate demo
        Equipment / Requests / Calendar data referencing those users.
   ============================================================================ */
USE GearGuruDB;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Users WHERE Email = 'admin@gearguru.in')
BEGIN
    RAISERROR('Users have not been seeded yet. Launch the web application once before running this script (see header comment).', 16, 1);
    RETURN;
END
GO

DECLARE @AdminId INT   = (SELECT UserId FROM dbo.Users WHERE Email = 'admin@gearguru.in');
DECLARE @Tech1Id INT   = (SELECT UserId FROM dbo.Users WHERE Email = 'om.tech@gearguru.in');
DECLARE @Tech2Id INT   = (SELECT UserId FROM dbo.Users WHERE Email = 'aarav.tech@gearguru.in');
DECLARE @Tech3Id INT   = (SELECT UserId FROM dbo.Users WHERE Email = 'meera.tech@gearguru.in');
DECLARE @User1Id INT   = (SELECT UserId FROM dbo.Users WHERE Email = 'priya.user@gearguru.in');
DECLARE @User2Id INT   = (SELECT UserId FROM dbo.Users WHERE Email = 'karan.user@gearguru.in');

/* ---------------- Equipment ---------------- */
INSERT INTO dbo.Equipment (EquipmentCode, Name, Category, Location, Status, SerialNumber, Manufacturer, Model, PurchaseDate, WarrantyExpiry, LastServiceDate, AssignedToUserId, Notes)
VALUES
('EQ-001', 'Central AC Unit - Block A',       'HVAC',            'Building A - Rooftop',       'Active',            'SN-AC-10234', 'Carrier',    'XCT-500',  '2022-03-10', '2027-03-10', '2026-05-12', @Tech3Id, 'Serviced quarterly.'),
('EQ-002', 'Industrial Compressor #2',        'Mechanical',      'Building B - Workshop',      'Under Maintenance', 'SN-CMP-8821', 'Atlas Copco','GA-37',    '2021-07-22', '2026-07-22', '2026-07-30', @Tech2Id, 'Pressure valve replaced last visit.'),
('EQ-003', 'Main Distribution Panel',         'Electrical',      'Building A - Basement',      'Active',            'SN-EDP-4471', 'Schneider',  'PowerLog', '2020-01-15', '2030-01-15', '2026-06-01', @Tech1Id, NULL),
('EQ-004', 'Server Rack Cooling Unit',        'IT Equipment',    'Data Center - Room 1',       'Active',            'SN-SRC-9012', 'APC',        'InRow RC', '2023-02-01', '2028-02-01', '2026-07-15', @Tech3Id, 'Critical uptime asset.'),
('EQ-005', 'Freight Elevator #1',             'Mechanical',      'Building C - Shaft 1',       'Under Maintenance', 'SN-ELV-3390', 'Otis',       'Gen2',     '2019-11-05', '2029-11-05', '2026-07-28', @Tech2Id, 'Awaiting replacement cable.'),
('EQ-006', 'Fire Suppression System',         'Safety Equipment','Building A - All Floors',    'Active',            'SN-FSS-7765', 'Ansul',      'R-102',    '2022-09-18', '2027-09-18', '2026-04-20', NULL,     'Annual inspection due Sept.'),
('EQ-007', 'Water Booster Pump',              'Plumbing',        'Building B - Utility Room',  'Active',            'SN-WBP-2231', 'Grundfos',   'CR-15',    '2021-05-30', '2026-05-30', '2026-06-10', @Tech1Id, NULL),
('EQ-008', 'Backup Generator',                'Electrical',      'Building A - Yard',          'Inactive',          'SN-GEN-5567', 'Cummins',    'C150D5',   '2018-08-12', '2028-08-12', '2026-03-05', NULL,     'Decommissioned pending replacement.'),
('EQ-009', 'Network Core Switch',             'IT Equipment',    'Data Center - Room 1',       'Active',            'SN-NCS-6643', 'Cisco',      'C9500',    '2023-06-01', '2028-06-01', '2026-07-01', @Tech3Id, NULL),
('EQ-010', 'Conference Room HVAC Unit',       'HVAC',            'Building A - Floor 3',       'Active',            'SN-AC-11290', 'Daikin',     'VRV-IV',   '2022-11-11', '2027-11-11', '2026-05-25', @Tech3Id, NULL);
GO

/* ---------------- Maintenance Requests ---------------- */
DECLARE @EqCompressor INT = (SELECT EquipmentId FROM dbo.Equipment WHERE EquipmentCode = 'EQ-002');
DECLARE @EqElevator   INT = (SELECT EquipmentId FROM dbo.Equipment WHERE EquipmentCode = 'EQ-005');
DECLARE @EqPanel      INT = (SELECT EquipmentId FROM dbo.Equipment WHERE EquipmentCode = 'EQ-003');
DECLARE @EqCooling    INT = (SELECT EquipmentId FROM dbo.Equipment WHERE EquipmentCode = 'EQ-004');
DECLARE @EqPump       INT = (SELECT EquipmentId FROM dbo.Equipment WHERE EquipmentCode = 'EQ-007');
DECLARE @EqACBlockA   INT = (SELECT EquipmentId FROM dbo.Equipment WHERE EquipmentCode = 'EQ-001');
DECLARE @EqConfHVAC   INT = (SELECT EquipmentId FROM dbo.Equipment WHERE EquipmentCode = 'EQ-010');
DECLARE @EqSwitch     INT = (SELECT EquipmentId FROM dbo.Equipment WHERE EquipmentCode = 'EQ-009');

INSERT INTO dbo.MaintenanceRequests (RequestCode, Title, EquipmentId, Location, Priority, Status, Description, SubmittedByUserId, AssignedToUserId, CreatedAt, UpdatedAt)
VALUES
('MR-2026-001', 'Compressor making loud grinding noise',    @EqCompressor, 'Building B - Workshop',     'Critical', 'In Progress', 'Compressor #2 started grinding loudly this morning, output pressure dropping.', @User1Id, @Tech2Id, '2026-07-28 08:15', '2026-07-29 09:00'),
('MR-2026-002', 'Elevator stuck between floors',            @EqElevator,   'Building C - Shaft 1',      'Critical', 'Assigned',    'Freight elevator #1 stopped between floor 2 and 3, doors will not open.',       @User2Id, @Tech2Id, '2026-07-30 07:40', '2026-07-30 08:10'),
('MR-2026-003', 'Flickering lights on distribution panel',  @EqPanel,      'Building A - Basement',     'High',     'Pending',     'Intermittent flicker observed near the main distribution panel breakers.',      @User1Id, NULL,     '2026-08-01 10:20', '2026-08-01 10:20'),
('MR-2026-004', 'Server room cooling below target temp',    @EqCooling,    'Data Center - Room 1',      'High',     'In Progress', 'InRow cooling unit is not maintaining set temperature, ambient rising.',        @User2Id, @Tech3Id, '2026-08-02 09:05', '2026-08-03 11:30'),
('MR-2026-005', 'Water pressure low on 2nd floor',          @EqPump,       'Building B - Utility Room',  'Medium',   'Completed',   'Booster pump pressure dropped, low water flow reported on floor 2.',            @User1Id, @Tech1Id, '2026-07-15 08:00', '2026-07-16 14:00'),
('MR-2026-006', 'AC unit not cooling - Block A',            @EqACBlockA,   'Building A - Rooftop',      'Medium',   'Completed',   'Central AC unit running but not cooling effectively during peak hours.',        @User2Id, @Tech3Id, '2026-07-10 09:30', '2026-07-11 16:00'),
('MR-2026-007', 'Conference room too warm for meetings',    @EqConfHVAC,   'Building A - Floor 3',      'Low',      'Rejected',    'Conference room HVAC not keeping up during large meetings.',                    @User1Id, @Tech3Id, '2026-06-28 13:00', '2026-06-29 09:00'),
('MR-2026-008', 'Network switch port failures',             @EqSwitch,     'Data Center - Room 1',      'High',     'Pending',     'Multiple ports on the core switch intermittently dropping connection.',         @User2Id, NULL,     '2026-08-05 11:00', '2026-08-05 11:00');
GO

/* ---------------- Timeline entries matching the requests above ---------------- */
DECLARE @Req1 INT = (SELECT RequestId FROM dbo.MaintenanceRequests WHERE RequestCode = 'MR-2026-001');
DECLARE @Req2 INT = (SELECT RequestId FROM dbo.MaintenanceRequests WHERE RequestCode = 'MR-2026-002');
DECLARE @Req5 INT = (SELECT RequestId FROM dbo.MaintenanceRequests WHERE RequestCode = 'MR-2026-005');
DECLARE @Req6 INT = (SELECT RequestId FROM dbo.MaintenanceRequests WHERE RequestCode = 'MR-2026-006');

INSERT INTO dbo.RequestTimeline (RequestId, Action, ByUserId, Note, CreatedAt) VALUES
(@Req1, 'Request submitted', @User1Id, 'Compressor #2 started grinding loudly this morning.', '2026-07-28 08:15'),
(@Req1, 'Technician assigned: Aarav Shah', @AdminId, 'Please prioritize, production line depends on this.', '2026-07-28 09:00'),
(@Req1, 'Status updated to In Progress', @Tech2Id, 'Inspecting compressor valve assembly.', '2026-07-29 09:00'),
(@Req2, 'Request submitted', @User2Id, 'Elevator stuck between floor 2 and 3.', '2026-07-30 07:40'),
(@Req2, 'Technician assigned: Aarav Shah', @AdminId, NULL, '2026-07-30 08:10'),
(@Req5, 'Request submitted', @User1Id, NULL, '2026-07-15 08:00'),
(@Req5, 'Technician assigned: Om Hirapara', @AdminId, NULL, '2026-07-15 09:00'),
(@Req5, 'Status updated to In Progress', @Tech1Id, 'Replacing pressure regulator.', '2026-07-15 13:00'),
(@Req5, 'Status updated to Completed', @Tech1Id, 'Pump pressure restored to normal, tested on all floors.', '2026-07-16 14:00'),
(@Req6, 'Request submitted', @User2Id, NULL, '2026-07-10 09:30'),
(@Req6, 'Status updated to Completed', @Tech3Id, 'Refrigerant recharged, cooling verified.', '2026-07-11 16:00');
GO

/* ---------------- Calendar / scheduled maintenance events ---------------- */
INSERT INTO dbo.CalendarEvents (EventCode, Title, EventDate, RequestId, AssignedToUserId, Priority, EventType) VALUES
('PM-001', 'Compressor #2 - Emergency Repair',     '2026-08-09', @Req1, @Tech2Id, 'Critical', 'Repair'),
('PM-002', 'Elevator #1 - Cable Replacement',      '2026-08-11', @Req2, @Tech2Id, 'Critical', 'Repair'),
('PM-003', 'Quarterly Fire Suppression Inspection','2026-09-15', NULL,  @Tech1Id, 'Medium',   'Inspection'),
('PM-004', 'Central AC Block A - Filter Service',  '2026-08-20', NULL,  @Tech3Id, 'Low',      'Maintenance'),
('PM-005', 'Backup Generator - Decommission Review','2026-08-25', NULL, @Tech1Id, 'Low',      'Inspection');
GO

/* ---------------- Default system settings ---------------- */
INSERT INTO dbo.SystemSettings (SettingKey, SettingValue) VALUES
('OrgName', 'GearGuru Industries'),
('SupportEmail', 'support@gearguru.in'),
('SlaCriticalHours', '2'),
('SlaHighHours', '8'),
('EmailNotify', 'true'),
('CriticalAlerts', 'true');
GO

PRINT 'Seed data inserted successfully.';
GO
