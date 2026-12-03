/* ============================================================================
   GearGuru - Script 03: Stored Procedures - Maintenance Requests,
   Timeline, Comments, Attachments
   ============================================================================ */
USE GearGuruDB;
GO

CREATE OR ALTER PROCEDURE dbo.sp_Request_GetAll
    @Search NVARCHAR(150) = NULL,
    @Status NVARCHAR(20) = NULL,
    @Priority NVARCHAR(20) = NULL,
    @AssignedToUserId INT = NULL,
    @SubmittedByUserId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT r.RequestId, r.RequestCode, r.Title, r.EquipmentId, eq.Name AS EquipmentName,
           r.Location, r.Priority, r.Status, r.Description,
           r.SubmittedByUserId, su.FullName AS SubmittedByName,
           r.AssignedToUserId, au.FullName AS AssignedToName,
           r.CreatedAt, r.UpdatedAt, r.ResolvedAt
    FROM dbo.MaintenanceRequests r
    JOIN dbo.Equipment eq       ON eq.EquipmentId = r.EquipmentId
    JOIN dbo.Users su           ON su.UserId = r.SubmittedByUserId
    LEFT JOIN dbo.Users au      ON au.UserId = r.AssignedToUserId
    WHERE r.IsDeleted = 0
      AND (@Search IS NULL OR r.Title LIKE '%'+@Search+'%' OR r.RequestCode LIKE '%'+@Search+'%' OR eq.Name LIKE '%'+@Search+'%')
      AND (@Status IS NULL OR @Status = 'All' OR r.Status = @Status)
      AND (@Priority IS NULL OR @Priority = 'All' OR r.Priority = @Priority)
      AND (@AssignedToUserId IS NULL OR r.AssignedToUserId = @AssignedToUserId)
      AND (@SubmittedByUserId IS NULL OR r.SubmittedByUserId = @SubmittedByUserId)
    ORDER BY r.CreatedAt DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Request_GetById
    @RequestId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT r.RequestId, r.RequestCode, r.Title, r.EquipmentId, eq.Name AS EquipmentName,
           eq.EquipmentCode, eq.Category AS EquipmentCategory, eq.LastServiceDate, eq.SerialNumber,
           r.Location, r.Priority, r.Status, r.Description,
           r.SubmittedByUserId, su.FullName AS SubmittedByName,
           r.AssignedToUserId, au.FullName AS AssignedToName,
           r.CreatedAt, r.UpdatedAt, r.ResolvedAt
    FROM dbo.MaintenanceRequests r
    JOIN dbo.Equipment eq       ON eq.EquipmentId = r.EquipmentId
    JOIN dbo.Users su           ON su.UserId = r.SubmittedByUserId
    LEFT JOIN dbo.Users au      ON au.UserId = r.AssignedToUserId
    WHERE r.RequestId = @RequestId AND r.IsDeleted = 0;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Request_NextCode
    @NextCode NVARCHAR(20) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @Year VARCHAR(4) = CAST(YEAR(SYSUTCDATETIME()) AS VARCHAR(4));
    DECLARE @MaxNum INT;
    SELECT @MaxNum = ISNULL(MAX(CAST(RIGHT(RequestCode, 3) AS INT)), 0)
    FROM dbo.MaintenanceRequests
    WHERE RequestCode LIKE 'MR-' + @Year + '-%';
    SET @NextCode = 'MR-' + @Year + '-' + RIGHT('000' + CAST(@MaxNum + 1 AS VARCHAR(10)), 3);
END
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

        /*
           Pick the least-loaded active technician who has capacity.  Holding an
           update lock on the technician rows serializes concurrent submissions,
           preventing multiple requests from pushing one technician above 3
           active tasks at the same time.
        */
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

            /* A request assignment is also a technician calendar item. */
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

