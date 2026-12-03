/* ============================================================================
   GearGuru - Script 07: Auto-assign new requests and expose them on calendars
   Run this once against an existing GearGuruDB database after scripts 01-06.
   ============================================================================ */
USE GearGuruDB;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Request_Insert
    @RequestCode NVARCHAR(20), @Title NVARCHAR(200), @EquipmentId INT, @Location NVARCHAR(150) = NULL,
    @Priority NVARCHAR(20), @Description NVARCHAR(2000) = NULL, @SubmittedByUserId INT,
    @NewRequestId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @TechnicianUserId INT = NULL;
        DECLARE @TechnicianName NVARCHAR(120) = NULL;

        ;WITH TechnicianWorkload AS
        (
            SELECT u.UserId,
                   u.FullName,
                   u.TechStatus,
                   COUNT(r.RequestId) AS ActiveTasks
            FROM dbo.Users u WITH (UPDLOCK, HOLDLOCK)
            LEFT JOIN dbo.MaintenanceRequests r WITH (UPDLOCK, HOLDLOCK)
                ON r.AssignedToUserId = u.UserId
               AND r.IsDeleted = 0
               AND r.Status IN ('Assigned', 'In Progress')
            WHERE u.Role = 'Technician'
              AND u.IsActive = 1
              AND ISNULL(u.TechStatus, 'Available') <> 'Off Duty'
            GROUP BY u.UserId, u.FullName, u.TechStatus
            HAVING COUNT(r.RequestId) < 3
        )
        SELECT TOP (1)
               @TechnicianUserId = UserId,
               @TechnicianName = FullName
        FROM TechnicianWorkload
        ORDER BY ActiveTasks ASC,
                 CASE WHEN ISNULL(TechStatus, 'Available') = 'Available' THEN 0 ELSE 1 END,
                 UserId ASC;

        INSERT INTO dbo.MaintenanceRequests
            (RequestCode, Title, EquipmentId, Location, Priority, Status, Description, SubmittedByUserId, AssignedToUserId)
        VALUES
            (@RequestCode, @Title, @EquipmentId, @Location, @Priority,
             CASE WHEN @TechnicianUserId IS NULL THEN 'Pending' ELSE 'Assigned' END,
             @Description, @SubmittedByUserId, @TechnicianUserId);
        SET @NewRequestId = SCOPE_IDENTITY();

        INSERT INTO dbo.RequestTimeline (RequestId, Action, ByUserId, Note)
        VALUES (@NewRequestId, 'Request submitted', @SubmittedByUserId, @Description);

        IF @TechnicianUserId IS NOT NULL
        BEGIN
            UPDATE dbo.Users
            SET TechStatus = 'On Task'
            WHERE UserId = @TechnicianUserId
              AND TechStatus = 'Available';

            INSERT INTO dbo.RequestTimeline (RequestId, Action, ByUserId, Note)
            VALUES
                (@NewRequestId, 'Technician automatically assigned: ' + @TechnicianName,
                 @SubmittedByUserId,
                 'Assigned automatically to the technician with fewer than 3 active tasks.');

            INSERT INTO dbo.CalendarEvents
                (EventCode, Title, EventDate, RequestId, AssignedToUserId, Priority, EventType)
            VALUES
                (@RequestCode, @Title, CONVERT(DATE, SYSDATETIME()), @NewRequestId,
                 @TechnicianUserId, @Priority, 'Request');

            IF OBJECT_ID('dbo.Notifications', 'U') IS NOT NULL
            BEGIN
                INSERT INTO dbo.Notifications (UserId, Message)
                VALUES
                    (@TechnicianUserId, 'New request ' + @RequestCode + ' has been assigned to you: ' + @Title);
            END
        END

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Request_AssignTechnician
    @RequestId INT, @TechnicianUserId INT, @ByUserId INT, @Note NVARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;
        UPDATE dbo.MaintenanceRequests
        SET AssignedToUserId = @TechnicianUserId,
            Status = CASE WHEN Status = 'Pending' THEN 'Assigned' ELSE Status END,
            UpdatedAt = SYSUTCDATETIME()
        WHERE RequestId = @RequestId;

        UPDATE dbo.Users
        SET TechStatus = 'On Task'
        WHERE UserId = @TechnicianUserId
          AND TechStatus = 'Available';

        IF EXISTS (SELECT 1 FROM dbo.CalendarEvents WHERE RequestId = @RequestId)
        BEGIN
            UPDATE dbo.CalendarEvents
            SET AssignedToUserId = @TechnicianUserId
            WHERE RequestId = @RequestId;
        END
        ELSE
        BEGIN
            INSERT INTO dbo.CalendarEvents
                (EventCode, Title, EventDate, RequestId, AssignedToUserId, Priority, EventType)
            SELECT RequestCode, Title, CONVERT(DATE, SYSDATETIME()), RequestId,
                   @TechnicianUserId, Priority, 'Request'
            FROM dbo.MaintenanceRequests
            WHERE RequestId = @RequestId;
        END

        INSERT INTO dbo.RequestTimeline (RequestId, Action, ByUserId, Note)
        SELECT @RequestId, 'Technician assigned: ' + u.FullName, @ByUserId, @Note
        FROM dbo.Users u WHERE u.UserId = @TechnicianUserId;
        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

PRINT 'Automatic technician assignment and request calendar support enabled.';
GO
