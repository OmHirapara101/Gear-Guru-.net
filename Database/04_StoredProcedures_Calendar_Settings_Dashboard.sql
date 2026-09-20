/* ============================================================================
   GearGuru - Script 04: Stored Procedures - Calendar, Notifications,
   Settings, Dashboard statistics
   ============================================================================ */
USE GearGuruDB;
GO

/* =============== CALENDAR =============== */

CREATE OR ALTER PROCEDURE dbo.sp_Calendar_GetByMonth
    @Year INT, @Month INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.EventId, c.EventCode, c.Title, c.EventDate, c.RequestId,
           c.AssignedToUserId, u.FullName AS AssignedToName, c.Priority, c.EventType
    FROM dbo.CalendarEvents c
    LEFT JOIN dbo.Users u ON u.UserId = c.AssignedToUserId
    WHERE YEAR(c.EventDate) = @Year AND MONTH(c.EventDate) = @Month
    ORDER BY c.EventDate ASC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Calendar_Insert
    @EventCode NVARCHAR(20), @Title NVARCHAR(200), @EventDate DATE, @RequestId INT = NULL,
    @AssignedToUserId INT = NULL, @Priority NVARCHAR(20) = 'Medium', @EventType NVARCHAR(30) = 'Maintenance'
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.CalendarEvents (EventCode, Title, EventDate, RequestId, AssignedToUserId, Priority, EventType)
    VALUES (@EventCode, @Title, @EventDate, @RequestId, @AssignedToUserId, @Priority, @EventType);
END
GO

/* =============== NOTIFICATIONS =============== */

CREATE OR ALTER PROCEDURE dbo.sp_Notification_GetByUser
    @UserId INT, @TopN INT = 10
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (@TopN) NotificationId, UserId, Message, IsRead, CreatedAt
    FROM dbo.Notifications
    WHERE UserId = @UserId
    ORDER BY CreatedAt DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Notification_Insert
    @UserId INT, @Message NVARCHAR(300)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Notifications (UserId, Message) VALUES (@UserId, @Message);
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Notification_MarkAllRead
    @UserId INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Notifications SET IsRead = 1 WHERE UserId = @UserId AND IsRead = 0;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Notification_UnreadCount
    @UserId INT, @Count INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT @Count = COUNT(*) FROM dbo.Notifications WHERE UserId = @UserId AND IsRead = 0;
END
GO

/* =============== SYSTEM SETTINGS =============== */

CREATE OR ALTER PROCEDURE dbo.sp_Settings_GetAll
AS
BEGIN
    SET NOCOUNT ON;
    SELECT SettingKey, SettingValue FROM dbo.SystemSettings;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Settings_Upsert
    @SettingKey NVARCHAR(80), @SettingValue NVARCHAR(400)
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM dbo.SystemSettings WHERE SettingKey = @SettingKey)
        UPDATE dbo.SystemSettings SET SettingValue = @SettingValue WHERE SettingKey = @SettingKey;
    ELSE
        INSERT INTO dbo.SystemSettings (SettingKey, SettingValue) VALUES (@SettingKey, @SettingValue);
END
GO

/* =============== DASHBOARD STATISTICS =============== */

CREATE OR ALTER PROCEDURE dbo.sp_Dashboard_AdminStats
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        (SELECT COUNT(*) FROM dbo.Equipment WHERE IsDeleted = 0)                                   AS TotalEquipment,
        (SELECT COUNT(*) FROM dbo.Equipment WHERE IsDeleted = 0 AND Status = 'Under Maintenance')   AS EquipmentUnderMaintenance,
        (SELECT COUNT(*) FROM dbo.MaintenanceRequests WHERE IsDeleted = 0 AND Status NOT IN ('Completed','Rejected')) AS OpenRequests,
        (SELECT COUNT(*) FROM dbo.MaintenanceRequests WHERE IsDeleted = 0 AND Priority = 'Critical' AND Status NOT IN ('Completed','Rejected')) AS CriticalOpen,
        (SELECT COUNT(*) FROM dbo.Users WHERE Role = 'Technician' AND IsActive = 1)                 AS ActiveTechnicians,
        (SELECT COUNT(*) FROM dbo.Users WHERE Role = 'Technician' AND IsActive = 1 AND TechStatus = 'On Task') AS TechniciansOnTask,
        (SELECT COUNT(*) FROM dbo.MaintenanceRequests WHERE IsDeleted = 0 AND Status = 'Completed'
            AND MONTH(UpdatedAt) = MONTH(SYSUTCDATETIME()) AND YEAR(UpdatedAt) = YEAR(SYSUTCDATETIME())) AS CompletedThisMonth;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Dashboard_TechStats
    @TechnicianUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        (SELECT COUNT(*) FROM dbo.MaintenanceRequests WHERE AssignedToUserId = @TechnicianUserId AND IsDeleted = 0) AS TotalAssigned,
        (SELECT COUNT(*) FROM dbo.MaintenanceRequests WHERE AssignedToUserId = @TechnicianUserId AND IsDeleted = 0 AND Status IN ('Assigned','In Progress')) AS ActiveTasks,
        (SELECT COUNT(*) FROM dbo.MaintenanceRequests WHERE AssignedToUserId = @TechnicianUserId AND IsDeleted = 0 AND Status = 'Completed') AS Completed;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Dashboard_UserStats
    @SubmittedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        (SELECT COUNT(*) FROM dbo.MaintenanceRequests WHERE SubmittedByUserId = @SubmittedByUserId AND IsDeleted = 0) AS TotalRequests,
        (SELECT COUNT(*) FROM dbo.MaintenanceRequests WHERE SubmittedByUserId = @SubmittedByUserId AND IsDeleted = 0 AND Status = 'Pending') AS Pending,
        (SELECT COUNT(*) FROM dbo.MaintenanceRequests WHERE SubmittedByUserId = @SubmittedByUserId AND IsDeleted = 0 AND Status = 'In Progress') AS InProgress,
        (SELECT COUNT(*) FROM dbo.MaintenanceRequests WHERE SubmittedByUserId = @SubmittedByUserId AND IsDeleted = 0 AND Status = 'Completed') AS Completed;
END
GO

PRINT 'Calendar / Notification / Settings / Dashboard stored procedures created.';
GO