CREATE OR ALTER PROCEDURE dbo.sp_Request_UpdateStatus
    @RequestId INT, @NewStatus NVARCHAR(20), @ByUserId INT, @Note NVARCHAR(1000) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRAN;
        UPDATE dbo.MaintenanceRequests
        SET Status = @NewStatus,
            UpdatedAt = SYSUTCDATETIME(),
            ResolvedAt = CASE WHEN @NewStatus = 'Completed' THEN SYSUTCDATETIME() ELSE ResolvedAt END
        WHERE RequestId = @RequestId;

        INSERT INTO dbo.RequestTimeline (RequestId, Action, ByUserId, Note)
        VALUES (@RequestId, 'Status updated to ' + @NewStatus, @ByUserId, @Note);
    COMMIT TRAN;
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

        /* Keep manually assigned requests visible in the assigned technician's calendar. */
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

CREATE OR ALTER PROCEDURE dbo.sp_Request_StatusCounts
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Status, COUNT(*) AS Total
    FROM dbo.MaintenanceRequests
    WHERE IsDeleted = 0
    GROUP BY Status;
END
GO

/* =============== TIMELINE =============== */

CREATE OR ALTER PROCEDURE dbo.sp_Timeline_GetByRequest
    @RequestId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.TimelineId, t.RequestId, t.Action, t.ByUserId, u.FullName AS ByUserName, t.Note, t.CreatedAt
    FROM dbo.RequestTimeline t
    JOIN dbo.Users u ON u.UserId = t.ByUserId
    WHERE t.RequestId = @RequestId
    ORDER BY t.CreatedAt ASC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Timeline_GetByUser
    @ByUserId INT, @TopN INT = 20
AS
BEGIN
    SET NOCOUNT ON;
    SELECT TOP (@TopN) t.TimelineId, t.RequestId, r.RequestCode, t.Action, t.ByUserId, u.FullName AS ByUserName, t.Note, t.CreatedAt
    FROM dbo.RequestTimeline t
    JOIN dbo.Users u ON u.UserId = t.ByUserId
    JOIN dbo.MaintenanceRequests r ON r.RequestId = t.RequestId
    WHERE t.ByUserId = @ByUserId
    ORDER BY t.CreatedAt DESC;
END
GO

/* =============== COMMENTS =============== */

CREATE OR ALTER PROCEDURE dbo.sp_Comment_Insert
    @RequestId INT, @UserId INT, @CommentText NVARCHAR(1000)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.RequestComments (RequestId, UserId, CommentText)
    VALUES (@RequestId, @UserId, @CommentText);
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Comment_GetByRequest
    @RequestId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT c.CommentId, c.RequestId, c.UserId, u.FullName AS UserName, c.CommentText, c.CreatedAt
    FROM dbo.RequestComments c
    JOIN dbo.Users u ON u.UserId = c.UserId
    WHERE c.RequestId = @RequestId
    ORDER BY c.CreatedAt ASC;
END
GO

/* =============== ATTACHMENTS =============== */

CREATE OR ALTER PROCEDURE dbo.sp_Attachment_Insert
    @RequestId INT, @FileName NVARCHAR(260), @FileType NVARCHAR(20), @FileSizeKB INT,
    @FilePath NVARCHAR(400), @UploadedByUserId INT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Attachments (RequestId, FileName, FileType, FileSizeKB, FilePath, UploadedByUserId)
    VALUES (@RequestId, @FileName, @FileType, @FileSizeKB, @FilePath, @UploadedByUserId);
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Attachment_GetByRequest
    @RequestId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT AttachmentId, RequestId, FileName, FileType, FileSizeKB, FilePath, UploadedByUserId, UploadedAt
    FROM dbo.Attachments
    WHERE RequestId = @RequestId
    ORDER BY UploadedAt DESC;
END
GO

CREATE OR ALTER PROCEDURE dbo.sp_Attachment_Delete
    @AttachmentId INT
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.Attachments WHERE AttachmentId = @AttachmentId;
END
GO

PRINT 'Request / Timeline / Comment / Attachment stored procedures created.';
GO
